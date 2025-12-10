/**
Purpose of class: Scheduler class for Batch_PromotersCheckIn
**/
global class Schedule_Batch_PromotersCheckIn implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_PromotersCheckIn bs = new Batch_PromotersCheckIn();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_AutoNPSSurveys);
        Database.Executebatch(bs,batchSize);   
    }
}