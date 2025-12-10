public with sharing class PreviewApprovalsCtrl {
    private SBQQ__Quote__c sbQuote;
    ApexPages.StandardController qtController;

    public PreviewApprovalsCtrl(ApexPages.StandardController stdController) {
        this.qtController = stdController;
        this.sbQuote = (SBQQ__Quote__c)stdController.getRecord();
    }

    public SBAA__Approval__c[] approvals {
        get {
            if (approvals == null) {
                approvals = SBAA.ApprovalAPI.preview(sbQuote.Id, SBAA__Approval__c.Quote__c);
            }
            return approvals;
        } 
        set;
    }
}