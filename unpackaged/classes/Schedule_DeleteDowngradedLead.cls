global with sharing class Schedule_DeleteDowngradedLead implements Schedulable{
    
   global void execute(SchedulableContext sc) {
        
        Batch_DeleteDowngradedLead batchable = new Batch_DeleteDowngradedLead();
        ID batchprocessid = Database.executeBatch( batchable, 200 );       
       }
       
}