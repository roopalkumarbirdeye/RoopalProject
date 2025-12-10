public class Schedule_Batch_UpdateContractDate implements Schedulable{
    
    public void execute(SchedulableContext sc) {
        Batch_UpdateContractDate obj = new Batch_UpdateContractDate();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_ContractDateOnAccount');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):2000;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
        
    }
}