global class ProcessOrphanActivitiesBatchScheduler implements Schedulable {
    
    /**
        * Scheduler for Link orphan Activities Batch.
        *
        * @author        : 
        * @created       : 10 Sept 18
        * @description   :  
    */

    global void execute(SchedulableContext sc) {
    
        Integer batchsize = 200;
        if(String.isNotBlank( Label.Orphan_Processed_Scheduled_batch_size )){
            batchsize = Integer.valueOf(Label.Orphan_Processed_Scheduled_batch_size);
        }
    
        ProcessOrphanActivities POA = new ProcessOrphanActivities(); 
        database.executebatch( POA, batchsize );
    }
        
        
    //String CRON_EXP = '0 0 * * * ?';
    //ProcessOrphanActivitiesBatchScheduler sch = new ProcessOrphanActivitiesBatchScheduler();
    //system.schedule('Hourly Batch Schedule job for Process Orphan Activities: ', CRON_EXP, sch);

}