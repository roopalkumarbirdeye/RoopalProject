/**
* This class contains unit tests for validating the behavior of Apex classes
* and triggers.
*/
@isTest
private class Schedule_DeleteDowngradedLead_Test{
   
    public static testmethod void testmethod1()
    {
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
       
        List<sObject> ls = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Lead_Bad_Data_Deleteload');

        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        Lead leadObj = new Lead( LastName='test lead',Status = 'Downgrade - Bad Data/Test',Auto_Assignment__c=false,company='test company',Expired_Date__c=Date.today().adddays(-31),LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj;
         Lead leadObj1 = new Lead( LastName='test lead',Status='Downgrade - Unable to Contact', company='test company',Expired_Date__c=Date.today().adddays(-31),LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj1;
        
        test.starttest();
      
        String sch = '0 1 1 * * ?';
        System.schedule ('Batch1', sch, new Schedule_DeleteDowngradedLead() ); 
        test.stoptest();
    }
    

    
    
}