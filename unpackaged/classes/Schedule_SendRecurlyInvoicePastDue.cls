/**
Purpose of class: Scheduler class for sending pastdue emails
**/
global class Schedule_SendRecurlyInvoicePastDue implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SendRecurlyInvoicePastDue bs = new Batch_SendRecurlyInvoicePastDue();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Send_Invoice_Past_Due);
        Database.Executebatch(bs,batchSize);   
    }
}