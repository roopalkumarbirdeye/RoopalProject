/**
Purpose of class: Scheduler class for Batch_UpdateOppManagerJugment 
**/
global class Schedule_Batch_UpdateOppManagerJugment implements Schedulable{
    global void execute(SchedulableContext SC) {
        Batch_UpdateOppManagerJugment  bs = new Batch_UpdateOppManagerJugment();
        Database.Executebatch(bs);
    }
}