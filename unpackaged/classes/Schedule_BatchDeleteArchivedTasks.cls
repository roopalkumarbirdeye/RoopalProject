/*
    @Name:Yash Sharma
    @Userstory:BIRD-39707
    @Created Date:- 04th April 2024
    @Description :Scheduler for Batch Class - Batch_DeleteArchivedTasks
*/
global class Schedule_BatchDeleteArchivedTasks implements Schedulable{
    global void execute(System.SchedulableContext sc)
    {
        Batch_DeleteArchivedTasks batch = new Batch_DeleteArchivedTasks('deleteArchivedTasks');
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_SystemGeneratedTask');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(batch,batchSize);
    }
}