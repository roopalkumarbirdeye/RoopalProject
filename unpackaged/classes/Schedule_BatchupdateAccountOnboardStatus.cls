/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-57735
    @Change:New
    @Created Date:- 28th Nov  2019
    @Description :Schedule class for updating all Account with onboard status as Pending whose reschedule Date is greater than 14 days
*/


global with sharing class Schedule_BatchupdateAccountOnboardStatus implements Schedulable{
    
   global void execute(SchedulableContext sc) {
       Execution_Batch_Size__c executionbatch= Execution_Batch_Size__c.getValues('Onboard Status');

        Batch_updateAccountOnboardStatus batchable = new Batch_updateAccountOnboardStatus();
        ID batchprocessid = Database.executeBatch(batchable,Integer.valueof(executionbatch.Batch_Size__c));       
       }
}