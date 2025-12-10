global class Schedule_ResetUserCappingMonthly implements Schedulable {
	global void execute(SchedulableContext SC) {
        Batch_ResetUserCapping bc = new Batch_ResetUserCapping('Monthly');
        Database.Executebatch(bc,100);   
    }
}