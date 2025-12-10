/*
    @Name:Om SHankar
    @Userstory:BIRDEYE-96152
    @Created Date:- 07th April  2022
    @Description :Scheduler for Batch Class - Batch_UpdateMobileTextableOnLead
*/

global class Schedule_BatchUpdateMobileTextableOnLead implements Schedulable {
    
    global void execute(SchedulableContext sc)
    {
        Batch_UpdateMobileTextableOnLead batch = new Batch_UpdateMobileTextableOnLead();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchUpdateMobileTextableOnLead');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(batch,batchSize);
        system.debug('batchprocessid-->>'+batchprocessid);
    }

}