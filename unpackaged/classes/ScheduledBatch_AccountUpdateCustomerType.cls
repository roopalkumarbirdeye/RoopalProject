public class ScheduledBatch_AccountUpdateCustomerType implements Schedulable{
    
    public void execute(SchedulableContext sc){
        Batch_AccountUpdateCustomerType objBc = new Batch_AccountUpdateCustomerType();
        Database.executeBatch(objBc);
    }

}