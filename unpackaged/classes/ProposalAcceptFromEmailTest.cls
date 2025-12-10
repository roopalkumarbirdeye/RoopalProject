@isTest  
public class ProposalAcceptFromEmailTest {
    @isTest  
    static void testHandleInboundEmail_Bulk() {
        // Create multiple test Quote records  
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        for (Integer i = 0; i < 10; i++) {
            quotes.add(new SBQQ__Quote__c(
                SBQQ__StartDate__c = system.today(),
                Billing_Frequency__c = 'Annual',
                ApprovalStatus__c = 'Approved',
                Payment_Methods__c = 'Credit Card',
                SBQQ__PaymentTerms__c = 'On Receipt',
				SBQQ__SubscriptionTerm__c = 12
            ));
        }
        insert quotes;
        
        SBQQ__Quote__c quoteInserted= [Select id,Name from SBQQ__Quote__c where id=:quotes[0].Id];
        
        system.debug('quoteInserted  '+quoteInserted);

        List<Messaging.InboundEmail> emails = new List<Messaging.InboundEmail>();
        List<Messaging.InboundEnvelope> envelopes = new List<Messaging.InboundEnvelope>();

        // Create mock emails for bulk processing  
        for (SBQQ__Quote__c quote : quotes) {
            system.debug('Quote Name - '+quote.Name);
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            email.subject = 'RE: Proposal Document - ' + quoteInserted.Name; // Ensure the subject matches  
            email.plainTextBody = 'I accept the proposal.';
            emails.add(email);
            
            Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
            envelopes.add(envelope);
        }

        // Instantiate the handler class  
        ProposalAcceptFromEmail handler = new ProposalAcceptFromEmail();

        system.debug('emails '+emails);
        system.debug('envelopes '+envelopes);
        
        // Call the handleInboundEmail method for each email  
        for (Integer i = 0; i < emails.size(); i++) {
            Messaging.InboundEmailResult result = handler.handleInboundEmail(emails[0], envelopes[0]);
            // Assertions to verify the behavior  
            System.assert(result.success, 'The proposal should be accepted.');
        }
    }
}