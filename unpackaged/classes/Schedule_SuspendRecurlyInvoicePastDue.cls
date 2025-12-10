/**
Purpose of class: Scheduler class for suspending account sending pastdue emails
**/
global class Schedule_SuspendRecurlyInvoicePastDue implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SuspendRecurlyInvoicePastDue bs = new Batch_SuspendRecurlyInvoicePastDue();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Suspend_Reactivate);
        Database.Executebatch(bs,batchSize);   
    }
}