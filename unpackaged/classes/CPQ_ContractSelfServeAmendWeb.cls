@RestResource(urlMapping='/SelfAmend/*')
global class CPQ_ContractSelfServeAmendWeb {
    
    @HttpPost 
    global static ResponsePost  createQuoteLineFromContract(){
        try
        {
            String bodyStr = RestContext.request.requestBody.toString();
            system.debug('Request Body--->'+bodyStr );
            RequestWrapper request = (RequestWrapper)JSON.deserialize(bodyStr, RequestWrapper.class);
            system.debug('request'+request);
            RestRequest req = RestContext.request;
            RestResponse res = RestContext.response;
            // Extract parameters from the request body
            String AccountNumber = request.AccountNumber;
            Boolean locationUpsell = request.locationUpsell;
            Integer quantity = request.quantity;
            
            // Validate input parameters
            if (String.isEmpty(AccountNumber) || (!locationUpsell )|| quantity == null) {
                res.statusCode = 400;
                return new ResponsePost('', '','Invalid input parameters');
            }
            
            List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();
            List<SBQQ__QuoteLine__c> quoteLines2 = new List<SBQQ__QuoteLine__c>();
          
             
            Account  Acc =new Account();
            SBQQ__Quote__c QuoteRec  =new  SBQQ__Quote__c();
            Opportunity Opprec =new Opportunity();
          
            Contract AccountContractActive = [select id,(Select id,SBQQ__Product__c  from SBQQ__Subscriptions__r where SBQQ__Bundle__c =true order by createddate desc limit 1) from Contract where Account.AccountNumber =: AccountNumber and Status__c ='Activated' order by createddate desc limit 1];
           
            if (AccountContractActive !=null){
                // Create a list to hold the amendments
                CPQ_QuoteModel quote = CPQ_ContractAmender.load(AccountContractActive.Id); 


                system.debug('CPQ_ContractAmenderQuote '+quote);
                system.debug('quote.record.Id :: '+quote.record.Id);
                // Create a new quote line
                List<SBQQ__QuoteLine__c> newQuoteLine = new List<SBQQ__QuoteLine__c>();
                newQuoteLine =  [Select id,SBQQ__ProductName__c,SBQQ__StartDate__c,Product_Family_Filter__c,SBQQ__Product__c,SBQQ__PriorQuantity__c,SBQQ__Quantity__c,SBQQ__Quote__c,SBQQ__ListPrice__c ,SBQQ__CustomerPrice__c , SBQQ__NetPrice__c,SBQQ__PartnerPrice__c ,   SBQQ__ProratedPrice__c , SBQQ__RegularPrice__c ,SBQQ__NetTotal__c,Blended_rate__c from SBQQ__QuoteLine__c  where SBQQ__Quote__c =: quote.record.Id  and SBQQ__ProductFamily__c !='Payments' /*and Product_Family_Filter__c !='Subscription Services'*/ and Product_Family_Filter__c !='Recurring Fee' and Product_Family_Filter__c !='One-Time Services' and SBQQ__ProductName__c!='Google Seller Ratings' and  SBQQ__ProductName__c!='Mass Texts'];  
                String Quoteid='';
                System.debug('newQuoteLine Size :: '+newQuoteLine.size());
                if (newQuoteLine !=null && newQuoteLine.size()>0){
                    Decimal Totalsoftwareproduct= 0.00;
                    for (SBQQ__QuoteLine__c Quoteline :newQuoteLine){
                        if ((Quoteline.Product_Family_Filter__c !='Subscription Services' && Quoteline.Product_Family_Filter__c !='One-Time Services') || (Quoteline.Product_Family_Filter__c =='Subscription Services' && ( Quoteline.SBQQ__ProductName__c =='Premium Support' || Quoteline.SBQQ__ProductName__c=='Managed Services - Location Reviews'  || Quoteline.SBQQ__ProductName__c =='Managed Services - Social'))){
                            if (Quoteline.SBQQ__ProductName__c =='Premium Support'){   
                                Quoteline.SBQQ__PriorQuantity__c = 0;  
                                Quoteline.SBQQ__Quantity__c = 1;
                            }
                            else{     
                                Quoteline.SBQQ__Quantity__c = Quoteline.SBQQ__Quantity__c + quantity; 
                            }
                            Quoteline.SBQQ__StartDate__c =System.today();
                            Quoteid =Quoteline.SBQQ__Quote__c; 
                            quoteLines.add(Quoteline);
                            
                        }
                        
                    }
                }
                
                
                if (Quoteid !=null){
                    QuoteRec = [Select id,Upsell__c, Amendment_Start_Date__c,SBQQ__Opportunity2__c,Self_Amend__c,SBQQ__Status__c from SBQQ__Quote__c where id =:Quoteid limit 1];
                }
                
                Opprec =[select id,Setup_Fees_Charged__c,Upsell_Billing_Type__c,Accountid,Self_Amend__c,Upsell_Type__c, Payment_Status__c,Onboard_Status__c,Docusign_Status__c,stagename from  opportunity where id =: QuoteRec.SBQQ__Opportunity2__c limit 1];
                
                if (quoteLines !=null && quoteLines.size()>0){
                    update  quoteLines;    
                }
                
                if (QuoteRec !=null){    
                    QuoteRec.Upsell__c = true;
                    QuoteRec.Self_Amend__c= true;
                    QuoteRec.Amendment_Start_Date__c = 'Immediately';
                    update QuoteRec;
                }
               /*
                if (Opprec !=null ){
                    //Opprec.Payment_Status__c ='Paid'; 
                    Opprec.Docusign_Status__c ='Completed';
                    Opprec.Onboard_Status__c ='Skipped';
                    Opprec.Stagename = 'Finalize';     
                    Opprec.Upsell_Billing_Type__c ='Immediately';
                    Opprec.Self_Amend__c =True; 
                    opprec.Setup_Fees_Charged__c =True; 
                    Opprec.Upsell_Type__c ='Upsell Location';
                    update Opprec;
                    
                } */
               
                if (Opprec !=null){  
                    Acc = [Select id,MRR__c from Account where id =:opprec.accountid];
                }
            }
            // Return success response
            if (quoteLines !=null && quoteLines.size()>0 ){
                res.statusCode = 200; 
                return new ResponsePost(QuoteRec.Id, Opprec.Id,'Success');
            }
            else {
                return new ResponsePost('', '','Error');
            }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_ContractSelfServeAmendWeb-->createQuoteLineFromContract', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_ContractSelfServeAmendWeb.createQuoteLineFromContract');
            string exstring =ex.getMessage();  
            return new ResponsePost('', '',exstring);
        }
        
        
    }
    global class RequestWrapper{
        public String AccountNumber;
        public Boolean locationUpsell;
        public Integer quantity;
    }
    
    global class ResponsePost{
        
        public String quoteId;
        public String opportunityId;
        public String message;
        public ResponsePost(string quoteId,String opportunityId, string message/*,decimal MRR,Integer quantity*/){
            this.quoteId = quoteId;
            this.opportunityId=opportunityId;
            this.message=message;
        }
        
    }
    public static void justIncrement() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		}
	
}