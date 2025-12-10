public class Schedule_Batch_CustomerSegmentQuarter implements Schedulable {
   
   	public Schedule_Batch_CustomerSegmentQuarter(){
        
    }
   public void execute(SchedulableContext sc) {
       
       Batch_CustomerSegmentQuarter obj = new Batch_CustomerSegmentQuarter();
       Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_CustomerSegmentQuarter');
       Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):2000;
       ID batchprocessid = Database.executeBatch(obj,batchSize);
   }
}