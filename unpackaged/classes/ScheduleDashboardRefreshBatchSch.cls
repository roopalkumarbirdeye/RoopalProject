global class ScheduleDashboardRefreshBatchSch implements Schedulable{
     
    global void execute(SchedulableContext sc){
        ScheduleDashboardRefreshBatch  refDashboardObj = new ScheduleDashboardRefreshBatch();
        database.executebatch(refDashboardObj,1);
    }
}