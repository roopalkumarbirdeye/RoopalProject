/*
    @Name:Sushant Singh
    @Userstory:BIRD-28437
    @Created Date:- 04th April 2024
    @Description :Scheduler for Batch Class - Batch_updateConTotalOnAcc
*/

global class Schedule_Batch_updateConTotalOnAcc implements Schedulable {
    
    global void execute(System.SchedulableContext sc)
    {
        Batch_updateConTotalOnAcc batch = new Batch_updateConTotalOnAcc();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_updateConTotal');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):2000;
        ID batchprocessid = Database.executeBatch(batch,batchSize);
    }

}