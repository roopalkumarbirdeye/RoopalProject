global class  ProposalAcceptFromEmail implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        String plainTextBody = email.plainTextBody;
        String subject = email.subject;
     	String quoteName='';
        quoteName = subject.substringAfter('Proposal Document - '); 
        
        SBQQ__Quote__c quote = [Select Id,ApprovalStatus__c from SBQQ__Quote__c where Name = :quoteName]; 
        String status = '';
        if(quote.ApprovalStatus__c == 'Approved'){
            if(plainTextBody.containsIgnoreCase('Accept') && (subject.startsWith('RE:') || subject.startsWith('Re:'))){
                status = 'Proposal Accepted';
            }else if(plainTextBody.containsIgnoreCase('Reject') && (subject.startsWith('RE:') || subject.startsWith('Re:'))){
                status = 'Proposal Denied';
            }
        }
        if(status != ''){
			quote.SBQQ__Status__c = status;
            update quote;
        }
        return result;
    }		
}