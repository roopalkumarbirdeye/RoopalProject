/**
Purpose of class: Batch class for sending Invoice Past Due emails to customer
**/
global class Batch_SendRecurlyInvoicePastDue implements Database.Batchable<sObject>,Database.Stateful  {
    String errors;
    public String query{get;set;} 
   
    global Database.QueryLocator start(Database.BatchableContext BC) {
    
        query='select Email_Alert__c,recurly_v2__Recurly_Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c  WHERE ';
        query= batchProcessUtil.initQuery(query,'PDI','Query');
        system.debug('query inside initQueryCreate Final->'+query );                  
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    
  /*  global Batch_SendRecurlyInvoicePastDue()
    {
        Status='Past Due';
        recurlyAccountStatus='Active';
        errors='Errors';       
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        // and Invoice_Past_Due_Age__c<60
        return Database.getQueryLocator('select Email_Alert__c,recurly_v2__Recurly_Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c where recurly_v2__Status__c =:status and Recurly_Email_Contact__c<>null and recurly_v2__Recurly_Account__r.recurly_v2__Status__c=:recurlyAccountStatus and Email_Alert__c=1');
        
    }*/

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {
        Map<id,integer> mapReAccEmail = new Map<id,integer>();
        recurly_v2__Recurly_Invoice__c objRInv;
        Emailtemplate ETemp = [select id,name from emailtemplate where developername='Recurly_Invoice_Past_Due_1'];
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'billing@birdeye.com'];
        //user admin = [select id from user where name='BirdEye Inc.'];
                        
        Messaging.SingleEmailMessage mail;
        List<Messaging.SingleEmailMessage> allmsg;
        List<String> recipients;
        allmsg = new List<Messaging.SingleEmailMessage>();
        Set<Id> setRacc = new Set<Id>();
        List<recurly_v2__Recurly_Account__c> lstObjRAcc;
        
        try
        {
            for(Sobject obj : scope)
            {
                objRInv = (recurly_v2__Recurly_Invoice__c)obj; 
                if( objRInv.recurly_v2__Recurly_Account__c<>null)
                {
                Id ReAccId = objRInv.recurly_v2__Recurly_Account__c; 
                setRacc.add(ReAccId);
               }
            }
            
            system.debug(setRacc);
            lstObjRAcc =[select id,recurly_v2__Recurly_Email__c,Past_Due_Email_Sent_10Days__c,Past_Due_Email_Sent_30Days__c,Recurly_Past_Due_45_Days__c,recurly_v2__Account__r.Birdeye_Entity__c from recurly_v2__Recurly_Account__c  where id in : setRacc];
            system.debug(lstObjRAcc);
            
            List<String> bccRecipients = new List<String>();
            bccRecipients.add('lauren.adamo@birdeye.com');
            
            for(recurly_v2__Recurly_Account__c objRAcc : lstObjRAcc)
            {
                recipients = new List<String>();
                mail = new Messaging.SingleEmailMessage();
                mail.setTemplateID(Etemp.id); 
                objRAcc.Past_Due_Email_Sent_10Days__c=true;
                                
                recipients.add(objRAcc.recurly_v2__Recurly_Email__c);
                mail.setToAddresses(recipients);
                mail.setTargetObjectId(label.Super_Admin_User_Id);
                mail.setWhatId(objRAcc.id);
                mail.setTreatTargetObjectAsRecipient(False);
                mail.setSaveAsActivity(true);                
                mail.setBccAddresses(bccRecipients);
                
                if ( owea.size() > 0 ) {
                    mail.setOrgWideEmailAddressId(owea.get(0).Id);
                }
                
                system.debug(mail);
                allmsg.add(mail);        
                
            }  
            if(!allmsg.isempty())
            {   update lstObjRAcc;
                system.debug('sending');
                Messaging.sendEmail(allmsg,false); 
            }
        }
        catch(Exception e)
        {
            errors=errors+'\n\n'+e.getmessage()+'\n'+e.getStackTraceString();  
        }   
        
    }

    global void finish(Database.BatchableContext BC){    
        Messaging.SingleEmailMessage mail;
        //send email if errors ocured
        if(errors<>'Errors')
        {
            mail = new Messaging.SingleEmailMessage();
            mail.setplaintextbody(errors);   
            mail.setsubject('Error Occured in Batch_SendRecurlyInvoicePastDue-'+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }   
    }
}