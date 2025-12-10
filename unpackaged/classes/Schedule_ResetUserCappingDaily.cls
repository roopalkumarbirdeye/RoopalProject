global class Schedule_ResetUserCappingDaily implements Schedulable {
	global void execute(SchedulableContext SC) {
        Batch_ResetUserCapping bc = new Batch_ResetUserCapping('Daily');
        Database.Executebatch(bc,100);   
    }
}