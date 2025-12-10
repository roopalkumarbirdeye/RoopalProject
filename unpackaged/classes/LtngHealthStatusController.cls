public  class LtngHealthStatusController {
    

    @AuraEnabled(Cacheable =true)
    public static List<Account> accountDetails(string businessNumber){

        List<Account> accountList = new List<Account>([Select Platform_Account_Type__c From Account where AccountNumber=:businessNumber Limit 1]);
        
        return accountList;
    
    }


    @AuraEnabled(Cacheable =true)
    public static String HealthStatusDetails(string businessNumber,string enterpriseId){
        //List<HealthStatusWrapper> statusWrap;
        List<HealthStatusWrapper> statusWrapper = new list<HealthStatusWrapper>();
        
        try{
            String endPointUrl='';
            //List<Account> accountList = new List<Account>([Select Platform_Account_Type__c From Account where AccountNumber=:businessNumber Limit 1]);
            API_Config__c apiConfig = API_Config__c.getInstance('AccountHealthStatus');

            System.debug(':: apiConfig :: '+apiConfig );
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
           
            endPointUrl=endPointUrl.replace('{enterprise_id}',enterpriseId);
            endPointUrl=endPointUrl.replace('{enterpriseNumber}',businessNumber);
            //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
           // endPointUrl=endPointUrl.replace('{apiKey}',apiConfig.BirdEye_API_Key__c);
           //endPointUrl='https://bizappsapi.birdeye.com/operations/sfdc/accounthealthstatus/597787?enterpriseNumber=155309995488334';
            System.debug(':: endPointUrl :: '+endPointUrl);
            /*request.setEndpoint(endPointUrl);
            request.setMethod('GET');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');*/
            
            request = UtilityClass.createRequest('GET', endPointUrl, businessNumber, null, null, null);
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 200){
                ///statusWrapper = (List<HealthStatusWrapper>) JSON.deserialize(response.getBody(), List<HealthStatusWrapper>.class);
                return response.getBody();
            }
            else{
                batchProcessUtil.sendErrorNotificationEmail ('Error: Controller > HealthStatusPageCntrl.HealthStatusDetails\n','REQUEST: '+request+'\n'+'RESPONSE:'+response );
                Log.get().publish('Request : '+request+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'LtngHealthStatusController.HealthStatusDetails', null);
            }
        }
        
        catch(Exception e)
        {   
            
            batchProcessUtil.sendErrorNotificationEmail ('Error: Controller > HealthStatusPageCntrl.HealthStatusDetails\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'LtngHealthStatusController.HealthStatusDetails'); 
        }
        
        return 'statusWrapper';
    }

    @AuraEnabled(Cacheable =true)
    public static string fetchDownloadDetails(string businessNumber,string enterpriseId){
        String endPointUrl='';
        try{
            
            
            API_Config__c apiConfig = API_Config__c.getInstance('DownloadHealthScore');
            System.debug(':: apiConfig :: '+apiConfig );
            //Http http = new Http();
            //HttpRequest request = new HttpRequest();
            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
            endPointUrl=endPointUrl.replace('{enterpriseId}',enterpriseId);
            system.debug(endPointUrl);
            endPointUrl=endPointUrl.replace('{enterpriseNumber}',businessNumber);
            system.debug(endPointUrl);
            //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
          //  endPointUrl=endPointUrl.replace('{apiKey}',apiConfig.BirdEye_API_Key__c);
            system.debug(endPointUrl);
            System.debug(':: endPointUrl :: '+endPointUrl);
            
        }
        
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Controller > HealthStatusPageCntrl.getDownload\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'LtngHealthStatusController.fetchDownloadDetails');
        }
        return endPointUrl;
    }
    
    public class HealthStatusWrapper{
        @AuraEnabled
        public String name{get;set;}
        @AuraEnabled
        public String businessNumber{get;set;}
        @AuraEnabled
        public String healthScore{get;set;}
        @AuraEnabled
        public String facebookIntegrated{get;set;}
        @AuraEnabled
        public String gmbIntegrated{get;set;}
        @AuraEnabled
        public String landlineTextingEnabled{get;set;}
        @AuraEnabled
        public String addingContact{get;set;}
        @AuraEnabled
        public String reviewWidget{get;set;}
        @AuraEnabled
        public String crmIntegrated{get;set;}
        @AuraEnabled
        public String googleIncluded{get;set;}
        @AuraEnabled
        public String generateReview{get;set;}
        @AuraEnabled
        public String reviewResponse{get;set;}
        @AuraEnabled
        public String listingFixed{get;set;}
        @AuraEnabled
        public String webchatInstalled{get;set;}
        @AuraEnabled
        public String webchatReceived{get;set;}
        @AuraEnabled
        public String webchatReply{get;set;}
        @AuraEnabled
        public String surveyRunning{get;set;}
        @AuraEnabled
        public String surveyResponse{get;set;}
        @AuraEnabled
        public String ticketingCreated{get;set;}
        @AuraEnabled
        public String insightsCreated{get;set;}
        @AuraEnabled
        public String benchmarkingAdded{get;set;}
        @AuraEnabled
        public String receptionistEnabled{get;set;}
        @AuraEnabled
        public String referralsReceived{get;set;}
        @AuraEnabled
        public String subResellerName{get;set;}
        @AuraEnabled
        public String enterpriseName{get;set;}
        @AuraEnabled
        public String tenPlusBookingReceived{get;set;}
        @AuraEnabled
        public String fiftyPlusRemindersSent{get;set;}
        @AuraEnabled
        public String onePlusGooglePost{get;set;}
        @AuraEnabled
        public String onePlusInstagramPost{get;set;}
        @AuraEnabled
        public String onePlusFacebookPost{get;set;}
        @AuraEnabled
        public String x_platformAccountType{get;set;}
        @AuraEnabled
        public String generateOnePlusReview{get;set;}
        
    }
}