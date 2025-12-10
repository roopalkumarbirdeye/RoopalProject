/**
Purpose of class: Scheduler class for sending onboard meeting scheduled emails
**/
global class Schedule_SendOnboardMeetingScheduled implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SendOnboardMeetingScheduled bc = new Batch_SendOnboardMeetingScheduled();
        Database.Executebatch(bc,100);   
    }
}