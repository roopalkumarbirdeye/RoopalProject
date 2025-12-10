/**
Purpose of class: Scheduler class for sending Retention dashboard
**/
global class Schedule_SendRetentionDashboard  implements Schedulable {
   global void execute(SchedulableContext SC) {
   Batch_SendRetentionDashboard bs= new Batch_SendRetentionDashboard();
   Database.Executebatch(bs,1);   
   }
}