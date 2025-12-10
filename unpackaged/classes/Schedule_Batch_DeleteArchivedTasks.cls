/*
    @Name:Sushant Singh
    @Userstory:BIRDEYE-96701
    @Created Date:- 08th March  2022
    @Description :Scheduler for Batch Class - Batch_DeleteArchivedTasks
*/

global class Schedule_Batch_DeleteArchivedTasks implements Schedulable {
    
    global void execute(System.SchedulableContext sc)
    {
        Batch_DeleteArchivedTasks batch = new Batch_DeleteArchivedTasks('deleteSystemGeneratedTasks');
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_SystemGeneratedTask');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(batch,batchSize);
    }

}