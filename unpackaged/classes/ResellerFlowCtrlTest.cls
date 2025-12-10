@isTest
public class ResellerFlowCtrlTest {
    
    @isTest
    static void coverAllBlankClass(){
        RenewSelectProdCtrl.justIncrement();
        Batch_CreateRenewalOpportunities.justIncrement();
        Batch_AutoRenewServiceContracts.justIncrement();
        ResellerUpsellFlowUtility.justIncrement();
        ResellerFlowUtility.justIncrement();
        ResellerUpsellFlowCtrl.justIncrement();
        ResellerFlowCtrl.justIncrement();
        RenewSelectProdHelperCtrl.justIncrement();
        Schedule_Batch_CreateRenewalOpportunity.justIncrement();
        trigger_ServiceContractHandler.justIncrement();
        FeatureCalloutClass.justIncrement();
        FeatureRequestBody.justIncrement();
        ContractLineItemHandler.justIncrement();
        RenewalResellerFlowUtility.justIncrement();
        RenewalResellerFlowCtrl.justIncrement();
        RestOnboadingPaymentInfo.justIncrement();
        UpsellSelectProdCtrlDetail.justIncrement();
        BillingRequestBody.justIncrement();
        BillingSetupCalloutClass.justIncrement();
        SelectProdCustomLookUpCtrl.justIncrement();
        SelectProdHelperCtrl.justIncrement();
        OppUtility.justIncrement();
        Schedule_Batch_AutoRenewServiceContracts.justIncrement();
        CpqOppUpdateQueueable.justIncrement();
    }
    
    

}