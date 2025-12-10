/*
 @author: om Shankar
 @date: 2024-06-10
 @description: Batch class to fix Product_Detail__c records that reference non-CPQ products by matching product names to CPQ products. 
 This batch queries Product_Detail__c records where the related Product2 is not a CPQ product and attempts to find a matching CPQ product by name.
 If a match is found, it updates the Product__c lookup to point to the correct CPQ product.
*/
public class Batch_FixProductDetailsDiscrepancies implements Database.Batchable<SObject>,Database.Stateful {
    //Map to hold Product Name to Product Id for CPQ products
    Map<String,Id> cpqProductMap=new Map<String,Id>();
    /*
    @description: Start method to initialize the batch and build the CPQ product map
     @param bc Database.BatchableContext
     @return Database.QueryLocator
    */
    public Database.QueryLocator start(Database.BatchableContext bc){//Build the CPQ product map
        for(Product2 prod : [SELECT Id,Name,ProductCode,External_ID__c,Is_CPQ__c FROM Product2 WHERE Is_CPQ__c=true]){
            cpqProductMap.put(prod.Name,prod.Id);
        }//Query Product_Detail__c records with non-CPQ products
        return Database.getQueryLocator([
            SELECT Id,Account_Number__c,Product__c,Product_Detail_External_ID__c,Product_Name__c,Name,Product__r.Name,Product__r.Is_CPQ__c
            FROM Product_Detail__c
            WHERE Product__r.Is_CPQ__c=false and createdDate<=Today
        ]);
    }
    /*@description: Execute method to process each batch of Product_Detail__c records
     @param bc Database.BatchableContext
     @param scope List<SObject> - List of Product_Detail__c records in the current batch
    */
    public void execute(Database.BatchableContext bc,List<SObject> scope){
        List<Product_Detail__c> recordsToUpdate=new List<Product_Detail__c>();

        for(SObject s : scope){
            Product_Detail__c pd=(Product_Detail__c)s;//Match product name to CPQ product
            if(cpqProductMap.containsKey(pd.Product__r.Name)){
                pd.Product__c=cpqProductMap.get(pd.Product__r.Name);
                recordsToUpdate.add(pd);
            }
        }

        if(!recordsToUpdate.isEmpty()){
            try {
                update recordsToUpdate;
            } catch(DmlException e){
                System.debug('Error updating Product_Detail__c records: '+e.getMessage());
            }
        }
    }
    /*@description: Finish method to perform any final operations after batch completion
     @param BC Database.BatchableContext
    */
    public void finish(Database.BatchableContext BC){//Optional: Add logging or email notification
        System.debug('Batch_FixProductDetailsDiscrepancies completed.');
    }
}