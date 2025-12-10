global class Schedule_ResetUserCappingWeekly implements Schedulable {
	global void execute(SchedulableContext SC) {
        Batch_ResetUserCapping bc = new Batch_ResetUserCapping('Weekly');
        Database.Executebatch(bc,100);   
    }
}