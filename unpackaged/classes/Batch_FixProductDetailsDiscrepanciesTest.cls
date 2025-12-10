/*
 @author: om Shankar
 @date: 2024-06-10
 @description: Batch class to fix Product_Detail__c records that reference non-CPQ products by matching product names to CPQ products
*/
 @isTest
private class Batch_FixProductDetailsDiscrepanciesTest {

    @testSetup
    static void setupTestData(){//Create CPQ Products
        Account acc=new Account(Name='Test Account');
        insert acc;
        List<Product2> cpqProducts=new List<Product2>();
        for(Integer i=1; i <=3; i++){
            cpqProducts.add(new Product2(Name='Product '+i,ProductCode='P00'+i,External_ID__c='EXT00'+i,Is_CPQ__c=true));
        }
        insert cpqProducts;//Create Non-CPQ Products
        List<Product2> nonCpqProducts=new List<Product2>();
        for(Integer i=1; i <=3; i++){
            nonCpqProducts.add(new Product2(Name='Product '+i,ProductCode='NP00'+i,External_ID__c='NXT00'+i,Is_CPQ__c=false));
        }
        insert nonCpqProducts;//Create Product_Detail__c records referencing non-CPQ products
        List<Product_Detail__c> productDetails=new List<Product_Detail__c>();
        for(Integer i=0; i < 3; i++){
            productDetails.add(new Product_Detail__c(Name='Detail '+i,account__c=acc.Id,Product__c=nonCpqProducts[i].Id,Product_Detail_External_ID__c='PDX00'+i));
        }
        insert productDetails;
    }

    @isTest
    static void testBatchExecution(){
        Test.startTest();
        Batch_FixProductDetailsDiscrepancies batch=new Batch_FixProductDetailsDiscrepancies();
        Database.executeBatch(batch,200);
        Test.stopTest();//Verify that Product__c was updated to CPQ product
        List<Product_Detail__c> updatedDetails=[
            SELECT Id,Product__c,Product__r.Is_CPQ__c,Product__r.Name
            FROM Product_Detail__c
        ];

        for(Product_Detail__c pd : updatedDetails){
            System.assertEquals(true,pd.Product__r.Is_CPQ__c,'Product should be CPQ');
        }
    }
}