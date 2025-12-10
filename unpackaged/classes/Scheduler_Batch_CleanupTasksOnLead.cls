/**
 * Created By: Om Shankar
 * Purpose: Scheduler class of Batch_CleanupTasksOnLead
 */
global  class Scheduler_Batch_CleanupTasksOnLead implements Schedulable {
    global void execute(schedulableContext SC) {
        Batch_CleanupTasksOnLead bc = new Batch_CleanupTasksOnLead();
        Database.Executebatch(bc,2000);    
    }
}