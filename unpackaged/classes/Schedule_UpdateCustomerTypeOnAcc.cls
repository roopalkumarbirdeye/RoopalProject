public class Schedule_UpdateCustomerTypeOnAcc implements Schedulable {
    public void execute(SchedulableContext sc) {
        Batch_UpdateCustomerTypeOnAcc batch = new Batch_UpdateCustomerTypeOnAcc();
        Database.executeBatch(batch, 20);
    }
}