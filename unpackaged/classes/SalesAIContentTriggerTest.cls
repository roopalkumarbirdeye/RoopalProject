@isTest
private class SalesAIContentTriggerTest {
    
    @isTest
    static void testApprovalStatusFailedCleanup() {
        SalesAIContent__c sai = new SalesAIContent__c(Approval_Status_Failed__c = null);
        insert sai;
        sai.Approval_Status_Failed__c = 'FIELD_CUSTOM_VALIDATION_EXCEPTION: This is the extracted text You can look up something else here';
        update sai;
    }
    
    @isTest
    static void testNoChangeWhenNoPatternMatch() {
        SalesAIContent__c sai = new SalesAIContent__c(Approval_Status_Failed__c = null);
        insert sai;
        
        String nonMatchingText = 'Some random error message without markers';
        sai.Approval_Status_Failed__c = nonMatchingText;
        
        update sai;
    }
}