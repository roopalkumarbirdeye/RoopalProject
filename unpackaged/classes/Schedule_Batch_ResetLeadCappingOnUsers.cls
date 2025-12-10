/**
Purpose of class: Scheduler class for Batch_updateUsersForLeadCapping
**/
global class Schedule_Batch_ResetLeadCappingOnUsers implements Schedulable {
     
    global void execute(SchedulableContext SC) {
       
        Batch_ResetLeadCappingOnUsers bs = new Batch_ResetLeadCappingOnUsers();
        Integer batchSize = Integer.ValueOf(Label.Batch_Size_Acoount_Assignment);
        Database.Executebatch(bs,batchSize);   
    }
}