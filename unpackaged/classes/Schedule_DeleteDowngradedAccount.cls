global with sharing class Schedule_DeleteDowngradedAccount implements Schedulable{
    
   global void execute(SchedulableContext sc) {
        
        Batch_DeleteDowngradedAccount batchable = new Batch_DeleteDowngradedAccount();
        ID batchprocessid = Database.executeBatch( batchable, 200 );       
       }
}