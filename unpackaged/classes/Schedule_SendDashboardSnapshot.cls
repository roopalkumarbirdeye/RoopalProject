/**
Purpose of class: Scheduler class for sending dashboard
**/
global class Schedule_SendDashboardSnapshot implements Schedulable {
   global void execute(SchedulableContext SC) {
   Batch_SendDashboardSnapshot bs= new Batch_SendDashboardSnapshot();
   Database.Executebatch(bs,1);   
   }
}