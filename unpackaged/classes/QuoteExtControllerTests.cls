@isTest
private class QuoteExtControllerTests {
    
    testMethod static void testSubmit() {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        insert quote;
        
        Test.startTest();
        QuoteExtController con = new QuoteExtController(new ApexPages.StandardController(quote));
        con.onSubmit();
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        Test.stopTest();
        
        System.assertEquals('Approved', quote.ApprovalStatus__c);
    }
    
    testMethod static void testRecall() {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        insert quote;
        
        Test.startTest();
        QuoteExtController con = new QuoteExtController(new ApexPages.StandardController(quote));
        con.onRecall();
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        Test.stopTest();
        
        System.assertEquals('Recalled', quote.ApprovalStatus__c);
    }

    @isTest
    static void testInactiveManagerError() {
       
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User inactiveManager = new User(
            FirstName = 'Inactive',
            LastName = 'Manager',
            Email = 'inactive.manager@test.com',
            Username = 'inactive.manager' + System.currentTimeMillis() + '@test.com',
            Alias = 'imgr',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id,
            IsActive = false
        );
        insert inactiveManager;

        
        User salesRep = new User(
            FirstName = 'Sales',
            LastName = 'Rep',
            Email = 'sales.rep@test.com',
            Username = 'sales.rep' + System.currentTimeMillis() + '@test.com',
            Alias = 'srep',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id,
            ManagerId = inactiveManager.Id,
            IsActive = true
        );
        insert salesRep;

        
        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__SalesRep__c = salesRep.Id
        );
        insert quote;

        
        Test.startTest();
        QuoteExtController controller = new QuoteExtController(new ApexPages.StandardController(quote));
        PageReference result = controller.onSubmit();
        Test.stopTest();

        
        System.assertEquals(null, result, 'Should return null because manager is inactive');
        System.assert(
            ApexPages.hasMessages(ApexPages.Severity.ERROR),
            'Expected error message for inactive manager'
        );
    }
}