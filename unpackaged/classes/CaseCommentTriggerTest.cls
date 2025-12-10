@isTest
public class CaseCommentTriggerTest {
    @isTest
    public static void testToUpdateCaseOnInsertionOfCaseComment(){
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        Case c = new Case();        
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
   //     c.modules__c='Billing Flow'; 
        c.modules__c='Past Due';
        c.accountid=acc.id;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        insert c;
        
        // Atleast one case comment is needed to close case.
        CaseComment caseCommentObj = new CaseComment( ParentId = c.Id, CommentBody='Test Case comment to close case.');
        insert caseCommentObj;
        
    }
}