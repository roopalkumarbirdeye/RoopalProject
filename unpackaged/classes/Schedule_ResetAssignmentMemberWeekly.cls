global class Schedule_ResetAssignmentMemberWeekly  implements Schedulable {
	global void execute(SchedulableContext SC) {
        Batch_ResetAssignmentGroupMember bc = new Batch_ResetAssignmentGroupMember('Weekly');
        Database.Executebatch(bc,100);   
    }
}