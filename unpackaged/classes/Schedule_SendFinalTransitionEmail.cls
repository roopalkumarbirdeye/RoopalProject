/**
Purpose of class: Scheduler class for sending final transition emails
**/
global class Schedule_SendFinalTransitionEmail implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SendFinalTransitionEmail bc = new Batch_SendFinalTransitionEmail();
        Database.Executebatch(bc,100);   
    }
}