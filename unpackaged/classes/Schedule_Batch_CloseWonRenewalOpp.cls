public class Schedule_Batch_CloseWonRenewalOpp implements Schedulable{
    public void execute(SchedulableContext sc) {
        Batch_CloseWonRenewalOpp batch = new Batch_CloseWonRenewalOpp();
        Database.executeBatch(batch, 20);
    }
}