global with sharing class Schedule_RepsRiskNotify implements Schedulable{
    
   global void execute(SchedulableContext sc) {
        
        Batch_DebookRisksEmail bc= new Batch_DebookRisksEmail('ORDER by ACCOUNT.Original_Contract_Start_Date__c DESC, Account.ACV__c DESC','RepNotify');
        
        Name_With_Labels__mdt mc = Name_With_Labels__mdt.getInstance('DebookRiskEmailQuery');
        Database.executeBatch( bc, Integer.valueof(mc.Value__c));                
    }
}