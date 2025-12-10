@isTest
private class Schedule_updateUsersForLeadCapping_Test{

     @testSetup
    static void setupdata(){
        List<master_config__c> customSet=new List<master_config__c>();
        customSet.add(new master_config__c(Name='LeadCapA',FieldName__c='isActive',FieldOperator__c='=',FieldType__c='boolean',FieldValue__c='True'));
        customSet.add(new master_config__c(Name='LeadCapB',QueryText__c='Current_Assigned_Leads__c!=null'));
        customSet.add(new master_config__c(Name='LeadCapQueryFilterLogic',FilterLogic__c='LeadCapA AND LeadCapB LIMIT 1'));
        
        insert customSet;
        
        Id profileid=[select id from profile where name='SYstem Administrator' limit 1 ].id;
        Id roleId =  [select id from userrole where name like  '%Channel%' limit 1 ].id;
        
         createTestUser('test111.userabc1@test.com','test.user1abc@test.com',profileid,roleId,'1-9');
         createTestUser('test213.userdef2@test.com','test.user2def@test.com',profileid,roleId,'10-24');
         createTestUser('test324.userghi3@test.com','test.user3ghi@test.com',profileid,roleId,'25-99');
         createTestUser('test878.userjkl4@test.com','test.user4jkl@test.com',profileid,roleId,'100+');
    }
    
    static testMethod void batchupdateUsersForLeadCappingTest(){        
        
        Test.startTest();
        Schedule_Batch_ResetLeadCappingOnUsers batchUsr= new Schedule_Batch_ResetLeadCappingOnUsers();
        String sch = '0 0 23 * * ?';
        system.schedule('Test batchupdateUsersForLeadCapping', sch, batchUsr);
       
        Test.StopTest(); 
    }   
    
    @future
    private static void createTestUser(String userName,string emailid, id profileid, id roleId,string subSegment) {
      String orgId = UserInfo.getOrganizationId();
      String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
      Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
      String uniqueName = orgId + dateString + randomInt;
  
        User u = new User(
        isactive=true,
        Username =uniqueName + '@test' + orgId + '.org',
        Email = emailid,
        LastName = 'LastName',
        FirstName = 'FirstNameTest',
        Alias = uniqueName.substring(18, 23),
        ProfileId = profileid,
        EmailEncodingKey='UTF-8',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Los_Angeles',
        Country = 'US',
        //Maximun_Lead_Capping__c=30,
        //Current_Assigned_Leads__c=10,
        
        Title = 'Territory Manager',
        userroleid=roleId
      );
  
      insert u;
    }
  
}