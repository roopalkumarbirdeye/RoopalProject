/*
Name:Om Shankar
Date:11-06-2021
Userstory:BIRDEYE-85208
*/
public class ScheduleQueueablesendSMSCallout implements Schedulable {
    map<id,id>leadOwnerMap=new map<id,id>();
    
    public ScheduleQueueablesendSMSCallout(map<id,id>leadOwnerMaps){
        if(leadOwnerMaps!=null && !leadOwnerMaps.isEmpty()){
            leadOwnerMap=leadOwnerMaps;
        }
    }
    public void execute(SchedulableContext sc) {
        system.enqueuejob(new SMSGlipLeadJob(leadownermap)); 
        // Abort the job once the job is queued
        System.abortJob(sc.getTriggerId());
    }
}