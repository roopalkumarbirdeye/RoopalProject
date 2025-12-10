global class Schedule_Batch_CalculateCABHOnCaseObj implements Schedulable {
      
    Integer intervalMinutes;
    global void execute(SchedulableContext SC) {
        // Re-schedule ourself to run again in "intervalMinutes" time
        intervalMinutes=Integer.valueof(Label.Job_Schedule_Frequency_calculateCABH);
        DateTime now  = DateTime.now();
        DateTime nextRunTime = now.addMinutes(intervalMinutes);
        String cronString = '' + nextRunTime.second() + ' ' + nextRunTime.minute() + ' ' + 
        nextRunTime.hour() + ' ' + nextRunTime.day() + ' ' + 
        nextRunTime.month() + ' ? ' + nextRunTime.year(); 
        
        System.schedule('Schedule_Batch_CalculateCABHOnCaseObj -' + now.format(), cronString, new Schedule_Batch_CalculateCABHOnCaseObj ());
        
        // Abort the current job
        Id jobId = sc.getTriggerId();
        System.abortJob(jobId);     
        
        // Launch a batch job or call a future method to do the actual work
        Batch_CalculateCABHOnCaseObj bs = new Batch_CalculateCABHOnCaseObj();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Calculate_CABH);
        Database.Executebatch(bs,batchSize);   
    }
}