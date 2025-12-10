/**
Purpose of class: Scheduler class for creating cancellation cases for 90 days past due
**/
global class Schedule_CancellationCaseRecurlyInvDue implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_CancellationCaseRecurlyInvoiceDue bs = new Batch_CancellationCaseRecurlyInvoiceDue();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Send_Invoice_Past_Due);
        Database.Executebatch(bs,batchSize);   
    }
}