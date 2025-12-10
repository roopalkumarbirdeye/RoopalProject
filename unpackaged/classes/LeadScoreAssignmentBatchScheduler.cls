global with sharing class LeadScoreAssignmentBatchScheduler implements Schedulable{

    public String query{get;set;}    
    Integer intervalMinutes;
    
    global void execute(SchedulableContext sc) {
        
        // Re-schedule ourself to run again in "intervalMinutes" time
        intervalMinutes=5;
        DateTime now  = DateTime.now();
        DateTime nextRunTime = now.addMinutes(intervalMinutes);
        String cronString = '' + nextRunTime.second() + ' ' + nextRunTime.minute() + ' ' + 
        nextRunTime.hour() + ' ' + nextRunTime.day() + ' ' + 
        nextRunTime.month() + ' ? ' + nextRunTime.year(); 
        System.schedule('LeadScoreAssignmentBatchScheduler-' + now.format(), cronString, new LeadScoreAssignmentBatchScheduler());
        // Abort the current job
        Id jobId = sc.getTriggerId();
        System.abortJob(jobId);     
        // Launch a batch job or call a future method to do the actual work
        
        LeadAssignmentBatch batchable = new LeadAssignmentBatch('LeadScoreAssign');
        ID batchprocessid = Database.executeBatch( batchable, 200 );       
        
        
    }
}