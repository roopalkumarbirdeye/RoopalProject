@isTest
public class UpselSelectProdCtrlTest {

    /*
    static testMethod void testGetOpportunityProd(){
        SelectProdTestUtility.createAccountSDR();
        SelectProdTestUtility.createAccounts();
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createPriceBook2();
        List<Product2> listProd = SelectProdTestUtility.createProduct2();
        SelectProdTestUtility.createlistPriceBookEntry();
        
        SelectProdTestUtility.createPricingRules();
        List<OpportunityLineItem> listOPLI = SelectProdTestUtility.createOppLineItems();
        SelectProdTestUtility.createBundleFeatures();
        
        SelectProdCtrl.getOpportunityProd(listOpp[0].Id);
        SelectProdCtrl.getExistingPlanAndAddOnsOnLoad(listOpp[0].Id);
        SelectProdCtrl.getExistingPlanAndAddOnsOnLoad(listOpp[1].Id);
        SelectProdCtrl.CommonWrapper commonWrap = SelectProdCtrl.selectPlanAndAddOns(listProd[0].Id, listOpp[0].Id);
        
        commonWrap.listSelectedWrap[0].SelectedItemType = 'Feature';
        commonWrap.listSelectedWrap[0].SelectedItemData = listOPLI[0];
        commonWrap.listSelectedWrap[0].selectedItemData.Name__c = 'Premium';
        commonWrap.listSelectedWrap[0].selectedItemData.UnitPrice = 150;
        commonWrap.listSelectedWrap[0].selectedItemData.Quantity = 12.0;
        commonWrap.listSelectedWrap[0].isRemoved = true;
        
        List<SelectProdCtrl.AvailableBundleWrapper> selectedtAddOns = SelectProdCtrl.selectAddOnProds(listProd[0].Id);
        SelectProdCtrl.selectAddOnFeatureProducts(System.JSON.serialize(selectedtAddOns), listOpp[0].Id, listProd[0].Id, 'Annual');
        SelectProdCtrl.calculatePrice(System.JSON.serialize(commonWrap.listSelectedWrap), listOpp[0].Id, 5, '12', 0);
        SelectProdCtrl.calculateAddOnPrice(System.JSON.serialize(commonWrap.listSelectedWrap), listOpp[0].Id, 5, '12');
        SelectProdCtrl.saveOppLineItems(System.JSON.serialize(commonWrap.listSelectedWrap), System.JSON.serialize(commonWrap.listAvlBundle), listOpp[0].Id, String.valueOf(System.today()), 400.00, 12, 'd_400', 400.00, 2000, 500, 'Annual', 'discountReason', 'Manager', 25, 'specialTerms', true, String.valueOf(System.today()));
        SelectProdCtrl.removeBundleComponent(System.JSON.serialize(commonWrap.listSelectedWrap), listOpp[0].Id, 0, System.JSON.serialize(selectedtAddOns));
        SelectProdCtrl.calculateSellPriceDiscount(0, System.JSON.serialize(commonWrap.listSelectedWrap), 'Direct');
        commonWrap.listSelectedWrap[0].SelectedItemData.Domain__c = 10;
        SelectProdCtrl.updateGSRDomainCount(0, System.JSON.serialize(commonWrap.listSelectedWrap), listOpp[0].Id, 1, 12);
        
    }
    */
   /* static testMethod void testCalculatePrice(){
        SelectProdTestUtility.createAccountSDR();
        SelectProdTestUtility.createAccounts();
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createPriceBook2();
        List<Product2> listProd = SelectProdTestUtility.createProduct2();
        SelectProdTestUtility.createlistPriceBookEntry();
        
        SelectProdTestUtility.createPricingRules();
        List<OpportunityLineItem> listOPLI = SelectProdTestUtility.createOppLineItems();
        SelectProdTestUtility.createBundleFeatures();
        
        //SelectProdCtrl.getOpportunityProd(listOpp[0].Id);
        //SelectProdCtrl.getExistingPlanAndAddOnsOnLoad(listOpp[0].Id);
        //SelectProdCtrl.getExistingPlanAndAddOnsOnLoad(listOpp[1].Id);
        SelectProdCtrl.CommonWrapper commonWrap = SelectProdCtrl.selectPlanAndAddOns(listProd[0].Id, listOpp[0].Id);
        
        commonWrap.listSelectedWrap[0].SelectedItemType = 'Bundle';
        commonWrap.listSelectedWrap[0].SelectedItemData = listOPLI[0];
        commonWrap.listSelectedWrap[0].selectedItemData.Name__c = 'Premium';
        commonWrap.listSelectedWrap[0].selectedItemData.UnitPrice = 150;
        commonWrap.listSelectedWrap[0].selectedItemData.Quantity = 1;
        commonWrap.listSelectedWrap[0].isRemoved = true;
        //commonWrap.listSelectedWrap[0].selectedItemData.Product2Id = listProd[0].Id;
        
        //List<SelectProdCtrl.AvailableBundleWrapper> selectedtAddOns = SelectProdCtrl.selectAddOnProds(listProd[0].Id);
        //SelectProdCtrl.selectAddOnFeatureProducts(System.JSON.serialize(selectedtAddOns), listOpp[0].Id, listProd[0].Id, 'Annual');
        //SelectProdCtrl.calculatePrice(System.JSON.serialize(commonWrap.listSelectedWrap[0]), listOpp[0].Id, 15, '12', 0);
        
    }*/

    /*
    static testMethod void testFileAttachment(){
        
        SelectProdTestUtility.createAccountSDR();
        SelectProdCtrl.getYearsMonthsDays(367);
        SelectProdTestUtility.createAccounts();
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createPriceBook2();
        List<Product2> listProd = SelectProdTestUtility.createProduct2();
        SelectProdTestUtility.createlistPriceBookEntry();
        
        SelectProdTestUtility.createPricingRules();
        SelectProdTestUtility.createOppLineItems();
        SelectProdTestUtility.createBundleFeatures();
        SelectProdTestUtility.createApprovalProcess();
        
        SelectProdCtrl.getOpportunityProd(listOpp[0].Id);
        SelectProdCtrl.getExistingPlanAndAddOnsOnLoad(listOpp[0].Id);
        
        //Create Document
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        Insert cv;
        
        //Get Content Version
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        System.assertEquals(cvList.size(), 1);
        
        //Get Content Documents
        List<ContentDocument> cdList = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        System.assertEquals(cdList.size(), 1);
        
        SelectProdCtrl.SaveFile(listOpp[0].Id, cv.Title, 'Test Content', '');
        
        SelectProdCtrl.getApproverNew(listOpp[0].Id, 24, System.today(), 'd50', 400.0, 10, 'specialTerm', true);
        //public static ApprovalProcessCoupons__c getApproverNew(String oppId, Integer subMonths, Date billStartDate, String promoCode, Decimal discount,Decimal setupFeesPercent,String specialTerm,Boolean autoRenew){
        SelectProdCtrl.getTaxrate(listOpp[0].Id, 'smb_pro_annual');
        //SelectProdCtrl.getDiscount('smb_pro_annual', 'd_400');
        //PageReference pageRef;// = Page.LaunchSelectProducts;
        //Test.setCurrentPage(pageRef);
        ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(listOpp[0]);
        ApexPages.currentPage().getParameters().put('Id',listOpp[0].Id);
        
        ApexPages.StandardController controller; 
        SelectProdCtrl obj = new SelectProdCtrl(sc);
    }

    static testMethod void testSelectAddOnFeatureProducts(){
        
        SelectProdTestUtility.createAccountSDR();
        SelectProdTestUtility.createAccounts();
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createPriceBook2();
        List<Product2> listProd = SelectProdTestUtility.createProduct2();
        SelectProdTestUtility.createlistPriceBookEntry();

        List<Id> prodIds = new List<Id>();
        for(Product2 objProd : listProd){
            prodIds.add(objProd.Id);
            
        }
        
        
        SelectProdTestUtility.createPricingRules();
        List<OpportunityLineItem> listOPLI = SelectProdTestUtility.createOppLineItems();
        SelectProdTestUtility.createBundleFeatures();
        
        List<SelectProdCtrl.AvailableBundleWrapper> selectedtAddOns = SelectProdCtrl.selectAddOnProds(listProd[0].Id);
        System.debug(':: selectedtAddOns Test ::'+selectedtAddOns);
        selectedtAddOns[0].isSelectedAddOn = true;
        selectedtAddOns[0].isAddonCalulated = 'No';
        SelectProdCtrl.selectAddOnFeatureProducts(System.JSON.serialize(selectedtAddOns), listOpp[0].Id, listProd[0].Id, 'Annual');
        SelectProdHelperCtrl.filterSelectedAddOns(prodIds, selectedtAddOns);
    }
    */
    /*static testMethod void runTest(){
        testRun();
    }
    
   private static void testRun(){
        SelectProdTestUtility.createAccountSDR();
        SelectProdTestUtility.createUser();
        List<Account> lstAcc=SelectProdTestUtility.createAccounts();
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createPriceBook2();
        List<Product2> listProd = SelectProdTestUtility.createProduct2();
        SelectProdTestUtility.createlistPriceBookEntry();
        
        SelectProdTestUtility.createPricingRules();
        SelectProdTestUtility.createOppLineItems();
        //SelectProdTestUtility.createBundleFeatures();
        SelectProdTestUtility.createAttachments();
        
        UpsellSelectProdCtrlDetail.getPicklistvaluess('Opportunity','StageName');
        UpsellSelectProdCtrlDetail.getOppRecordType(String.valueof(listOpp[0].id));
        ServiceContract objContract =new ServiceContract();
        objContract.AccountId=lstAcc[0].Id;
        objContract.StartDate=Date.today()-5;
        objContract.EndDate=Date.today()+5;
        objContract.Plan_name__c='Premium Plan';
        objContract.Name='Premium';
        insert objContract;
        UpsellSelectProdCtrlDetail.getExistingPlan(String.valueof(listOpp[0].id));
        UpsellSelectProdCtrlDetail.getOpportunityProd(String.valueof(listOpp[0].id));
        UpsellSelectProdCtrlDetail.getYearsMonthsDays(385);
       // Bundle_Feature__c bundlefea=new Bundle_Feature__c();
        //bundlefea.Bundle_Product__c=listProd[0].id;
        //bundlefea.Feature_Product__c=listProd[5].id;
       // insert bundlefea;
        UpsellSelectProdCtrlDetail.selectAddOnProds(String.valueof(listProd[0].Id));
       // UpsellSelectProdCtrlDetail.getExistingPlanAndAddOnsOnLoad(String.valueof(listOpp[0].id));

} */

}