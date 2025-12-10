global class Schedule_CreateDebookQuotaCreditOpp implements Schedulable{
	public void execute(SchedulableContext sc){        
        Id batchJobId2 = Database.executeBatch(new Batch_CreateDebookQuotaCredit('Opportunity'), 200);
    }
}