/*
Name:Om Shankar
Date:11-06-2021
Userstory:BIRDEYE-85208
*/
public class ScheduleQueueableNotifications implements Schedulable {
    set<Id> setOfIds=new Set<Id>();
    
    public ScheduleQueueableNotifications(set<Id>Ids){
        if(Ids!=null && !Ids.isEmpty()){
            setOfIds=Ids;
        }
    }
    public void execute(SchedulableContext sc) {
        System.enqueueJob(new Queueable_SetNotificationFields(setOfIds));
        // Abort the job once the job is queued
        System.abortJob(sc.getTriggerId());
    }
}