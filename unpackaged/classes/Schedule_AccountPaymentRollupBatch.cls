/**
Purpose of class: Scheduler class for AccountPaymentRollupBatch
@Author:Om Shankar
@Created Date: 26/09/2019
**/
global class Schedule_AccountPaymentRollupBatch implements Schedulable {
    global void execute(SchedulableContext SC) {
        Integer batchSize=Execution_Batch_Size__c.getinstance('AccountPaymentRollupBatch') !=null ? Integer.valueOf(Execution_Batch_Size__c.getinstance('AccountPaymentRollupBatch').batch_size__c):200;
        
        recurly_v2.AccountPaymentRollupBatch bc = new recurly_v2.AccountPaymentRollupBatch();
        
        Database.Executebatch(bc,batchSize);   
    }
}