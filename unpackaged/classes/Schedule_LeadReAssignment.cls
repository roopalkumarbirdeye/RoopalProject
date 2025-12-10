/**
Purpose of class: Scheduler class for reasssigning smb leads
**/
global class Schedule_LeadReAssignment implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_LeadReAssignment bs = new Batch_LeadReAssignment();
        Database.Executebatch(bs,100);   
    }
}