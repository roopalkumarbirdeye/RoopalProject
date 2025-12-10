/**
Purpose of class: Scheduler class for creating case for invoice past due 10 days
**/
global class Schedule_CreateCaseRecurlyInvoicePastDue implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_CreateCaseRecurlyInvoicePastDue bs = new Batch_CreateCaseRecurlyInvoicePastDue();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Send_Invoice_Past_Due);
        Database.Executebatch(bs,batchSize);   
    }
}