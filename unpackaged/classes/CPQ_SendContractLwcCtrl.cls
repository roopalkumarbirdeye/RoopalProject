public class CPQ_SendContractLwcCtrl {

    @auraEnabled
    public static Integer sendSbFlowInfoCpq(Id quoteId) { 
        try
        {
            SBQQ__Quote__c quoteRec = [Select id,SBQQ__Opportunity2__c,SBQQ__Opportunity2__r.Account.CPQ_Implementation_Details_Stored__c,SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c, SBQQ__Account__r.AccountNumber from SBQQ__Quote__c where id=:quoteId];
            Id oppId = quoteRec.SBQQ__Opportunity2__c;
            Boolean implDetAvlbl = quoteRec.SBQQ__Opportunity2__r.Account.CPQ_Implementation_Details_Stored__c;
            String salesSegment = quoteRec.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c;
            integer responseCode;


            if (implDetAvlbl && salesSegment!='Channel'){
            API_Config__c contractPageLink = API_Config__c.getInstance('ContractPageLink');    
            String url = contractPageLink.API_URL__c+oppId;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            /*request.setEndpoint(url);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');*/
            
            request = UtilityClass.createRequest('POST', url, quoteRec.SBQQ__Account__r.AccountNumber, null, null, null);
            HttpResponse res = http.send(request);
            system.debug(res.getBody());
            
            responseCode = res.getStatusCode();
            system.debug(responseCode);
            
            if (responseCode==202)
            {

                Opportunity opp = [Select id,name,Docusign_Status__c,SMB_WebFlow_Date_Time__c,Opportunity_Web_Checkout_Status__c,Prioritized_Requirements__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where id=:oppId] ;
                opp.Docusign_Status__c='Sent';
                opp.Opportunity_Web_Checkout_Status__c='Contract Sent';
                opp.SMB_WebFlow_Date_Time__c=system.now();
                opp.SMB_Self_Serve_Flow__c = true;
                update opp;                        
                
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'Cpq_SendContractLwcCtrl.sendSbFlowInfoCpq', oppId);
            }
            else
            {
                system.debug('HTTP Hit failed');
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : SMB Send Contract Hit Failed', 'Cpq_SendContractLwcCtrl.sendSbFlowInfoCpq', oppId);  
            }

            }

            else {
                responseCode = 123;
            }    
            
            return responseCode;
        }
        
        catch(exception e){
            Log.get().publish(e, 'Cpq_SendContractLwcCtrl.sendSbFlowInfoCpq');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Opportunity getOppData(Id quoteId){
        try {
            SBQQ__Quote__c quoteRec = [Select id,SBQQ__Opportunity2__c from SBQQ__Quote__c where id=:quoteId];
            Id oppId = quoteRec.SBQQ__Opportunity2__c;
            Opportunity opp = [Select id,name,Opportunity_Sales_Segment__c from Opportunity where id=:oppId];
            return opp;
            
        } catch (Exception e) {
            Log.get().publish(e, 'Cpq_SendContractLwcCtrl.getOppData');
            throw new AuraHandledException(e.getMessage());
        }
    }
}