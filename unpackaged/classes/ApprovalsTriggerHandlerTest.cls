@isTest
public class ApprovalsTriggerHandlerTest {
    @isTest
    static void testGetSubscriptionsList(){
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        insert quote;
        sbaa__Approval__c  approve = new sbaa__Approval__c();
        approve.sbaa__RecordField__c = 'Quote__c';
        approve.Quote__c = quote.Id;
        approve.sbaa__ApprovalStep__c = 1;
        ApprovalsTriggerHandler.runApprovalRequiredOnQuote = true;
        insert approve;
        
    }

     @isTest
    static void testApprovalTATCalculation() {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        insert quote;
        
        
        sbaa__Approval__c assignedApproval = new sbaa__Approval__c(
            sbaa__RecordField__c = 'Quote__c',
            Quote__c = quote.Id,
            sbaa__ApprovalStep__c = 1,
            sbaa__Status__c = 'Assigned',
            TAT__c = 2 
        );
        
        sbaa__Approval__c requestedApproval = new sbaa__Approval__c(
            sbaa__RecordField__c = 'Quote__c',
            Quote__c = quote.Id,
            sbaa__ApprovalStep__c = 2,
            sbaa__Status__c = 'Requested',
            TAT__c = 4 
        );
        
        sbaa__Approval__c requestedApproval1 = new sbaa__Approval__c(
            sbaa__RecordField__c = 'Quote__c',
            Quote__c = quote.Id,
            sbaa__ApprovalStep__c = 2,
            sbaa__Status__c = 'Requested',
            TAT__c = 4 
        );
        
        insert assignedApproval;
        insert requestedApproval;
        insert requestedApproval1;
        
        assignedApproval.sbaa__Status__c = 'Requested';
        requestedApproval.sbaa__Status__c = 'Approved';
        requestedApproval1.sbaa__Status__c = 'Rejected';
        update assignedApproval;
        update requestedApproval;
        update requestedApproval1;
    }
    

}