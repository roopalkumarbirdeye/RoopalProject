global  class Scheduler_Batch_RetrialAutoNPSSurveys implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_RetrialAutoNPSSurveys bc = new Batch_RetrialAutoNPSSurveys();
        Master_Config__c mConfig=Master_Config__c.getInstance('RANBatchSize');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        Database.Executebatch(bc,batchSize);    
    }
}