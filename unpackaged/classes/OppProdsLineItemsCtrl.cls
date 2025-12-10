/*
* @Created Date:- 10th Aug 2020
* @Author : Naresh Kr. Saini
* @Description : This class is used to Fetch Opporunity and Opportunity Line Items
* @Company : BirdEye
* @Name : OppProdsLineItemsCtrl
*/
public class OppProdsLineItemsCtrl {
    
    public Id opportunityId {get;set;}
    public String procssWorkURL {get;set;}
    static Boolean flag = true;
    public Integer totalLocations {get;set;}
    public String specialMonthOrDays {get;set;}
    public Integer specialMonthOrDaysVal {get;set;}
    public decimal setFeeDiscount {get;set;}
    public List<OpportunityLineItem> listOPLI{get;set;}
    public List<Reseller_Billing__c> resellerItemsList {get;set;} 
    
    public OppProdsLineItemsCtrl(){
        totalLocations = 0;
        String baseUrl = System.URL.getSalesforceBaseUrl().toExternalForm();
        
        System.debug('baseUrl =' + baseUrl);
        procssWorkURL = baseUrl+'/p/process/ProcessInstanceWorkitemWizardStageManager?id=';
    }
    
    public List<Opportunity> getopptys()
    {
        
        System.debug(':: opportunityId :: '+opportunityId);
        List<Opportunity> oppty;
        listOPLI = new List<OpportunityLineItem>();
        resellerItemsList = new List<Reseller_Billing__c>();
        
        try{
            //BIRDEYE-91120 -Prevent Partner deals with less than 70% locations
            oppty = [SELECT CurrencyIsoCode,Name,Billing_Frequency__c, Payments_Billing__c, Reserve_Fund__c, Payment_Term__c,Payment_Mode__c,RecordType.Name,Type,Term__c,Term_in_Months_and_Days__c,Renewal_Term__c,Account.Name, Annual_Revenue__c, Amount, TotalDiscount__c, Discount_Reason__c, Setup_Fees__c,Subscription_Days__c,Step_To_Improve_Retention_Score__c,Retention_Score__c,
                     Setup_fee_discount_reason__c,Approval_Type__c,Contract_Start_Date__c,Subscription_Months__c,Auto_Renewal__c,Industry__c,Special_Terms__c,Owner.Name,CloseDate,Upsell_Type__c, Business_Locations_new__c,Billed_Locations__c,Opportunity_Sales_Segment__c,Reason_for_Non_Annual_Billing__c,Account.Partner_s_Clients_Locations__c,Solution_Engineer__c,Solution_Engineer__r.Name,Solution_Engineer_Note__c,
                     (SELECT Id, Name, ListPrice__c,Product2.Name, Subscription_Months__c,Product2.ProductType__c,IsDLCTaken__c,Product2.Group_by__c,
                      TotalPrice, UnitPrice, Quantity, Discount__c,Service_Fee__c,Service_Fee_Sell_Price__c,Transaction_Fee__c,Transaction_Fee_Sell_Price__c,Transaction_Fee_Max__c,Transaction_Fee_Sell_Price_Max__c  FROM OpportunityLineItems Order By Product2.ProductType__c),(Select Id,Name,Product__r.Name,Price__c,List_Price__c,Unit_Price__c,Start_Qty__c,End_Qty__c,Min_Qty__c,Discount__c from Reseller_Billings__r Order By Name ASC) FROM Opportunity WHERE Id =: opportunityId];
            
            System.debug(':: oppty :: '+oppty);
            if(oppty != null && oppty.size() >0){
                for(Opportunity objOpp : oppty){
                    
                    //initialising the reseller billing items for channel opportunity
					//BIRDEYE-992672-Sushant
                    if (objOpp.RecordType.Name == 'Channel')
                    {
                        for (Reseller_Billing__c rilObj : objOpp.Reseller_Billings__r)
                        {
                            if (rilObj.Product__r.Name == 'Reseller Cobranded' || rilObj.Product__r.Name == 'Reseller Whitelabel')
                            {
                                if ((rilObj.Min_Qty__c >= rilObj.Start_Qty__c) && (rilObj.Min_Qty__c <= rilObj.End_Qty__c))
                                {
                                    resellerItemsList.add(rilObj);
                                }
                            }
                            
                            else
                            {
                            	resellerItemsList.add(rilObj);    
                            }  
                        }  
                    }
					
                    
                    if(String.isEmpty(objOpp.Upsell_Type__c)){
                        System.debug(':: objOpp.OpportunityLineItems :: '+objOpp.OpportunityLineItems);
                        for(OpportunityLineItem objOPL : objOpp.OpportunityLineItems){
                            if(objOPL.Product2.ProductType__c  == System.label.Bundle_Product){
                                totalLocations = Integer.valueOf(objOPL.Quantity);
                            }
                            
                            specialMonthOrDays = 'Subscription Term (In months):';
                            specialMonthOrDaysVal = Integer.valueOf(objOpp.Subscription_Months__c);
                            listOPLI.add(objOPL);
                        }
                        
                    }else if(objOpp.Upsell_Type__c == System.label.Add_Add_Ons_Product){
                        for(OpportunityLineItem objOPL : objOpp.OpportunityLineItems){
                            if(objOPL.Product2.ProductType__c  != System.label.Bundle_Product){
                                listOPLI.add(objOPL);
                            }
                        } 
                    }else{
                        for(OpportunityLineItem objOPL : objOpp.OpportunityLineItems){
                            if(objOPL.Product2.ProductType__c  == System.label.Bundle_Product){
                                totalLocations = Integer.valueOf(objOPL.Quantity);
                            }
                            if(objOPL.Product2.Group_by__c=='10DLC'){
                                if(objOPL.IsDLCTaken__c==true){
                                    listOPLI.add(objOPL);
                                }
                            }else{
                                listOPLI.add(objOPL);
                            }
                            
                        }
                        
                        if(objOpp.Upsell_Type__c == System.label.Re_Contract){
                            specialMonthOrDays = 'Subscription Term (In months):';
                            specialMonthOrDaysVal = Integer.valueOf(objOpp.Subscription_Months__c);
                        }else{
                            specialMonthOrDays = 'Subscription Term (In Days):';
                            specialMonthOrDaysVal = Integer.valueOf(objOpp.Subscription_Days__c);
                        }
                        
                    }
                    
                }
                /*if(oppty[0].Setup_Fees_Discount__c >0){
                    setFeeDiscount = oppty[0].Setup_Fees_Discount__c;
                }else{
                    setFeeDiscount = 0.00;
                }*/
                
            }
            
            List<ProcessInstanceWorkitem> objPIWI = [SELECT Id FROM ProcessInstanceWorkitem WHERE ProcessInstance.Status = 'Pending' AND ProcessInstance.TargetObjectId =: opportunityId];
            System.debug(':: objPIWI :: '+objPIWI);
            if(flag){
                String processId = '';
                if(objPIWI != null && objPIWI.size() >0){
                    processId = objPIWI[0].Id;
                }
                procssWorkURL = procssWorkURL+processId;
                flag = false;
            }
            
        }catch(Exception ex){
        //    ExceptionHandler.logInsertORUpdateError('OppProdsLineItemsCtrl', 'getopptys', ex.getLineNumber(), ex.getMessage(), ex.getTypeName());
        	Log.get().publish(ex, 'OppProdsLineItemsCtrl.getopptys');
        }
        
        System.debug(':: procssWorkURL :: '+procssWorkURL);
        
        return oppty;
    }
}