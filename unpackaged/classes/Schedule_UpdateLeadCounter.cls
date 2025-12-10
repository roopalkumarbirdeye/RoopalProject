/**
Purpose of class: Scheduler class for reasssigning smb leads
**/
global class Schedule_UpdateLeadCounter implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_UpdateLeadCounter bs = new Batch_UpdateLeadCounter();
        Database.Executebatch(bs,100);   
    }
}