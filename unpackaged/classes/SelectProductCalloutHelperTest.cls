@isTest
public class SelectProductCalloutHelperTest {
    
    static testMethod void testgGetDiscount(){
        List<API_Config__c> aConfig= new List<API_Config__c>();
        aConfig.add(new API_Config__c(Name='SelectProd Coupon',API_URL__c='https://billing.birdeye.com/addbusiness/validateCoupon?couponCode=',Type__c='Coupon'));
        aConfig.add(new API_Config__c(Name='SelectProd Tax',API_URL__c='https://api.birdeye.com/resources/v1/recurly/taxrate',Type__c='Tax'));
        insert aConfig;
        
        SelectProdTestUtility.createAccountSDR();
        List<Account> listAccount = SelectProdTestUtility.createAccounts();
        listAccount[0].AccountNumber = '32432434323';
        update listAccount;
        
        System.assertNotEquals(null, listAccount);
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createAPIConfig();
        
        Test.setMock(HttpCalloutMock.class, new SelectProductCalloutHelperMock());
        SelectProductCalloutHelper.ResponseWrapper restWrap = new SelectProductCalloutHelper.ResponseWrapper();
        SelectProductCalloutHelper.Body body = new SelectProductCalloutHelper.Body();
        
        Test.startTest();
        SelectProductCalloutHelper.getDiscount('enterprise_annual', 'd_400');
        SelectProductCalloutHelper.getTaxrate(listOpp[0].Id, 'd_400');
        Test.stopTest();
    }
}