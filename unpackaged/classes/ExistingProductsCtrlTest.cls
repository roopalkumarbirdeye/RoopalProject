@isTest
public class ExistingProductsCtrlTest {
    @isTest
    static void testGetSubscriptionsList(){
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        insert quote;
        Test.startTest();
        ExistingProductsCtrl cl = new ExistingProductsCtrl();
        cl.quoteRecId = '006Ek00000UckdHIAR';
        cl.getSubscriptionsList();
        Test.stopTest();
    }
}