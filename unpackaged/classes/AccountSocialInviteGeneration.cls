/*
Name: AccountSocialInviteGeneration 
Created Date: 16 Sep 2021
Author:Om Shankar
JIRA:
*/
public class AccountSocialInviteGeneration implements Queueable, Database.AllowsCallouts{ 
    API_Config__c apiConfig;
    String requestURL;
    List<Account> lstAAccountsToUpdate ;
    List<Account> lstAccounts;
    set<string> setOfFields=new set<string>{'Google_Invite__c','Facebook_Invite__c','LinkedIn_Invite__c','Instagram_Invite__c'};
        //Map<account,map<string,string>> mapaccIdTofieldsurl;
        Map<id,Account> mapaccIdTofieldsurl;
    public AccountSocialInviteGeneration (List<Account> lstAccounts){
        apiConfig = API_Config__c.getInstance('GenerateSocialLinks');
        if(lstAccounts!=null && !lstAccounts.isEmpty()){
            this.lstAccounts=new List<Account>();
            this.lstAccounts=lstAccounts;
            mapaccIdTofieldsurl=new Map<id,Account>();
            for(Account ac:lstAccounts){
                if(!mapaccIdTofieldsurl.containsKey(ac.Id)) {
                    mapaccIdTofieldsurl.put(ac.id,ac );
                }
            }
        }
    }
    
    
    
    public void execute(QueueableContext context) {
        
        try
        {
            string channelKey='';
            if(apiConfig<>null && apiConfig.Enabled__c &&  mapaccIdTofieldsurl<>null && !mapaccIdTofieldsurl.keySet().isEmpty())
            { 
                for(Account objAcc : mapaccIdTofieldsurl.values())      
                {                
                    
                    
                    SObject sObj=objAcc;
                    for(string fldName:setOfFields){
                    requestURL=apiConfig.API_URL__c;
                    
                    if(requestURL!=null){
                        //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
                        requestURL=requestURL.replace('{BusinessNumber}', objAcc.AccountNumber);
                      //  requestURL=requestURL.replace('{BirdEye_API_Key}', apiConfig.BirdEye_API_Key__c);
                    }
                        if(sObj.get(fldName)==null && fldName=='Google_Invite__c'){
                            requestURL=requestURL.replace('{channelKey}', 'gmb');
                            channelKey='gmb';
                        }
                        else if(sObj.get(fldName)==null && fldName=='Facebook_Invite__c'){
                            requestURL=requestURL.replace('{channelKey}', 'facebook');
                            channelKey='facebook';
                        }
                        /*else if(sObj.get(fldName)==null && fldName=='Twitter_Invite__c'){
                            requestURL=requestURL.replace('{channelKey}', 'twitter');
                            channelKey='twitter';
                        }*/
                        else if(sObj.get(fldName)==null && fldName=='LinkedIn_Invite__c'){
                            requestURL=requestURL.replace('{channelKey}', 'linkedin');
                            channelKey='linkedin';
                        }
                        else if(sObj.get(fldName)==null && fldName=='Instagram_Invite__c'){
                            requestURL=requestURL.replace('{channelKey}', 'instagram');
                            channelKey='instagram';
                        }
                        
                        system.debug(requestURL);
                        httpresponse response;         
                        Http http = new Http();
                        HttpRequest request = UtilityClass.createRequest('GET', requestURL, objAcc.AccountNumber , (Integer)apiConfig.Time_Out__c*1000, null, null );
                        /*HttpRequest request = new HttpRequest();
                        request.settimeout((Integer)apiConfig.Time_Out__c*1000);
                        request.setMethod('GET');
                        request.setHeader('Content-Type','application/json');
                        request.setHeader('Accept','application/json');
                        request.setEndpoint(requestURL);*/
                        response = new httpresponse();
                        
                        //if(!Test.isRunningTest())
                        //{   
                            
                            
                            request.setEndpoint(requestURL);                           
                            response = http.send(request);
                        //}
                        
                        /*if(Test.isRunningTest())
                        {
                            response.setstatuscode(200);
                        }
                        */
                        system.debug(response.getStatusCode()+'`testsociallinkreponse`'+response);
                        // If the request is successful
                        if(response.getStatusCode()==200) 
                        {  
                            responseWrapper resp = (responseWrapper)JSON.deserialize(response.getBody(), responseWrapper.class);
                            if(resp!=null){
                                //SObject sObj= mapaccIdTofieldsurl.get(objAcc.id);
                                
                                if(sObj.get('Google_Invite__c')==null && channelKey=='gmb'){
                                    sObj.put('Google_Invite__c',resp.url);
                                }
                                if(sObj.get('Facebook_Invite__c')==null && channelKey=='facebook'){
                                    sObj.put('Facebook_Invite__c',resp.url);
                                }
                                /*if(sObj.get('Twitter_Invite__c')==null && channelKey=='twitter'){
                                    sObj.put('Twitter_Invite__c',resp.url);
                                }*/
                                if(sObj.get('LinkedIn_Invite__c')==null && channelKey=='linkedin'){
                                    sObj.put('LinkedIn_Invite__c',resp.url);
                                }
                                if(sObj.get('Instagram_Invite__c')==null && channelKey=='instagram'){
                                    sObj.put('Instagram_Invite__c',resp.url);
                                }
                                //sObj.put('Social_Invite_Generated_Date__c',system.now());
                            }
                        }
                        else
                        {
                            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger>Account > AccountSocialInviteGeneration .execute\n',response.getbody()+'\n');
                            
                        }
                        Log.get().add('Request : '+request + '\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'AccountSocialInviteGeneration.execute', objAcc.Id);
                    }                   
                }  
                
                
                if(!mapaccIdTofieldsurl.isempty())
                {
                    update mapaccIdTofieldsurl.values();
                }
            } 
            Log.get().publish(); 
        }
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > AccountSocialInviteGeneration .execute\n',e.getmessage()+'\n'+e.getStackTraceString());
			Log.get().publish(e, 'AccountSocialInviteGeneration.execute'); 
        }
        
        
    }
    public class responseWrapper{
        public string channel{get;set;}
        public string url{get;set;}
    }
    
}