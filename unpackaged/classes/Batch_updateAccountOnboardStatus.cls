/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-57735
    @Change:New
    @Created Date:- 28th Nov  2019
    @Updated Date:- 10-06-2021 by Om SHankar as part of BIRDEYE-84682
    @Description :Batch class for updating all Account with onboard status as Pending whose reschedule Date is greater than 14 days
*/

global class Batch_updateAccountOnboardStatus implements Database.Batchable<sObject>,Database.Stateful{
    
    public String query{get;set;} 
    public Datetime fourteenDays;
    public List<String> exception_List;
    OrgWideEmailAddress owea;
    EmailTemplate  emailTemp;

    
    public Batch_updateAccountOnboardStatus()
    {
        exception_List = new List<String>();
        Integer days=Integer.valueof(Label.Account_Onboard_Status_Days);
        fourteenDays=Datetime.now().addDays(days);
        owea = [select Id from OrgWideEmailAddress where Address = 'admin@birdeye.com'];
        emailTemp = [SELECT Id FROM EmailTemplate WHERE DeveloperName =:'AccountOnboardStatusEmail' LIMIT 1];

        system.debug('------->>>------>>---fourteenDays->'+fourteenDays);
        initQuery();
    }

    public void initQuery()
    {         
        query='SELECT ID,owner.email,owner.name,Name FROM ACCOUNT WHERE' ;
        query=  BatchProcessUtil.initQuery(query,'AccOnbData','Query');
        system.debug('query inside initQueryCreate Final->'+query );
    } 
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        return Database.getQueryLocator(query);
    }   

    global void execute(Database.BatchableContext BC, List<Account> scope)
    {
        set<Id> setaccountId=new set<id>();
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        List<String> sendTo;
        List<String> ccRecipients = new List<String>();
        string emailString=Label.CC_Email;
        set<Id> setofownerId=new set<Id>();
        map<id,User> mapIdToManager=new map<id,User>();
        try
        {
            
            if(emailString.contains(',')){
                List<String> lstEmail=emailString.split(',');
                if(lstEmail.size()>0){
                    
                    for(String str:lstEmail){
                        ccRecipients.add(str);
                    }
                    
                }
            }
            
            else{
                ccRecipients.add(emailString);
            }

            for(Account acc:scope)
            {  
                
                acc.Onboard_Status__c='Reassigned to Sales';       
                
            }
            
            Database.SaveResult[] srList = Database.update(scope, false);
            
            // Iterate through each returned result
            for (Database.SaveResult sr : srList) {
                if (sr.isSuccess()) {
                    // Operation was successful, so get the ID of the record that was processed
                    setaccountId.add(sr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        exception_List.add('The following error has occurred.\n');                    
                        exception_List.add(err.getStatusCode() + ': ' + err.getMessage()+ '\n' );
                        exception_List.add('Account fields that affected this error: ' + err.getFields()+ '\n' );
                        
                        Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +
                                      'Account fields that affected this error: ' + err.getFields()+ '\n', 'Batch_updateAccountOnboardStatus.execute', sr.getId());
                    }
                    
                }
                }
                
                if(setaccountId.size()>0){
                    List<Account> acclist=[Select Id,Name,Account_Owner_ManagerId__c,ownerId,Owner.email,owner.name from Account where id IN :setaccountId];
                    /*
                    if(acclist!=null && !acclist.isempty()){
                        for(Account acObj:acclist){
                            setofownerId.add(acObj.ownerId);
                        }
                    }*/
                    if(!acclist.isempty()){
                        mapIdToManager=new map<id,User>([Select name,id,email from User where isActive=true and (NOT name like '%Birdeye%') ]);
                    }
                    for(Account acc:acclist){
                        sendTo = new List<String>();
                        sendTo.add(acc.owner.Email);
                        if(mapIdToManager!=null && mapIdToManager.get(acc.Account_Owner_ManagerId__c)!=null && mapIdToManager.get(acc.Account_Owner_ManagerId__c).Email!=null){
                            sendTo.add(mapIdToManager.get(acc.Account_Owner_ManagerId__c).email);
                        }
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        mail.setToAddresses(sendTo);
                        if(!ccRecipients.isempty())
                        {
                        mail.setCcAddresses(ccRecipients);
                        }
                        mail.setTemplateId(emailTemp.Id);
                        mail.setTargetObjectId(userinfo.getuserid());
                        mail.setTreatTargetObjectAsRecipient(false);
                        mail.setWhatId(acc.Id);
                        mail.setOrgWideEmailAddressId(owea.id); 
                        mails.add(mail);      
                    }
                    
                    if(mails.size()>0){
                        Messaging.sendEmail(mails);
                        
                    }       
                }
            Log.get().publish();
            }
            
            catch(Exception ex)
            {
                exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); 
                Log.get().publish(ex, 'Batch_updateAccountOnboardStatus.execute');
            }   
        }
        
        
        global void finish(Database.BatchableContext BC){       
            
            if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_updateAccountOnboardStatus  Batch', String.join(exception_List,'\n'));
        }
    }