@isTest
public with sharing class Batch_ProductDetailsCleanupTest {
    @TestSetup
    static void makeData(){
        List<Master_Config__c> customSet=new List<Master_Config__c>();        
        customSet.add(new Master_Config__c(Name='ProductDetailsCleanupA',QueryText__c='Enabled__c = false'));
        customSet.add(new Master_Config__c(Name='ProductDetailsCleanupB',QueryText__c='Purchased__c = false'));
        customSet.add(new Master_Config__c(Name='ProductDetailsCleanupQueryFilterLogic',FilterLogic__c='ProductDetailsCleanupA AND ProductDetailsCleanupB'));
        insert customSet;
         
        
        Account accObj2 = new Account(Customer_Segment__c='Channel', Name = 'Account');
		insert accObj2; 
        Product2 pro1 =   new Product2 (Name = 'Birdeye Prime',productCode='Birdeye Prime', Family = 'Direct', Billing_Frequency__c='Annual', ProductType__c='Bundle', IsActive=true);
        insert pro1;
        Product_Detail__c insertPD = new Product_Detail__c(Enabled__c = true,Product__c = pro1.id, Account__c =accObj2.id);
		insert  insertPD;
    }

    @isTest
    public static void testBatch_ProductDetailsCleanup(){
        test.startTest();
        List<Product_Detail__c> productDetailList = [SELECT id FROM Product_Detail__c];
        Database.executeBatch(new Batch_ProductDetailsCleanup());
        test.stopTest();
    }
}