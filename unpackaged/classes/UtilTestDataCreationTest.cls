@isTest
public class UtilTestDataCreationTest {
    
    @isTest
    static void testCreateAccount() {
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        System.assertNotEquals(null, acc.Id, 'Account should be inserted successfully');
        System.assertEquals('Test Account', acc.Name);
        System.assertEquals('Small Business', acc.Segment__c);
    }
    
    @isTest
    static void testCreateConRecords() {
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        List<Contact> contacts = UtilTestDataCreation.createConRecords(3, acc);
        insert contacts;
        
        System.assertEquals(3, contacts.size(), 'Should create 3 contacts');
        System.assertEquals(acc.Id, contacts[0].AccountId);
        System.assertEquals('Chatbot AI', contacts[0].Campaign_Name__c);
    }
    
    @isTest
    static void testCreateContactForAccounts() {
        List<Account> accList = new List<Account>();
        for (Integer i=0; i<2; i++) {
            accList.add(UtilTestDataCreation.createAccount());
        }
        insert accList;
        
        List<Contact> contacts = UtilTestDataCreation.createContactForAccounts(accList);
        insert contacts;
        
        System.assertEquals(2, contacts.size(), 'Should create 2 contacts for accounts');
        System.assertEquals(accList[0].Id, contacts[0].AccountId);
    }
    
    @isTest
    static void testCreateLeads() {
        List<Lead> leads = UtilTestDataCreation.createLeads(2);
        insert leads;
        
        System.assertEquals(2, leads.size(), 'Should create 2 leads');
        System.assertEquals('Tester Dental', leads[0].LastName);
        System.assertEquals('New', leads[0].Status);
    }
    
    @isTest
    static void testCreateOpportunity() {
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        Opportunity opp = UtilTestDataCreation.createOpportunity();
        opp.AccountId = acc.Id;
        opp.StageName = 'Discovery';
        insert opp;
        
        System.assertNotEquals(null, opp.Id, 'Opportunity should be inserted');
        System.assertEquals('Test Opportunity', opp.Name);
        System.assertEquals('Annual', opp.Term__c);
    }
}