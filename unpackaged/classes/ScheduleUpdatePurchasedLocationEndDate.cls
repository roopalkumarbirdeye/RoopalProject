global class ScheduleUpdatePurchasedLocationEndDate implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_updatePurchasedLocationEndDate obj = new Batch_updatePurchasedLocationEndDate();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_updateLocEndDate');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
    }

}