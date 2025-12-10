global class Batch_syncCRMTableScheduler implements Schedulable {

   global void execute(SchedulableContext SC) {
      Batch_syncCRMTable b = new Batch_syncCRMTable(); 
      Integer batchsize=Integer.valueOf(Label.Batch_Size_synchCRM_Details);
      database.executebatch(b,batchsize);      
   }
   
}