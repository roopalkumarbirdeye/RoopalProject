/**
Purpose of class: Scheduler class for Batch_InsertMRRHistoryMonthly
**/
global class Schedule_Batch_CreateRenewalOpportunity {
    public static string message = 'remove class';
    public static void justIncrement(){
        Integer i = 0;
    }
    /*global void execute(SchedulableContext SC) {
        Batch_CreateRenewalOpportunities bs = new Batch_CreateRenewalOpportunities();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Renewal_Opp);
        Database.Executebatch(bs,batchSize);   
    }*/
}