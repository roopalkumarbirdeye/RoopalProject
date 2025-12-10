/**
Purpose of class: Scheduler class for reactivating account
**/
global class Schedule_ReactivateAccRecurlyInvPastDue implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_ReactivateAccRecurlyInvoicePastDue bs = new Batch_ReactivateAccRecurlyInvoicePastDue();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Suspend_Reactivate);
        Database.Executebatch(bs,batchSize);   
    }
}