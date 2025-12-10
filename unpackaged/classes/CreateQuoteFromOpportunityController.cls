public class CreateQuoteFromOpportunityController {
    public CreateQuoteFromOpportunityController(ApexPages.StandardController controller) {
    }

    public PageReference createQuoteAndRedirect() {
        Id oppId = ApexPages.currentPage().getParameters().get('id');
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Id = :oppId LIMIT 1];

        // Create a new Quote
        SBQQ__Quote__c newQuote = new SBQQ__Quote__c();
        newQuote.SBQQ__Opportunity2__c = opp.Id;
        newQuote.SBQQ__Status__c = 'Draft'; // Set the initial status of the Quote
        //newQuote.SBQQ__BillingFrequency__c = 'Annual';
        newQuote.SBQQ__PaymentTerms__c = 'Due on receipt';
        newQuote.SBQQ__Primary__c  = True;
        newQuote.SBQQ__StartDate__c = System.today();
        newQuote.SBQQ__SubscriptionTerm__c = 12;
        insert newQuote;

        // Redirect to the Quote Line Editor
        PageReference quoteLineEditor = new PageReference('https://birdeye--pcopy.sandbox.lightning.force.com/lightning/r/SBQQ__Quote__c/' + newQuote.Id+'/view');
        quoteLineEditor.setRedirect(true);
        return quoteLineEditor;
    }
}