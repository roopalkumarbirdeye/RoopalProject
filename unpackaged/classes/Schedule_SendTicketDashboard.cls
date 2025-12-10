/**
Purpose of class: Scheduler class for sending Tickets dashboard
**/
global class Schedule_SendTicketDashboard  implements Schedulable {
   global void execute(SchedulableContext SC) {
   Batch_SendTicketDashboard bs= new Batch_SendTicketDashboard();
   Database.Executebatch(bs,1);   
   }
}