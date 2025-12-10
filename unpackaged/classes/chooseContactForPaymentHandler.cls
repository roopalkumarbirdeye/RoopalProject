public class chooseContactForPaymentHandler {
    
    @AuraEnabled
    public static List <Contact> fetchcontacts(id oppid) {
        Set<id> setaccount =new Set<id>();
        List<opportunity > opplist = new List<opportunity>();
        opplist=[Select id , accountid from opportunity where id =:oppid];
        for(opportunity opp:opplist){
            setaccount.add(opp.accountid);
        }
        List<Contact> Con = new list<Contact>();
        Con = [ SELECT Id, name, email,phone  FROM Contact where accountid in : setaccount];
        return Con;
        
    }
    
    @AuraEnabled
    public static void createContact(Contact Con) {
        
        insert Con;
    }
        
    @AuraEnabled
    public static String getaccountid(id oppid) {
        String accountrecordid =null;
        List<opportunity > opplist =New List<opportunity >();
        opplist=[Select id , accountId from opportunity where id =:oppid limit 1];
        for(opportunity opp:opplist){
            if(opp.Accountid !=null ){
                accountrecordid=opp.accountId;
            }
        }  
        return accountrecordid;
        
    }
    @AuraEnabled
    public static Map<String,String> Paymentlinkmethod(id OpportunityId, id contactId){
        Map<String,String> Responsemapofsubmit =new Map<String,String>();
        sendpaymentResponse obj;
        String apiMessage;
        List<Opportunity> opplistupdate =new List<Opportunity>();
        try{
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'BillingSetup'];
            Opportunity oppRec = [SELECT Id, Account.AccountNumber FROM Opportunity WHERE Id =: OpportunityId];
            System.debug(':: listMtd :: '+listAPIConfig);
            // RestResponseWrapper objRestWrap = new RestResponseWrapper();
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+'send/paymentlink?opportunityId='+OpportunityId+'&contactId='+contactId:'';
            //  String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+'send/paymentlink?opportunityId='+OpportunityId:'';
            
            System.debug(':: endPointUrl :: '+endPointUrl);
            /*request.setEndpoint(endPointUrl);
            request.setMethod('GET');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');*/
            System.debug(':: request :: '+request);
            
            request = UtilityClass.createRequest('GET', endPointUrl, oppRec.Account.AccountNumber, null, null, null);
            
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getBody());
            
            if (response.getStatusCode() == 200){
                
                // apiMessage ='Success';
                Map<String, Object> results = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                Object responsedetails = results.get('message');
                 System.debug('resultssuccess'+results);
                System.debug('resultsdeatilssuccess'+responsedetails);
                System.debug('response.detailresultssuccess'+response.getBody());
                obj = new sendpaymentResponse();
                obj.status = apiMessage;
                obj.errorMessage = String.valueOf(responsedetails);
                apiMessage =String.valueOf(responsedetails); 
                Responsemapofsubmit.put('Success', apiMessage);
                /* Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
System.debug(':: mapResults ' +mapResults);
apiMessage='Success';

List<Opportunity> Opplist = [Select id , Payment_Status__c from Opportunity where id =:OpportunityId];
if(Opplist !=null && Opplist.size()>0){
for (Opportunity opp : Opplist)  {
Opp.Payment_Status__c='Paid';
opplistupdate.add(Opp);
}
if(opplistupdate !=null && opplistupdate.size()>0){
update opplistupdate;
}
}*/
            }
            else if(response.getStatusCode() == 404) {
                Map<String, Object> results = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                Object responsedetails = results.get('error');
                apiMessage =String.valueOf(responsedetails);
                Responsemapofsubmit.put('Error', apiMessage);
            }
            else{
                // apiMessage='Error';
                
                Map<String, Object> results = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
                Object responsedetails = results.get('detail');
                System.debug('results'+results);
                System.debug('results2'+responsedetails);
                System.debug('response.detail'+response.getBody());
                
                obj = new sendpaymentResponse();
                obj.status = apiMessage;
                obj.errorMessage =  String.valueOf(responsedetails);
                // System.debug('response.detail'+response.getBody().details);
                apiMessage =String.valueOf(responsedetails);   
                 Responsemapofsubmit.put('Error', apiMessage);
            }
            Log.get().publish('Request : '+request+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'chooseContactForPaymentHandler.Paymentlinkmethod', OpportunityId);
            
        }
        Catch(Exception e)
        {  
            apiMessage='Error';
            // batchProcessUtil.sendErrorNotificationEmail ('Error: Class > PaymentLinkRestController.Paymentlinkmethod\n',e.getmessage()+'\n'+e.getStackTraceString());
        	Log.get().publish(e, 'chooseContactForPaymentHandler.Paymentlinkmethod');
        } 
        return Responsemapofsubmit; 
    }
    
    public class sendpaymentResponse{
        public String status{get;set;}
        public String errorMessage{get;set;}
    }
    
    @AuraEnabled 
    public static Map<String, String> getDepartmentFieldValue(){
        Map<String, String> options = new Map<String, String>();
        
        Schema.DescribeFieldResult fieldResult = Contact.Department__c.getDescribe();
        
        List<Schema.PicklistEntry> pValues = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pValues) {
            
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    
     @AuraEnabled 
    public static Map<String, String> getSeniorityFieldValue(){
        Map<String, String> options = new Map<String, String>();
        
        Schema.DescribeFieldResult fieldResult = Contact.Seniority_Level__c.getDescribe();
        
        List<Schema.PicklistEntry> pValues = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pValues) {
            
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
}