global class ClosedLostAccountScheduled implements Schedulable {

   global void execute(SchedulableContext SC) {
      ClosedLostAccountTriggerHandler b = new ClosedLostAccountTriggerHandler(); 
      Integer batchsize=Integer.valueOf(Label.ClosedLostAccountBatch);
      database.executebatch(b,batchsize);      
   }
   
}