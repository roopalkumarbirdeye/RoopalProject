public class Schedule_Batch_CustomerToProspect implements Schedulable{
    public Schedule_Batch_CustomerToProspect(){
        
    }
   	public void execute(SchedulableContext sc) {
       
       	Batch_CustomerToProspect obj = new Batch_CustomerToProspect();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_CustomerToProspect');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
   }
}