public class Batch_AccountCCRepUpdateSchedule implements Schedulable{

    public void execute(SchedulableContext sc){
        
        Batch_AccountCCRepUpdate objBatch = new Batch_AccountCCRepUpdate();
        Database.executeBatch(objBatch);
    }
}