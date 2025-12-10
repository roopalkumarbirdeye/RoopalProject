global class Schedule_SikkaCaseResolveProcess  implements Schedulable {
    
    /**
        * Scheduler for Case resolve Batch Process.
        *
        * @author        : 
        * @created       : 10 Sept 18
        * @description   :  
    */

    global void execute(SchedulableContext sc) {
    
        Batch_SikkaCaseResolveProcess CCRP = new Batch_SikkaCaseResolveProcess(); 
        database.executebatch( CCRP );
    }
        
        
    //String CRON_EXP = '0 0 * * * ?';
    //CaseCloseBatchProcesssch = new CaseCloseBatchProcess();
    //system.schedule('Batch Schedule job for Process cases to resolve: ', CRON_EXP, sch);

}