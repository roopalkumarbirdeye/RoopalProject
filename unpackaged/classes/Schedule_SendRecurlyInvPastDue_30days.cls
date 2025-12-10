/**
Purpose of class: Scheduler class for sending pastdue emails
**/
global class Schedule_SendRecurlyInvPastDue_30days implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SendRecurlyInvoicePastDue_30days bs = new Batch_SendRecurlyInvoicePastDue_30days();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Send_Invoice_Past_Due);
        Database.Executebatch(bs,batchSize);   
    }
}