/*
@Author:Om Shankar
@Change:New BIRDEYE-67798
@Created Date:- 29 Sep 2020
@modified by: 

@Description :Scheduler Class of Batch_AutoRenewServiceContracts
*/
public class Schedule_Batch_AutoRenewServiceContracts {
    public static string message = 'remove class';
    public static void justIncrement(){
        Integer i = 0;
    }
}
/*global class Schedule_Batch_AutoRenewServiceContracts implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_AutoRenewServiceContracts autoRenew= new Batch_AutoRenewServiceContracts();
        Integer batchsize = Execution_Batch_Size__c.getinstance('AutoReNewServiceContract')<>null?(Integer)Execution_Batch_Size__c.getinstance('AutoReNewServiceContract').batch_size__c:100;
        Database.Executebatch(autoRenew,batchsize );   
    }
} */