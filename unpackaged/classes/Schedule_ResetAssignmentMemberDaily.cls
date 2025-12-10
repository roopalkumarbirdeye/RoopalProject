global class Schedule_ResetAssignmentMemberDaily implements Schedulable {
	global void execute(SchedulableContext SC) {
        Batch_ResetAssignmentGroupMember bc = new Batch_ResetAssignmentGroupMember('Daily');
        Database.Executebatch(bc,100);   
    }
}