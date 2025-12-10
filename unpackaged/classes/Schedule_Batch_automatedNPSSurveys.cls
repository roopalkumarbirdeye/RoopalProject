/**
Purpose of class: Scheduler class for Batch_automatedNPSSurveys
**/
global class Schedule_Batch_automatedNPSSurveys implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_automatedNPSSurveys bs = new Batch_automatedNPSSurveys();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_AutoNPSSurveys);
        Database.Executebatch(bs,batchSize);   
    }
}