/*
    Name: LeadAddUser_Test
    Created Date: 2 Nov 2018
    Author: 
    Description: 
    Related Components: LeadAddUser (Class)
*/
@isTest
public class LeadAddUser_Test{
    
    @testSetup
    public static void setupData(){
        List<Lead_add_user_config__c> configList = new List<Lead_add_user_config__c>{
            new Lead_add_user_config__c(
                Name = 'Lead Add User',
                Api_Key__c = '',
                Api_Url__c = 'http://api.demo17.birdeye.com:8080/resources/v1/user/signup',
                Api_Timeout__c = 6000
            )         
        };
        insert configList; 
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
    }
    
    public static testMethod void myUnitTest(){
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        Lead leadObj = new Lead( LastName='test lead', company='test company', LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj;
        
        LeadAddUser.addUserAction(new String[]{leadObj.Id});
        
        Lead leadObj1 = new Lead( LastName='test lead1', Birdeye_url__c = 'https://reviews.birdeye.com/constructeam-1531308076298791', company='test company', LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj1;
        
        LeadAddUser.addUserAction(new String[]{leadObj1.Id});
        
    } 
    //test future method used in LeadAddUser
    public static testMethod void myUnitTest2(){
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        //Lead leadObj = new Lead( LastName='test lead', company='test company', LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        //insert leadObj;
        
        //LeadAddUser.addUserAction(new String[]{leadObj.Id});
        
        Lead leadObj1 = new Lead( LastName='test lead1', Birdeye_url__c = 'https://reviews.birdeye.com/constructeam-1531308076298791', company='test company', LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj1;
        //leadObj1.ownerid=birdeyeAdminUser.id;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseUsageVf());     
        LeadAddUser.addUserAction(new String[]{leadObj1.Id});
        

        test.startTest();
        LeadAddUser.addUser(new String[]{leadObj1.Id});
        Test.stopTest();
    }
    
}