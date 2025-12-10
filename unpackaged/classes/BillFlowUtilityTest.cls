@isTest
public class BillFlowUtilityTest {
    
    static testMethod void testConvertToMultilocation(){
       List<Account_SDR_Assignment__c> lstSDRCust= SelectProdTestUtility.createAccountSDR();
        List<Account> listAccount = SelectProdTestUtility.createAccounts();
        listAccount[0].AccountNumber = '32432434323';
        update listAccount;
        System.assertNotEquals(null, listAccount);
        List<Opportunity> listOpp = SelectProdTestUtility.createOpportinity();
        SelectProdTestUtility.createAPIConfig();
        
        //leadObj1.ownerid=birdeyeAdminUser.id;
        Test.setMock(HttpCalloutMock.class, new BillFlowUtilityMock());
        Test.startTest();
        BillFlowUtility.convertToMultilocation(listAccount[0].AccountNumber);
        BillFlowUtility.convertToMultilocationAndUpdate(listAccount[0].AccountNumber, listOpp[0].Id);
        Test.stopTest();
    }
}