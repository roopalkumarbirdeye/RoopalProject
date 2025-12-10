/**
Purpose of class: Scheduler class for Batch_SalesActivityReports
**/
global class Schedule_Batch_SalesActivityReports implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_SalesActivityReports salesActivity = new Batch_SalesActivityReports();
        Integer batchsize = Execution_Batch_Size__c.getinstance('SalesActivityLead')<>null?(Integer)Execution_Batch_Size__c.getinstance('SalesActivityLead').batch_size__c:100;
        Database.Executebatch(salesActivity,batchsize );   
    }
}