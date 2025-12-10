@isTest
private class Batch_syncCRMTableTest{

    static testMethod void testsyncCRMTable(){
        //create custom settings 
        CRM_Sync__c cSync =new CRM_Sync__c();
        cSync.Name='CRMSynch';
        cSync.API_URL__c='https://content.birdeye.com/demo/api/support/integrations/billing';
        //cSync.API_URL__c='https://success.birdeye.com/api/support/integrations';
        cSync.Record_Count__c  =200;
        cSync.Time_Out__c=10;
        insert cSync ;
        //Create 
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseCRMSync());
        Test.startTest();
        
        
        Batch_syncCRMTableScheduler batchCRM= new Batch_syncCRMTableScheduler();
        String sch = '0 0 23 * * ?';
        system.schedule('Test Batch_synchCRMTableTest', sch, batchCRM);
        
        Test.StopTest(); 
    }
}