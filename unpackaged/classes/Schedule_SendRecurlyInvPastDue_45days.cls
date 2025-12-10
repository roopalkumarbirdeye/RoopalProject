/**
Purpose of class: Scheduler class for sending pastdue emails
**/
global class Schedule_SendRecurlyInvPastDue_45days implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SendRecurlyInvoicePastDue_45days bs = new Batch_SendRecurlyInvoicePastDue_45days();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Send_Invoice_Past_Due);
        Database.Executebatch(bs,batchSize);   
    }
}