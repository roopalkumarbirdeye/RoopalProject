/**
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 */
@isTest
private class LeadReAssignmentClaimStartedBatchTest {


   @testSetup
    static void setupTestData (){
       
       
        // TO DO: implement unit test
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=true);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        
        insert lstclc;
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        List<sObject> ls = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Lead_ReAssign');

        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        Lead leadObj1 = new Lead( LastName='test lead',website='www.google.com',Status='New',Auto_Assignment__c=true,company='test company',LeadSource='Web Lead',OwnerId=birdeyeAdminUser.Id );
        insert leadObj1;
        leadObj1.MQL_DateTime__c=Datetime.now().adddays(-5);
        update leadObj1;
        
      }

    static testMethod void myUnitTest() {

        
        Test.startTest();
         String sch = '0 1 1 * * ?';
         
        System.schedule ('Batch1', sch, new Schedule_LeadReAssignmentClaimStarted() ); 
       
        Test.stopTest();
    }
    
 
}