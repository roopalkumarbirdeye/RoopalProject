/*
    Name: LeadAddUser 
    Created Date: 2 Nov 2018
    Author:
    Description: 
    Related Components: Add User (Custom detail js button on lead)

*/
global with sharing class LeadAddUser {

    // Get lead add user (signup) custom setting config.
    public static Lead_add_user_config__c getleadSignupConfig(){
        Lead_add_user_config__c leadSignupConfig = new Lead_add_user_config__c();
        if(Lead_add_user_config__c.getInstance('Lead Add User') != null){
            leadSignupConfig = Lead_add_user_config__c.getInstance('Lead Add User');
        }
        return leadSignupConfig;
    }    
    
     // Add User - lead detail custom button : 2 Nov 2018
    webservice static string addUserAction(String[] leadIds) {
        return callSignupApi(leadIds, true);
    }
    
     
    /*Lightning Enable Action for Add User
      Owner- Faisal Khan
    */ 
    @AuraEnabled
    public static wrapperUserLeadDetail getUserLeadDetails(Id userId,Id leadId) {
        List<Id> leadIdList=new List<Id>();
        leadIdList.add(leadId);
        system.debug('I am in UserId'+UserId);
        system.debug('I am in UserId'+Leadid);
        
        wrapperUserLeadDetail returnWrapperClass = new wrapperUserLeadDetail();        
        returnWrapperClass.Response='error';
        
        User u=[Select id,Profile.Name from User where Id=:userId];
        //FreeTrial__c - BIRDEYE-98975
        Lead ld=[Select id,Owner.Id,BirdEye_URL__c,Owner.Email from Lead where Id=:leadId];
        
        
        if(u!=null && ld!=null && (u.id==ld.Owner.Id || u.Profile.Name=='System Administrator')){
            
            if(ld.BirdEye_URL__c!=null && ld.BirdEye_URL__c.trim().length()>0 && ld.BirdEye_URL__c.startsWithIgnoreCase('https://birdeye.com/')) // && ld.FreeTrial__c
            {
            //    if(ld.Owner.Email!=ld.Birdeye_Employee_Username__c){
                    
                    returnWrapperClass.Response=callSignupApi(leadIdList,true);
            //    }
            }
        }
        
        returnWrapperClass.profileName=u.Profile.Name;
        returnWrapperClass.LeadObj=ld;
        system.debug('I am in returnWrapperClass'+returnWrapperClass);
        
        return returnWrapperClass;
        
    }
    
    public class wrapperUserLeadDetail{
        
        @AuraEnabled
        public string profileName;
        @AuraEnabled
        public Lead LeadObj;
        @AuraEnabled
        public string Response;
        
    }
    
    //https://birdeye.atlassian.net/browse/BIRDEYE-35344
    @future(callout=true)
    public static void addUser(List<id> leadIds)
    {
    if(!leadIds.isempty())
    callSignupApi(leadIds,false);
    }
    
   
    // Add User signup api call : 2 Nov 2018, Invoking from custom button click
    public static String callSignupApi(List<Id> leadIds, Boolean buttonAction){
        String APICallMessage = '';
        try{
            // Get custom setting configuration            
            Lead_add_user_config__c signupconfig = getleadSignupConfig();
            
            List<Lead> Leads = new List<Lead>();
            List<Task> Activities = new List<Task>();
            HttpRequest  objReq = new HttpRequest();
            HttpResponse objRes = new HttpResponse();
            String requestBodyJson = '';
            String BusinessId = '';
            
            for(Lead objlead :[SELECT Id, Name, BirdEye_URL__c, Owner.Email,Owner.FirstName,Owner.LastName FROM Lead WHERE Id IN : leadIds]){
                
                objReq = new HttpRequest();
                objRes = new HttpResponse();
                requestBodyJson = '';
                List<String> urlParts = objlead.BirdEye_URL__c.SPLIT('-');
                BusinessId = urlParts.get(urlParts.size() - 1);
              
                Map<String, Object> postData = new Map<String, Object>{
                    'userEmailId' => objlead.Owner.Email ,'lastName'=> objlead.Owner.LastName                                  
                }; 
                if(objlead.Owner.FirstName<>null ){
                postData.put('firstName',objlead.Owner.FirstName);
                }           
                requestBodyJson = JSON.serialize( postData );
                system.debug('requestBodyJson -->'+requestBodyJson);
                System.debug('##---requestBodyJson--- '+ requestBodyJson);
                //String apiEndPoint = signupconfig.Api_url__c+'?api_key='+ signupconfig.Api_key__c +'&bid='+BusinessId;
                //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
                String apiEndPoint = signupconfig.Api_url__c +'?bid='+BusinessId;
             
                objReq.setEndPoint(apiEndPoint);
                
                if(signupconfig.Api_timeout__c != null)
                    objReq.setTimeout((Integer)signupconfig.Api_timeout__c);
                
                objReq.setMethod('POST');
                objReq.setHeader('Content-Type', 'application/json');
                objReq.setHeader('Accept','application/json');
                objReq.setBody(requestBodyJson);
                
                String response;
                Integer statusCode = null;
                String apiStatus = 'Failed';
                
                
                objRes = new Http().send(objReq); 
                response = objRes.getBody();     
                statusCode = objRes.getStatusCode(); 
                                         
                System.debug('## Resp---' + response);
                   
                if(statusCode == 200){     
                    apiStatus = 'Success';
                    APICallMessage='Success';
                //    objlead.Birdeye_Employee_Username__c = objlead.Owner.Email;
                //    Leads.add(objlead);
                }else{
                    Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                    APICallMessage = 'Signup Failed: \n';
                    if(reponseData.containsKey('message')){
                        APICallMessage += String.valueOf( reponseData.get('message') );
                    }
                    batchProcessUtil.sendErrorNotificationEmail ('LeadAddUser.callSignupApi \n', APICallMessage+'\n\n'+response );
                }
           //     Log.get().add('Request : '+objReq+'\n'+'Status code : '+statusCode+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'LeadAddUser.callSignupApi', objlead.Id);
                Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+statusCode+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'LeadAddUser.callSignupApi', objlead.Id);
                
                Activities.add(new task(
                    Subject = ('Lead: '+objlead.Name+' | Signup '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                    Description = (apiStatus+'\n\n Endpoint: \n'+ apiEndPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+statusCode ),
                    WhoId = objlead.Id
                ));                       
            }
            
            if(Activities.size() > 0){
                insert Activities;
            }
            
        /*    if(Leads.size() > 0){
                update Leads;
            } */
            Log.get().publish();
                   
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: LeadAddUser.callSignupApi  \n',  ( e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString() )  );
            APICallMessage = 'Signup Failed: \n'+e.getMessage();
            Log.get().publish(e, 'LeadAddUser.callSignupApi');
            System.debug('LeadAddUser.callSignupApi Error Message: ' + e.getMessage());    
            System.debug('LeadAddUser.callSignupApi Error Cause: ' + e.getCause());    
            System.debug('LeadAddUser.callSignupApi Error Line number: ' + e.getLineNumber());    
            System.debug('LeadAddUser.callSignupApi Error Stack trace: ' + e.getStackTraceString());  
        }
        
        if(buttonAction){
            return APICallMessage;
        }else{
            return '';
        } 
    }
    
}