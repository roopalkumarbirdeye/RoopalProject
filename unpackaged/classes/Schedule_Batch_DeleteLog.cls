public class Schedule_Batch_DeleteLog implements Schedulable {
   
   
   public void execute(SchedulableContext sc) {
       
       Batch_DeleteLog obj = new Batch_DeleteLog();
       Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_DeleteLog');
       Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):2000;
       ID batchprocessid = Database.executeBatch(obj,batchSize);
       
        
   }
}