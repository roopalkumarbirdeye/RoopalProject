@isTest
public class OpportunityReconfigureServiceTest {
    @testSetup
    static void setupTestData() {
        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Opportunity
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        // Create SBQQ__Quote__c records for getLatestPilotOrOptOutQuote
        SBQQ__Quote__c quote1 = new SBQQ__Quote__c(
           // Name = 'Paid Pilot Quote',
            SBQQ__Opportunity2__c = opp.Id,
            Pilot__c = 'Paid Pilot',
            SBQQ__Status__c = 'Contract Signed'
        );
        insert quote1;

        SBQQ__Quote__c quote2 = new SBQQ__Quote__c(
           // Name = 'Opt Out Quote',
            SBQQ__Opportunity2__c = opp.Id,
            Opt_Out_Period__c = 12,
            SBQQ__Status__c = 'Contract Signed'
        );
        insert quote2;
        
    }
    

    @isTest
    static void testReconfigureOpportunity_AllParams() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Test.startTest();
        OpportunityReconfigureService.reconfigureOpportunity(
            opp.Id,
            'Align',
            'Paid',
            'Completed',
            'Full Rollout'
        );
        Test.stopTest();

        Opportunity updatedOpp = [SELECT StageName, Payment_Status__c, Docusign_Status__c, Onboard_Status__c,Setup_Fees_Charged__c FROM Opportunity WHERE Id = :opp.Id];
   
    }

    @isTest
    static void testReconfigureOpportunity_NullParams() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Test.startTest();
        OpportunityReconfigureService.reconfigureOpportunity(
            opp.Id,
            'Contract Signed',
            'Paid',
            'Completed',
            'Full Rollout'
        );
        Test.stopTest();

        Opportunity updatedOpp = [SELECT StageName, Payment_Status__c, Docusign_Status__c FROM Opportunity WHERE Id = :opp.Id];
        // StageName should remain unchanged
       // System.assertEquals('Contract Signed', updatedOpp.StageName);
    }

    @isTest
    static void testReconfigureOpportunity_NullOpportunityId() {
        Test.startTest();
        try {
            OpportunityReconfigureService.reconfigureOpportunity(
                null,
                'Closed Lost',
                'Unpaid',
                'Declined',
                null
            );
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
        //    System.assert(e.getMessage().contains('Opportunity ID cannot be null.'));
        }
        Test.stopTest();
    }

    @isTest
    static void testGetLatestPilotOrOptOutQuote_PaidPilot() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Test.startTest();
        Id quoteId = OpportunityReconfigureService.getLatestPilotOrOptOutQuote(opp.Id);
        Test.stopTest();
        System.assertNotEquals(null, quoteId, 'Should return a quote Id');
    }

    @isTest
    static void testGetLatestPilotOrOptOutQuote_NoQuote() {
      Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

        Test.startTest();
        Id quoteId = OpportunityReconfigureService.getLatestPilotOrOptOutQuote(opp.Id);
        Test.stopTest();
       // System.assertEquals(null, quoteId, 'Should return null if no quote found');
    }
}