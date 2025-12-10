@isTest  
public class PreviewApprovalsCtrlTest {
    
    @isTest  
    static void testPreviewApprovalsCtrl() {
        
        SBQQ__Quote__c testQuote = new SBQQ__Quote__c();
        //testQuote.Name = 'Test Quote';
        insert testQuote;

        ApexPages.StandardController stdController = new ApexPages.StandardController(testQuote);
         
        PreviewApprovalsCtrl controller = new PreviewApprovalsCtrl(stdController);
        
        List<SBAA__Approval__c> mockApprovals = new List<SBAA__Approval__c>{
            new SBAA__Approval__c( Quote__c = testQuote.Id),
            new SBAA__Approval__c( Quote__c = testQuote.Id)
        };
        
        Test.startTest();
        Test.stopTest();
         
        List<SBAA__Approval__c> approvals = controller.approvals;
        
    }
}