/**
Purpose of class: Scheduler class for sending SMB Opp Stages Alerts
**/
global class Schedule_SendNotificationsSMBOppStages implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SendNotificationsSMBOppStages bc = new Batch_SendNotificationsSMBOppStages();
        Database.Executebatch(bc,100);   
    }
}