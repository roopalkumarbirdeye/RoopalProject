global class Schedule_Batch_updatePurchasedLocation implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_updatePurchasedLocation obj = new Batch_updatePurchasedLocation();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_PurchasedLocation');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
    }

}