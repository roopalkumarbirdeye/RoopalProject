global class Schedule_Batch_updateCSMRepOnAccount implements Schedulable{
    
    global void execute(SchedulableContext sc)
    {
        Batch_updateCSMRepOnAccount obj = new Batch_updateCSMRepOnAccount();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_UpdateAccCSM');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
    }

}