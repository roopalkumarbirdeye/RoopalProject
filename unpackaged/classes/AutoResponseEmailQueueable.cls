public class AutoResponseEmailQueueable implements Queueable {
    
    private Set<Id> caseIds;
    public EmailTemplate emailTemplateRec = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE DeveloperName = 'Response_to_Customer_on_Dashboard_cases' Limit 1];

    public AutoResponseEmailQueueable(Set<Id> caseIds) {
        this.caseIds = caseIds;
    }

    public void execute(QueueableContext context) {
        
        List<Case> caseRecordList = new List<Case>();
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        List<EmailMessage> emailMsgList = new List<EmailMessage>();

        try {
            // Fetch the Case records using the passed caseIds
            caseRecordList = [SELECT Id, Subject, OwnerId, ContactEmail, ContactId, Account_Segment__c FROM Case WHERE Id IN :caseIds];
        } catch (QueryException e) {
            System.debug('Error fetching Case records: ' + e.getMessage());
            return;  // Exit the method if we can't retrieve the case records
        }
        
        for(Case caseRecord: caseRecordList){
            
            id orgWideEmailAddressId;
            String fromAddressEmail;
            
            if(caseRecord.Account_Segment__c == 'Small Business'){
                orgWideEmailAddressId = label.OWESupport_birdeye_com;
                fromAddressEmail = 'support@birdeye.com';
            }else if(caseRecord.Account_Segment__c == 'Channel'){
                orgWideEmailAddressId = label.OWEPartnersupport_birdeye_com;
                fromAddressEmail = 'partnersupport@birdeye.com';
            }else{
                orgWideEmailAddressId = label.OWEClientsupport_birdeye_com;
                fromAddressEmail = 'clientsupport@birdeye.com';
            }
            
            EmailTemplate emailTemplateRec = this.emailTemplateRec;
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { caseRecord.ContactEmail });
            mail.setTemplateId(emailTemplateRec.Id);
            mail.setsaveasActivity(false);
            mail.setOrgWideEmailAddressId(orgWideEmailAddressId);
            if(caseRecord.ContactId != null){
                mail.setTargetObjectId(caseRecord.ContactId);
                mail.setWhatId(caseRecord.Id);
            }else{
                mail.setTargetObjectId(caseRecord.OwnerId);
            }
            emailsToSend.add(mail);
            
            EmailMessage emailMessage = new EmailMessage();
            emailMessage.ParentId = caseRecord.Id;
            emailMessage.ToAddress = (String)mail.getToAddresses()[0];            
            emailMessage.FromAddress = fromAddressEmail;
            emailMessage.ThreadIdentifier = caseRecord.Id;
            if (caseRecord.ContactId != null) {
                Messaging.SingleEmailMessage message = Messaging.renderStoredEmailTemplate( emailTemplateRec.Id, caseRecord.ContactId, caseRecord.Id);
                emailMessage.Subject = message.getSubject();
                emailMessage.TextBody = message.getPlainTextBody();
            }else{
                emailMessage.Subject = emailTemplateRec.Subject;
                emailMessage.TextBody = emailTemplateRec.Body;
            }
            emailMsgList.add(emailMessage);
        }
        
        try {
            if (emailsToSend.size() > 0) {
                Messaging.sendEmail(emailsToSend);
                insert emailMsgList;
                System.debug('Emails sent and Email Messages inserted successfully.');
            }
        } catch (Exception e) {
            System.debug('Error sending email: ' + e.getMessage());
        }
    }

}