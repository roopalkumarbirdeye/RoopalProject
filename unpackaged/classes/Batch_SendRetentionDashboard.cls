/**
Purpose of class: Batch class for sending Retention dashboard
**/
global class Batch_SendRetentionDashboard implements Database.Batchable<sObject>{

    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('select Email_Recipients__c,Report_ID__c,Template_Name__c from Tickets_Dashboard__c where Type__c=\'Retention\'');
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope){
        EmailTemplate templateId;
        List<Messaging.SingleEmailMessage> allmsg;
        Messaging.SingleEmailMessage mail;
        List<String> recipients = new List<String>();
        Tickets_Dashboard__c dr;
        
        for(Sobject s: scope)
        {            
            dr = (Tickets_Dashboard__c)s;                
            templateId = [Select id from EmailTemplate where name =:dr.Template_Name__c ];
            allmsg = new List<Messaging.SingleEmailMessage>();
            mail = new Messaging.SingleEmailMessage();
            mail.setTemplateID(templateId.Id); 
            recipients=dr.Email_Recipients__c.split(',');
            mail.setToAddresses(recipients);
            mail.setTargetObjectId([select id from user where Id=:Label.Super_Admin_User_Id].id);
            mail.setWhatId(dr.id);
            mail.setTreatTargetObjectAsRecipient(False);
            mail.setSaveAsActivity(false);
            system.debug(mail);
            allmsg.add(mail);        
               
        }        
        if(!allmsg.isempty())
        system.debug(Messaging.sendEmail(allmsg,false)); 

    }

    global void finish(Database.BatchableContext BC){
    }
}