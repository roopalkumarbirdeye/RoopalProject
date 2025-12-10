/*
    @Name:Sushant Singh
    @Userstory:BIRDEYE-99485
    @Created Date:- 10th May 2022
    @Description :Scheduler for Batch Class - Batch_BackDatedOptyNotification
*/

global class Schedule_Batch_overdueOpptyReminder implements Schedulable {
    
    global void execute(SchedulableContext sc)
    {
        Batch_overdueOpportunityReminder obj = new Batch_overdueOpportunityReminder();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_OverDueOppty');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
    }

}