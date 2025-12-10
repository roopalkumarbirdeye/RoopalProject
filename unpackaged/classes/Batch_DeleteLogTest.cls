@isTest
private class Batch_DeleteLogTest {
    @testsetup
    static void setup(){
        Log__c log = new Log__c();
        log.Name = 'Test';
        insert log;
        
        List<Master_Config__c> configs = new List<Master_Config__c>();
        Master_Config__c config = new Master_Config__c();
        config.Name = 'DeleteLogsA';
        config.QueryText__c = 'CreatedDate = TODAY';
        configs.add(config);
        
        Master_Config__c config1 = new Master_Config__c();
        config1.Name = 'DeleteLogsQueryFilterLogic';
        config1.FilterLogic__c = 'DeleteLogsA';
        configs.add(config1);
        
        insert configs;

    }
    
    @isTest
    static void testSchedule_Batch_DeleteLog(){
        Test.startTest();
            String cronexpression = '0 0 10 ? * *';
            Schedule_Batch_DeleteLog batch1 = new Schedule_Batch_DeleteLog();
            System.schedule('deleteLog', cronexpression, batch1);
        Test.stopTest();
        
    }
}