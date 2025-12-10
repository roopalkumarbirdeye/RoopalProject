/**
Purpose of class: Batch class for sending dashboard snapshot
**/
global class Batch_SendDashboardSnapshot implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful  {

    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('select Dashboard_ID__c,Recipients__c,Additional_Recipients__c,Template_Name__c from Dashboard_Reports__c');
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope){
        EmailTemplate templateId;
        List<Messaging.SingleEmailMessage> allmsg;
        Messaging.SingleEmailMessage mail;
        List<String> recipients = new List<String>();
        Dashboard_Reports__c dr;
        String requestUrl;
        Http http;
        HttpRequest req;
        HTTPResponse res;
        for(Sobject s: scope)
        {            
            dr = (Dashboard_Reports__c)s;                
            templateId = [Select id from EmailTemplate where name =:dr.Template_Name__c ];
            allmsg = new List<Messaging.SingleEmailMessage>();
            mail = new Messaging.SingleEmailMessage();
            mail.setTemplateID(templateId.Id); 
            recipients=((dr.Recipients__c<>null?dr.Recipients__c+',' : '')+(dr.Additional_Recipients__c<>null?dr.Additional_Recipients__c : '')).split(',');
            mail.setToAddresses(recipients);
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setWhatId(dr.id);
            mail.setTreatTargetObjectAsRecipient(False);
            mail.setSaveAsActivity(false);
            system.debug(mail);
            allmsg.add(mail);        
               
        }        
        if(!allmsg.isempty())
        Messaging.sendEmail(allmsg,false); 

    }

    global void finish(Database.BatchableContext BC){
    }
}