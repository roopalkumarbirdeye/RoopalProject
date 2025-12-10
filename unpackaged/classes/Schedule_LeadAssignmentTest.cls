/**
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 */
@isTest
private class Schedule_LeadAssignmentTest {

    static testMethod void myUnitTest() {
        // TO DO: implement unit test
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        List<sObject> ls = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Lead_BadData_Assign');
        List<sObject> ls1 = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Lead_Assign');
        
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        Lead leadObj = new Lead( LastName='test lead',Status='New',Auto_Assignment__c=false,company='test company',Expired_Date__c=Date.today().adddays(-61),LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj;
        
        Lead leadObj1 = new Lead( LastName='test lead',Status='Downgrade - Unable to Contact', company='test company',Expired_Date__c=Date.today().adddays(-61),LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj1;
        
        Test.startTest();
        
        String sch1 = '0 1 1 * * ?';
        System.schedule ('Batch1', sch1, new Schedule_LeadAssignment() );
        
        Test.stopTest();                       
        
    }
    
    
    static testMethod void myUnitTest2() {
        // TO DO: implement unit test
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        List<sObject> ls = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Lead_BadData_Assign');
        List<sObject> ls1 = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Lead_Assign');
        
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id  limit 1];
        Lead leadObj = new Lead( LastName='test lead',Status='New',Auto_Assignment__c=false,company='test company',Expired_Date__c=Date.today().adddays(-61),LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj;
        
        Lead leadObj1 = new Lead( LastName='test lead',Status='Downgrade - Unable to Contact', company='test company',Expired_Date__c=Date.today().adddays(-61),LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj1;
        
        Test.startTest();
     
        String sch2 = '0 1 1 * * ?';
        System.schedule ('Batch2', sch2, new Schedule_LeadAssignmentDowngrade() );
        
        Test.stopTest();                       
        
    }
}