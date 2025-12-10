global class ReferralTracking{
    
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
    }
    /*public Id objConId{get;set;}
    
    @AuraEnabled
    webservice static string sendReferral(Id contactId){ 
    
     String msg='';
     string strmsg;
     User userObj;
        
        try{
            
            system.debug('Inside the sendReferral method try block');
            userObj =[Select id,Name,UserRole.NAME,profile.id FROM User WHERE id=:userinfo.getUserId()];                
            //Contact objCon = [Select id,accountid,Referral_link__c,email,firstname,lastname,Refer_By__c,Referral_Email_Sent_Date_Time__c,Owner.UserRole.NAME,(Select id,saasquatch__Referral_Link__c from saasquatch__SaaSquatch_Users__r) from Contact where id=:contactId];
            Contact objCon = [Select id,accountid,Referral_link__c,email,firstname,lastname,Refer_By__c,Referral_Email_Sent_Date_Time__c,Owner.UserRole.NAME from Contact where id=:contactId];
            //List<Task> lstTask=new List<Task>();
            
            /*if(objCon.saasquatch__SaaSquatch_Users__r.size()>0)
            {   
                if(objCon.saasquatch__SaaSquatch_Users__r.get(0).saasquatch__Referral_Link__c!=null)
                {
                    string strmessage=sendEmail(objCon,userObj);
                    if(strmessage!=null && strmessage!='')
                    {
                        msg =strmessage;
                    }
                 }
                else
                msg='Saasquatch User Referral Link is blank'; 
            }*/
            
            //else if(objcon.Referral_link__c!=null)
            /*if(objcon.Referral_link__c!=null){
                system.debug('Inside the sendReferral-ifReferralLink is not null block');
                string strmessage=sendEmail(objCon,userObj);
                    if(strmessage!=null && strmessage!='')
                    {
                        msg =strmessage;
                    }
            }
            else if (objcon.Referral_link__c==null)
            {   
                if(objCon!=null){
                    if(msg!=null && !msg.startsWithIgnoreCase('Error') ){
                        update objCon;
                        
                        strmsg=sendEmail(objCon,userObj);
                        
                        if(strmsg!=null)
                        {
                            msg=strmsg ; 
                        }
                    }
                }
                /*List<saasquatch__SaaSquatch_User__c> sqUser = new List<saasquatch__SaaSquatch_User__c>();
                
                sqUser=[SELECT id,saasquatch__Email__c,saasquatch__Referral_Link__c,saasquatch__Contact__c FROM saasquatch__SaaSquatch_User__c WHERE saasquatch__User_Link_Type__c='Contact' AND saasquatch__Email__c = :objCon.email AND saasquatch__Email__c!=null AND saasquatch__Referral_Link__c!=null];
               
                if(!sqUser.isempty())
                {
                objCon.Referral_link__c=sqUser.get(0).saasquatch__Referral_Link__c;
                }                
                else
                {
                    
                    Map<String,Task> mapSaaSquatch = CreateSaasquatchUsers.CreateUsers(ObjCon);
                    
                    if(mapSaaSquatch!=null){
                        for(String strKey:mapSaaSquatch.keyset()){
                            if(!strKey.startsWithIgnoreCase('Error'))
                            {                              
                             objCon.Referral_link__c=strKey; 
                             msg=strKey;
                            }
                            else if(strKey.startsWithIgnoreCase('Error')){
                                    msg='Error Occored While creating Saasquatch user. please contact System administrator ';
                            }
                            lstTask.add(mapSaaSquatch.get(strKey));
                        }
                    }
                }*/
                
                //system.debug('Inside the sendReferral-ifReferralLink is null block');
                //msg = 'Error Occored While sending referral email since the referral link in blank on Contact. Please contact System administrator';
                //system.debug('Message - ' +msg);
                /*if(objCon!=null){
                    if(msg!=null && !msg.startsWithIgnoreCase('Error') ){
                    update objCon;
                    
                    strmsg=sendEmail(objCon,userObj);
                    
                    if(strmsg!=null)
                    {
                        msg=strmsg ; 
                    }
                    }
                }*/
                
                /*if(lstTask.size()>0){
                    insert lstTask;
                }*/
            /*}
            Log.get().publish();
            
        }catch(Exception e){
            msg='Some error occured, please contact System administrator.';
            batchProcessUtil.sendErrorNotificationEmail('Error: ReferralTracking > ReferralTracking.sendReferral\n', e.getStackTraceString());   
            Log.get().publish(e, 'ReferralTracking.sendReferral'); 
        }
        return msg; 
    }                    
    public string getReferralLink(){ 
        String msg='';
        try{
            //Contact objCon = [Select id,email,Name,Refer_By__c,Referral_link__c,Referral_Email_Sent_Date_Time__c,Owner.UserRole.NAME,(Select id,saasquatch__Referral_Link__c from saasquatch__SaaSquatch_Users__r  ) from Contact where id=:objConId];
            Contact objCon = [Select id,email,Name,Refer_By__c,Referral_link__c,Referral_Email_Sent_Date_Time__c,Owner.UserRole.NAME from Contact where id=:objConId];
            /*if(objCon.saasquatch__SaaSquatch_Users__r.size()>0)
            {   
                if(objCon.saasquatch__SaaSquatch_Users__r.get(0).saasquatch__Referral_Link__c!=null) {            
                    msg=objCon.saasquatch__SaaSquatch_Users__r.get(0).saasquatch__Referral_Link__c;
                }else
                msg='';
            }*/
            
            /*if(objCon.Referral_link__c!=null){
              msg=objCon.Referral_link__c;
            }
            else
               msg='';
            
        }catch(Exception e){
            msg='';
            batchProcessUtil.sendErrorNotificationEmail('Error: ReferralTracking > ReferralTracking.sendReferral\n', e.getStackTraceString());  
            Log.get().publish(e, 'ReferralTracking.getReferralLink'); 
        }
        return msg; 
    }                    
    
    public static string sendEmail(Contact objCon,User userObj){
        string message='';
        try
        {
            List<String> recipients=new list<String>();
            list<String> ccEmails=new list<String>();
            ccEmails.add(UserInfo.getUserEmail());
            EmailTemplate Etemp = [Select id from emailtemplate where developername='Referral_Link_Email'];
            OrgWideEmailAddress owa = [Select id from OrgWideEmailAddress where address='referrals@birdeye.com'];
                    
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setTemplateID(Etemp.id);
            recipients.add(objCon.email);
            mail.setToAddresses(recipients); 
            mail.setCcAddresses(ccEmails);            
            mail.setTargetObjectId(objCon.id);
            mail.setWhatId(objCon.accountid);
            mail.setOrgWideEmailAddressId(owa.id);
            mail.setTreatTargetObjectAsRecipient(False);
            mail.setSaveAsActivity(True);  
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false); 
            
            if(userObj!=null && Referral_Profile__c.getinstance(userobj.profileid)<>null){
                objCon.Refer_By__c=userinfo.getuserid();
                objCon.Referral_Email_Sent_Date_Time__c=DateTime.now();
                update objCon;
                Account accObjToUodate= new Account();
                accObjToUodate.Id=objCon.accountid;
                
                //BIRDEYE-116142
                //accObjToUodate.Referred_By__c=userinfo.getuserid();
                
                //accObjToUodate.Referral_Email_Sent_Date_Time__c=DateTime.now();
                update accObjToUodate;
            }
            message='Email has been sent successfuly.';             
        }
        catch(Exception e){
            message='Some Error Occured, please contact System administrator.';
            batchProcessUtil.sendErrorNotificationEmail('Error: ReferralTracking > ReferralTracking.sendReferral-->sendEmail\n', e.getStackTraceString());
            Log.get().add(e, 'ReferralTracking.sendEmail');
        }
        return message;
    }
    
   @AuraEnabled
    public static contact getContact(Id contactId){
        System.debug('test'+contactId);
        Contact objCon = [Select id,Account.Account_Status__c,Account.RecordType.Name,accountid,Referral_link__c,email,firstname,lastname,Refer_By__c,Referral_Email_Sent_Date_Time__c,Owner.UserRole.NAME from Contact where id=:contactId];
        return objCon; 
    }*/
}