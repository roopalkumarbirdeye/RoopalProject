/**
Purpose of class: Scheduler class for sending Tickets dashboard
**/
global class Schedule_SendTicketReminder  implements Schedulable {
   global void execute(SchedulableContext SC) {
   Batch_SendTicketReminder bs= new Batch_SendTicketReminder();
   Database.Executebatch(bs,2000);   
   }
}