/**
Purpose of class: Batch class for sending obooarding meeting scheduled emails to customer 
Modified By: OM Shankar
Jira:BIRDEYE-55108
Added Owner.Email in start and List for cc Emails.Modifed finish method which now have utility to send exception emails
Modified By: OM Shankar
Jira:BIRDEYE-56631
Removed Owner.Email from code as part of BIRDEYE-56631
**/
global class Batch_SendOnboardMeetingScheduled implements Database.Batchable<sObject>,Database.Stateful  {
    String Status;
    EmailTemplate ETemp;
   // User admin;
    date dt;
    global List<String> exception_List = new List<String>();
    global Batch_SendOnboardMeetingScheduled()
    {
       Status='Implemented';
       ETemp = [select id,name from emailtemplate where developername='Welcome_Email_Onboard_Meeting_Scheduled'];
       //admin = [select id from user where name='BirdEye Inc.'];
         
       dt=date.today();    
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('select id,Landline_Texting__c,Phone,Onboard_Rep__r.email,Email_Date__c,Send_On_board_Scheduled_Email__c,name,Onboard_Rep__c,Onboard_Scheduled_For__c,(select title,User_Title__c,email from contacts where User_Title__c=\'Implementation POC\')  from account where (((Customer_Segment__c=\'Small Business\' OR Customer_Segment__c=\'Mid Market\')and Account_Status__c=\'Active\' ) OR (( Segment__c=\'Small Business\' OR Segment__c=\'Mid Market\') and Account_Status__c=\'Freemium\'  ))  and Onboard_Status__c<>:status and Send_On_board_Scheduled_Email__c=true and Email_Date__c=:dt');
        
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {
            Messaging.SingleEmailMessage mail;
            List<Messaging.SingleEmailMessage> allmsg;
            List<String> recipients;
            allmsg = new List<Messaging.SingleEmailMessage>();           
            List<Account> lstAcctoUpdate = new List<Account>();
            OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'onboard@birdeye.com'];
            try{
    
            for(Sobject s : Scope)
            {
                Account objAcc = (Account)s;
                recipients = new List<String>();
                
                system.debug(objAcc.Email_Date__c+'``'+dt);
                
                if(objAcc.contacts.size()>0)
                {                    
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateID(Etemp.id); 
                    for(contact con : objAcc.contacts)
                    {               
                        recipients.add(con.email);
                    }
                    mail.setToAddresses(recipients);                
                    mail.setTargetObjectId(label.Super_Admin_User_Id);
                    mail.setWhatId(objAcc.id);
                    
                    mail.setTreatTargetObjectAsRecipient(False);
                    mail.setSaveAsActivity(true);                
                    
                     if ( owea.size() > 0 ) {
                     mail.setOrgWideEmailAddressId(owea.get(0).Id);
                     }
                
                    
                    if(objAcc.Onboard_Rep__c<>null)
                    {
                    mail.setreplyto(objAcc.Onboard_Rep__r.email);
                    }
                    else
                    {
                    mail.setreplyto('onboard@birdeye.com');
                    }
                               
                    
                    system.debug(mail);
                    allmsg.add(mail);  
                    objAcc.Send_On_board_Scheduled_Email__c = false;
                    lstAcctoUpdate.add(objAcc);    
                    
                }  
                           
            }
           
           if(!allmsg.isempty())
                {   system.debug('sending');
                    Messaging.sendEmail(allmsg,false); 
                    update lstAcctoUpdate;                   
                } 
                
            }catch(Exception e){
                exception_List.add(e.getMessage()+'\n'+e.getStackTraceString());
                Log.get().publish(e, 'Batch_SendOnboardMeetingScheduled.execute');
            }   
        }
   
      global void finish(Database.BatchableContext BC){    
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_SendOnboardMeetingScheduled ', String.join(exception_List,'\n'));
        }  
    }
}