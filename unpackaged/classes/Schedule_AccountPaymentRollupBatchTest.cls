@isTest
private class Schedule_AccountPaymentRollupBatchTest{
    static testMethod void TestSchedule_AccountPaymentRollupBatchTest(){
        Test.StartTest();
        Schedule_AccountPaymentRollupBatch  rollUoAcc= new Schedule_AccountPaymentRollupBatch();
        String sch = '0 0 23 * * ? ';
        system.schedule('AccountPaymentRollupBatch',sch,rollUoAcc);
        
        Test.StopTest(); 
        
    }
    
}