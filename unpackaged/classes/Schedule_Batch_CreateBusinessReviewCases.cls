/**
Purpose of class: Scheduler class for Batch_CreateBusinessReviewCases 
**/
global class Schedule_Batch_CreateBusinessReviewCases  implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_CreateBusinessReviewCases  bs = new Batch_CreateBusinessReviewCases();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_CreateBusinessReviewCases);
        Database.Executebatch(bs,batchSize);   
    }
}