/*
@Name: Ritesh
@Change:New
@User Stroy : BIRDEYE-93915
@Created Date:- 06/30/2022
@Description :Scheduler for updating Account on EmailMessage and Task creation
*/
global class Schedule_UpdateLastContactDateAccount implements Schedulable {
        global void execute(SchedulableContext sc) {
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_UpdateLastConDateAcc');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        
        Batch_UpdateLastContactDateAccount obj = new Batch_UpdateLastContactDateAccount('Task');
        ID batchprocessid = Database.executeBatch(obj,batchSize);        
    }
}