/*
@Name: Ritesh
@Change:New
@User Stroy : BIRDEYE-106339
@Created Date:- 12/12/2022
@Description :Scheduler for adding reseller billing records
*/
global class Schedule_AddResellerBillingForAccount implements Schedulable {
        global void execute(SchedulableContext sc) {
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_ResellerBillingForAccount');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        
        Batch_AddResellerBillingForAccount obj = new Batch_AddResellerBillingForAccount();
        ID batchprocessid = Database.executeBatch(obj,batchSize);        
    }
}