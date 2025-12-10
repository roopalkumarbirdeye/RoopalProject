public class BillFlowUtility {
    
    public static String ConvertToMultilocation(String accountNumber){
        String apiMessage;
        try{
            System.debug(':: accountNumber ~ SelectProdUtility :: '+accountNumber);
            
            //String apiMessage;
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'MultiLocationAPI'];
            System.debug(':: listMtd :: '+listAPIConfig);
            RestResponseWrapper objRestWrap = new RestResponseWrapper();
            Http http = new Http();
            /*HttpRequest request = new HttpRequest();
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+accountNumber:'';
            System.debug(':: endPointUrl :: '+endPointUrl);
            request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');*/
            
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+accountNumber:'';
            HttpRequest request = UtilityClass.createRequest('POST', endPointUrl, accountNumber, null, null, null);
            System.debug(':: request :: '+request);
            
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getBody());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug(':: mapResults businessId :: '+mapResults.get('businessId'));
                apiMessage='Success';
            }
            else{
                apiMessage='Error';
            }
            Log.get().publish('Account Number :'+accountNumber+'\n'+'Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'BillFlowUtility.ConvertToMultilocation', null);
            
            //return apiMessage;
        }Catch(Exception e)
        {   
            apiMessage='Error';
            batchProcessUtil.sendErrorNotificationEmail ('Error: Class > BillFlowUtility.convertToMultilocation\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'BillFlowUtility.ConvertToMultilocation');
        } 
        return apiMessage;     
    }
    
    @Future(callout=true)
    public static void ConvertToMultilocationAndUpdate(String accountNumber, String oppId){
        String apiMessage;
        try{
            System.debug(':: accountNumber ~ SelectProdUtility :: '+accountNumber);
            
            
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'MultiLocationAPI'];
            System.debug(':: listMtd :: '+listAPIConfig);
            RestResponseWrapper objRestWrap = new RestResponseWrapper();
            Http http = new Http();
            /*HttpRequest request = new HttpRequest();
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+accountNumber:'';
            System.debug(':: endPointUrl :: '+endPointUrl);
            request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');*/
            
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+accountNumber:'';
            HttpRequest request = UtilityClass.createRequest('POST', endPointUrl, accountNumber, null, null,null);
            System.debug(':: request :: '+request);
            
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getBody());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug(':: mapResults businessId :: '+mapResults.get('businessId'));
                apiMessage='Success';
            }
            else{
                apiMessage='Error';
            }
            
            Log.get().publish('Account Number :'+accountNumber+'\n'+'Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'BillFlowUtility.ConvertToMultilocationAndUpdate', oppId);
            if(apiMessage == 'Success'){
                if(String.isNotEmpty(oppId)){
                    Opportunity opportunityRecord = [SELECT AccountId FROM Opportunity WHERE Id =: oppId];
                    System.debug(':: opportunityRecord :: '+opportunityRecord);
                    Account objAcc = new Account(Id=opportunityRecord.AccountId, Business_Type__c = 'Multiple location');
                    System.debug(':: objAcc :: '+objAcc);
                    if(objAcc != null)
                        update objAcc;
                }
            }
        }Catch(Exception e)
        {   
            apiMessage='Error';
            batchProcessUtil.sendErrorNotificationEmail ('Error: Class > BillFlowUtility.ConvertToMultilocationAndUpdate\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'BillFlowUtility.ConvertToMultilocationAndUpdate');
        }
    }
    public class RestResponseWrapper{
        
        @AuraEnabled
        public String retMessage;
        @AuraEnabled
        public String accNumber;
        @AuraEnabled
        public string Token;
        
        public RestResponseWrapper(){
            this.retMessage = '';
            this.accNumber = '';
        }
    }
}