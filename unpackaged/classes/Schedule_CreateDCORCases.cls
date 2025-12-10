global class Schedule_CreateDCORCases  implements Schedulable {
    
    /**
        * Scheduler for create DCOR30 cases
        *
        * @author        : Gaurav
        * @created       : 24 May 2019
    */

    global void execute(SchedulableContext sc) {
    
        Batch_CreateDCORCases bc = new Batch_CreateDCORCases(); 
        database.executebatch(bc,200);
    }
                   
}