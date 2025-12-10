/**
Purpose of class: Scheduler class for creating VA team tasks
**/
global class Schedule_CreateVATeamtasks implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_CreateVATeamtasks bs = new Batch_CreateVATeamtasks();
        Database.Executebatch(bs,200);   
    }
}