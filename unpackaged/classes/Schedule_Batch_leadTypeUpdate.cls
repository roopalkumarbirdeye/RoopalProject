/**
Purpose of class: Scheduler class for Batch_leadTypeUpdate
**/
global class Schedule_Batch_leadTypeUpdate implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_leadTypeUpdate  bs = new Batch_leadTypeUpdate('Small Business');
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Lead_Type_Update);
        Database.Executebatch(bs,batchSize);   
    }
}