/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-50191
    @Change:New
    @Created Date:- 12th July  2019
    @Description :Purpose of class: Scheduler class for Batch_AccountAssignmentSDR

*/   
global class Schedule_LeadReAssignmentClaimStarted implements Schedulable {


    global void execute(SchedulableContext sc)
    {        
        LeadReAssignmentClaimStartedBatch b = new LeadReAssignmentClaimStartedBatch ('LeadReassignClaim');       
        database.executebatch(b,200);
    }
}