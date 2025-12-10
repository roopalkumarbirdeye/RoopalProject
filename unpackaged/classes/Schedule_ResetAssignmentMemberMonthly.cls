global class Schedule_ResetAssignmentMemberMonthly implements Schedulable {
	global void execute(SchedulableContext SC) {
        Batch_ResetAssignmentGroupMember bc = new Batch_ResetAssignmentGroupMember('Monthly');
        Database.Executebatch(bc,100);   
    }
}