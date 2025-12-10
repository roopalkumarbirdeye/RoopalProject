/*
@Name:Sushant Singh
@Userstory:BIRDEYE-116042
@Created Date:- 27th Feb  2023
@Description :Scheduler for batch class - Batch_EmailMessagesCleanup
*/

global class Schedule_Batch_EmailMessagesCleanup implements Schedulable {
    
    global void execute(SchedulableContext SC) 
    {
        Batch_EmailMessagesCleanup  bs = new Batch_EmailMessagesCleanup('PhoneNumberReport');
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Lead_Type_Update);
        Database.Executebatch(bs,batchSize);   
    }

}