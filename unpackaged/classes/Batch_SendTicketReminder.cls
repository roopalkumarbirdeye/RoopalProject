/**
Purpose of class: Batch class for sending Ticket dashboard
**/
global class Batch_SendTicketReminder implements Database.Batchable<AggregateResult>{
    
    global List<String> toEmailList;

    global Iterable<AggregateResult> start(Database.batchableContext info){
        // just instantiate the new iterable here and return
        return new AggregateResultIterable();
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope){
        
        try{
            toEmailList=new list<string>();
            EmailTemplate templateId;
            List<Messaging.SingleEmailMessage> allmsg;
            Messaging.SingleEmailMessage mail;
            List<String> recipients = new List<String>();
            Tickets_Dashboard__c dr;
            for (Sobject so : scope)  {
                AggregateResult ar = (AggregateResult) so;
                String str='';
                str=(string)ar.get('Jira_Assignee__c');
                str=str.contains('@birdeye.com')?str:str+'@birdeye.com';
                system.debug('Str--->'+str);
                toEmailList.add(str);                
            } 
            
            system.debug('toEmailList--->'+toEmailList);
            
            List<Tickets_Dashboard__c> lstDash=[select Email_Recipients__c,Report_ID__c,Template_Name__c from Tickets_Dashboard__c where Type__c='Reminder' LIMIT 1];

            templateId = [Select id from EmailTemplate where name =:lstDash.get(0).Template_Name__c ];
            String tempUserId=[select id from user where Id=:Label.Super_Admin_User_Id].id;
            
            if(toEmailList.size()>0){
                for(Tickets_Dashboard__c objTD: lstDash)
                {            
                    
                    allmsg = new List<Messaging.SingleEmailMessage>();
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateID(templateId.Id); 
                    recipients=objTD.Email_Recipients__c.split(',');
                    mail.setToAddresses(toEmailList);
                    mail.setCCAddresses(recipients);
                    mail.setTargetObjectId(tempUserId);
                    mail.setWhatId(objTD.id);
                    mail.setTreatTargetObjectAsRecipient(False);
                    mail.setSaveAsActivity(false);
                    system.debug(mail);
                    allmsg.add(mail);        
                    
                }        
                if(!allmsg.isempty()){        
                    Messaging.sendEmail(allmsg,false); 
                }

            }
        }    
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_SendTicketReminder',e.getmessage()+' - '+e.getstacktracestring());
            Log.get().publish(e, 'Batch_SendTicketReminder.execute');
        }
    }

    global void finish(Database.BatchableContext BC){
    }
}