public without Sharing class CustomerWelcomeEmailClass {
    public static List<UserResponse> listUserResponse {get;set;}
    public CustomerWelcomeEmailClass(ApexPages.StandardController controller){
        listUserResponse = new List<UserResponse>();
    }

    public static void createUserOnContact(){
        try{
            listUserResponse = new List<UserResponse>();
            String conId = ApexPages.currentPage().getParameters().get('Id');
            List<Contact> conList = new List<Contact>([SELECT Id,Name,FirstName,LastName,Birdeye_Password__c, Welcome_Email_Sent__c, AccountId,Account.AccountNumber,Account.Onboard_Rep__c,Account.Onboard_Rep__r.email ,Phone,MobilePhone, Email,Title,User_Title__c FROM Contact WHERE Id=:conId LIMIT 1]);
            if(conList.size()>0){
                contact con = conList[0];
                UserResponse userResponse = new UserResponse();
                userResponse.userName = con.Name;
                userResponse.userId = con.Email;
                if(String.isBlank(con.Birdeye_Password__c)){ 
                    listUserResponse = createUserAPIResponse(con);
                    if(listUserResponse[0].status == 'Success'){
                        con.Welcome_Email_Sent__c = true;
                        update con;
                        sendNotification(new LIST<Contact>{con});
                    }
                }else if(con.Welcome_Email_Sent__c==false){
                    con.Welcome_Email_Sent__c = true;
                    update con;
                    sendNotification(new LIST<Contact>{con});
                    userResponse.message = 'Welcome email sent to customer.';
                    userResponse.status = 'Success';
                    listUserResponse.add(userResponse);
                }else{
                    userResponse.message = 'Welcome email already sent to customer. Please disable welcome email sent on contact and try again.';
                    userResponse.status = 'Warning';
                    listUserResponse.add(userResponse);
                }
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CustomerWelcomeEmailClass.createUserOnContact\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().publish(ex, 'CustomerWelcomeEmailClass.createUserOnContact'); 
        }
        
    }

    @future (callout=true)
    public static void createUserAndSendEmail(Set<Id> accIds){
        createUser(accIds);
    }
    
    public static void createUser(Set<Id> accIds){
        try{
            List<Contact> listContact = new List<Contact>();
            API_Config__c apiConfig = API_Config__c.getValues('CustomerSignupAPI');
            system.debug('--------'+apiConfig);
            for(Account acc : [SELECT Id,Name,AccountNumber, (SELECT Id,Name,FirstName,LastName,Birdeye_Password__c,Welcome_Email_Sent__c,AccountId,Account.AccountNumber,Account.Onboard_Rep__c,Account.Onboard_Rep__r.email ,Phone,MobilePhone, Email,Title,User_Title__c FROM Contacts WHERE User_Title__c in ('Implementation POC') AND HasOptedOutOfEmail=false) FROM Account WHERE id=:accIds AND account_status__c in ('Active','Demo') AND Segment__c!='Channel' AND AccountNumber!=null]){
                for(Contact con: acc.Contacts){
                    if(String.isBlank(con.Birdeye_Password__c)){ 
                        UserResponse userResponse = new UserResponse();
                        HttpResponse objRes = new Http().send(createUserAPIRequest(con,apiConfig));
                        Integer sCode = objRes.getStatusCode();
                        if(sCode == 200){
                            con.Welcome_Email_Sent__c = true;
                            listContact.add(con);
                        }
                    }
                }
            }
            if(listContact.size()>0){
                update listContact;
                sendNotification(listContact);
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CustomerWelcomeEmailClass.createUser\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  
            Log.get().publish(ex, 'CustomerWelcomeEmailClass.createUser'); 

        }
        
    }

    private static List<UserResponse> createUserAPIResponse(Contact con){
        API_Config__c apiConfig = API_Config__c.getValues('CustomerSignupAPI');
        listUserResponse = new List<UserResponse>();
        UserResponse userResponse = new UserResponse();
        HttpResponse objRes = new Http().send(createUserAPIRequest(con,apiConfig));
        Integer sCode = objRes.getStatusCode();
        String responseData= objRes.getBody();
        userResponse.userName = con.Name;
        userResponse.userId = con.Email;
        if(sCode == 200){                        
            userResponse.code = sCode;
            userResponse.message = 'Welcome email sent to customer.';
            userResponse.status = 'Success';
            System.debug('Review request is successfully sent');
        }else if(sCode==400 || sCode==401 || sCode==404 || sCode==409 || sCode==429){
            userResponse = (UserResponse) JSON.deserialize(responseData, UserResponse.class);
            userResponse.userName = con.Name;
            userResponse.userId = con.Email;
            userResponse.status = 'Failed';
            //System.debug(sCode+'Error'+userResponse);
        }else{
            System.debug(sCode+'Error');
            userResponse.code = sCode;
            userResponse.message = 'Error';
            userResponse.status = 'Failed';
            
        }
        listUserResponse.add(userResponse);
        return listUserResponse;
    }

    private static HttpRequest createUserAPIRequest(Contact con, API_Config__c apiConfig){
        HttpRequest  objReq = new HttpRequest();                        
        MAP<String,String> mapUserSignup = new MAP<String,String>();
        mapUserSignup.put('firstName',con.FirstName);
        mapUserSignup.put('lastName', con.LastName);
        mapUserSignup.put('userEmailId',con.Email);
        mapUserSignup.put('phone','');
        //mapUserSignup.put('phone',(con.Phone!=null ? con.Phone : con.MobilePhone));
        mapUserSignup.put('userRole','owner');
        String userPwd = randomString();
        con.Birdeye_Password__c = userPwd;
        mapUserSignup.put('userPassword',userPwd);                        
        mapUserSignup.put('sendInvite','false');    
        String requestBodyJson  = json.serialize(mapUserSignup);
        system.debug('----'+requestBodyJson);
        // objReq.setEndPoint(apiConfig.API_URL__c+'?api_key='+apiConfig.BirdEye_API_Key__c+'&bid='+con.Account.AccountNumber);
        //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
        /*objReq.setEndPoint(apiConfig.API_URL__c+'?bid='+con.Account.AccountNumber);
        objReq.setMethod('POST');
        objReq.setHeader('Content-Type', 'application/json');
        objReq.setHeader('Accept','application/json');
        objReq.setBody(requestBodyJson);*/
        
        objReq = UtilityClass.createRequest('POST', apiConfig.API_URL__c+'?bid='+con.Account.AccountNumber, con.Account.AccountNumber, null, requestBodyJson, null);
        return objReq;
    }

    
    
    private static string randomString(){
        String randomStr;     
        Integer len = 5;
        Blob blobKey = crypto.generateAesKey(128);
        String key = EncodingUtil.convertToHex(blobKey);
        randomStr = 'Ab1'+key.substring(0,len);
        return randomStr;
    }
    
    public static void sendNotification(List<Contact> listContact){
        Map<Id,List<Contact>> mapContact = new Map<Id,List<Contact>>();
        for(Contact con: listContact){
            if(mapContact.containskey(con.AccountId)){
                mapContact.get(con.AccountId).add(con);
            }else{
                mapContact.put(con.AccountId, new List<Contact>{con});
            }
        }
        
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'onboard@birdeye.com'];
        Emailtemplate ETemp = [select id,name from emailtemplate where developername='Welcome_Email_Onboarding'];
        Messaging.SingleEmailMessage mail;
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        List<String> recipients = new List<String>();
        for(Id accId : mapContact.keyset()){
            
            String onboarRep = '';
            for(Contact con: mapContact.get(accId)){
                mail = new Messaging.SingleEmailMessage();
                recipients = new List<String>();
                mail.setTemplateID(Etemp.id); 
                recipients.add(con.email);                
                mail.setToAddresses(recipients); 
                mail.setTargetObjectId(con.Id);
                mail.setWhatId(accId);
                mail.setTreatTargetObjectAsRecipient(False);
                mail.setSaveAsActivity(true);
                if (owea.size() > 0){
                    mail.setOrgWideEmailAddressId(owea.get(0).Id);
                }
                if(con.Account.Onboard_Rep__c!=null){
                    onboarRep = con.Account.Onboard_Rep__r.email;
                }
                if(onboarRep!=''){
                    mail.setreplyto(onboarRep);
                }else{
                    mail.setreplyto('onboard@birdeye.com');
                }  
                allmsg.add(mail);
                }
            
        }
        if(!allmsg.isempty()){
            Messaging.sendEmail(allmsg,false); 
        }
    }
    
    public class UserResponse{
       @auraEnabled public Integer code {get;set;}
       @auraEnabled public String userName {get;set;}
       @auraEnabled public String userId {get;set;}
       @auraEnabled public String message {get;set;}
       @auraEnabled public String status {get;set;}
        
    }
}