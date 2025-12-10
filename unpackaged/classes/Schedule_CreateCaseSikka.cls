/**
Purpose of class: Scheduler class for creating Sikka Cases
**/
global class Schedule_CreateCaseSikka implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_CreateCaseSikka bc = new Batch_CreateCaseSikka();
        Database.Executebatch(bc,100);   
    }
}