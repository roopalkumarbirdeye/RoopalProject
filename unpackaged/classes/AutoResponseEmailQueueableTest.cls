@isTest
public class AutoResponseEmailQueueableTest {
    
    @isTest
    static void testAutoResponseEmailQueueable() {
        // Setup test data
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        Case testCase = new Case();        
        testCase.contactId = objContact.id;
        testCase.Case_Comment__c = 'test';
        testCase.type='support';
        testCase.Case_Reason_dependent__c='Billing';
        testCase.modules__c='Update Billing Info'; 
        testCase.accountid=acc.id;
        testCase.Checkin_request_sent__c=false;
        testCase.NPS_Score__c=9;
        testCase.Survey_Type__c='Training';
        testCase.Reopen_Case_Counter__c=1;
        testCase.Origin='Email';
        testCase.SuppliedEmail='test@gmail.com';
        insert testCase;
        
        // Set the OrgWideEmailAddressId and EmailTemplateId in the class
        AutoResponseEmailQueueable queueableJob = new AutoResponseEmailQueueable(new Set<Id>{testCase.Id});
        
        // Enqueue the Queueable job
        Test.startTest();
        System.enqueueJob(queueableJob);
        Test.stopTest();
    }
}