/*
Purpose of class: Test class for class UserTriggerHandler :
Author:Om Shankar
Created Date: Jan 14,2020
*/
@isTest
private class UserTriggerHandlerTest {
    @testSetup
    static void setupdata(){
        createGroups();
        Id profileid=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleId =  [select id from userrole where name like 'US-SDR-All-Manager-1' limit 1 ].id;
        
        createTestUser('test14012020.user@test.com','test.user1@test.com',profileid,roleId);
        
    }
    
    static testMethod void myUnitTest() { 
        User userObj=[SELECT Id,NAME FROM USER WHERE name Like '%test%' LIMIT 1];//,Current_Assigned_Leads__c
        system.debug('userObj--->'+userObj);
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, userObj);
        
        test.starttest();
        
        System.runAs(new User(Id = Userinfo.getUserId())) {
           // userObj.Current_Assigned_Leads__c=1;
            update userObj;
        }
        Test.stoptest();
    }
    // Changes of BIRDEYE-110240
    static testMethod void myUnitTest2() { 
        User userObj=[SELECT Id,NAME, ProfileId, userroleid FROM USER WHERE name Like '%test%' LIMIT 1]; //,Current_Assigned_Leads__c    
        Id roleId =  [select id from userrole where name like 'US-Sales-SmallBusiness-Manager-1' limit 1].id;
        test.starttest();
        User userObj2 = new User(
            isactive=true,
            Username = 'test14012.user@test.com',
            Email = 'test14012.user@test.com',
            LastName = 'LastName',
            FirstName = 'FirstNameTest',
            Alias = 'test14',
            ProfileId = userObj.ProfileId,
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/Los_Angeles',
            Country = 'US',
            Title = 'Territory Manager',
            userroleid=roleId
        );
        insert userObj2;
        userObj2.ManagerId = userObj.Id;
        Update userObj2;
        Test.stoptest();
    }
    
    @isTest
    static void testUpdateOpportunities(){
        List<Opportunity> oppList = new List<Opportunity>();
        UserTriggerHandler.updateOpportunities(JSON.serialize(oppList));
    }
   
    
    @future
    private static void createTestUser(String userName,string emailid, id profileid, id roleId) {
      String orgId = UserInfo.getOrganizationId();
      String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
      Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
      String uniqueName = orgId + dateString + randomInt;
  
      User u = new User(
        isactive=true,
        Username = uniqueName + '@test' + orgId + '.org',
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
        Title = 'Territory Manager',
        userroleid=roleId
        );
  
        insert u;
    }
    private static Group[] createGroups() {
        Group[] groups = new Group[]{};
        Group gLead = new Group(
        Name = 'Lead Test Queue',
        DeveloperName = 'Lead_Test_Queue',
        Type = 'Queue'
        );
        groups.add(gLead);

        Group gCase = new Group(
        Name = 'Case Test Queue',
        DeveloperName = 'Case_Test_Queue',
        Type = 'Queue'
        );
        groups.add(gCase);
        insert groups;

        // Avoid mixed DML operation error
        System.runAs(new User(Id = Userinfo.getUserId())) {
            QueueSobject[] qsos = new QueueSobject[]{};
            QueueSobject qLead = new QueueSobject(
            QueueId = gLead.Id,
            SObjectType = 'Lead'
            );
            qsos.add(qLead);

            
            insert qsos;
        }
        return groups;
    }
    
    private static Assignment_Group__c createAssignmentGroup() {
        Assignment_Group__c ag = new Assignment_Group__c(
        Name = 'Test Assignment Group',
        Maximum_Capping__c=4,
        Minimum_Capping__c=2
        );

        insert ag;
        return ag;
    }
    
    private static Assignment_Group_Queue__c createAssignmentGroupQueue(Assignment_Group__c ag, Group g) {
        Assignment_Group_Queue__c agq = new Assignment_Group_Queue__c(
        Name = g.Name,
        QueueID__c = g.Id,
        Assignment_Group__c = ag.Id
        );

        insert agq;
        return agq;
    }
    private static Assignment_Group_Member__c createAssignmentGroupMember(Assignment_Group__c ag, User u) {
        Assignment_Group_Member__c member = new Assignment_Group_Member__c(
        Assignment_Group__c = ag.Id,
        User__c = u.Id,
        Last_Assigned__c = DateTime.now()
        );

        insert member;
        return member;
        
    }
    
    @isTest
    static void testUpdateMemberActiveStatus() { 
        User userObj=[SELECT Id,NAME FROM USER WHERE name Like '%test%' LIMIT 1];//,Current_Assigned_Leads__c
        system.debug('userObj--->'+userObj);
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, userObj);
        
        test.starttest();
        
        System.runAs(new User(Id = Userinfo.getUserId())) {
           // userObj.Current_Assigned_Leads__c=6;
            update userObj;
        }
        Test.stoptest();
    }
    
    @isTest
    public static void testUpdateUserDepartment()
    {
        test.startTest();
        List<User> userList = new List<User>();
        
        User salesUser = new User();
        salesUser.FirstName='FirstNameSales';
        salesUser.LastName='LastNameSales';
        salesUser.Email='FirstNameSales.LastNameSales@zeemail.com';
        salesUser.Username='FirstNameSales.LastNameSales@zeemail.com.sales';
        salesUser.ProfileId=[Select id from Profile where name like '%Sales%' limit 1].Id;
        salesUser.UserRoleId=[Select id from UserRole where name like '%Sales%' limit 1].Id;
        salesUser.Alias='saleU';
        salesUser.TimeZoneSidKey='America/Los_Angeles';
        salesUser.LocaleSidKey='en_US';
        salesUser.EmailEncodingKey='UTF-8';
        salesUser.LanguageLocaleKey='en_US';
        userList.add(salesUser);
        
        User executiveUser = new User();
        executiveUser.FirstName='FirstNameExe';
        executiveUser.LastName='LastNameExe';
        executiveUser.Email='FirstNameExe.LastNameExe@zeemail.com';
        executiveUser.Username='FirstNameSales.LastNameSales@zeemail.com.exe';
        executiveUser.ProfileId=[Select id from Profile where Name='System Administrator' limit 1].Id;
        executiveUser.UserRoleId=[Select id from UserRole where name like '%Executive%' limit 1].Id;
        executiveUser.Alias='ExeU';
        executiveUser.TimeZoneSidKey='America/Los_Angeles';
        executiveUser.LocaleSidKey='en_US';
        executiveUser.EmailEncodingKey='UTF-8';
        executiveUser.LanguageLocaleKey='en_US';
        userList.add(executiveUser);
        
        User marketingUser = new User();
        marketingUser.FirstName='FirstNameMark';
        marketingUser.LastName='LastNameMark';
        marketingUser.Email='FirstNameMark.LastNameMark@zeemail.com';
        marketingUser.Username='FirstNameSales.LastNameSales@zeemail.com.mark';
        marketingUser.ProfileId=[Select id from Profile where Name like '%Marketing%' limit 1].Id;
        marketingUser.UserRoleId=[Select id from UserRole where name like '%Marketing%' limit 1].Id;
        marketingUser.Alias='MarkU';
        marketingUser.TimeZoneSidKey='America/Los_Angeles';
        marketingUser.LocaleSidKey='en_US';
        marketingUser.EmailEncodingKey='UTF-8';
        marketingUser.LanguageLocaleKey='en_US';
        userList.add(marketingUser);
        
        User financeUser = new User();
        financeUser.FirstName='FirstNameSales';
        financeUser.LastName='LastNameSales';
        financeUser.Email='FirstNameSales.LastNameSales@zeemail.com';
        financeUser.Username='FirstNameSales.LastNameSales@zeemail.com.finance';
        financeUser.ProfileId=[Select id from Profile where name like '%Sales%' limit 1].Id;
        financeUser.UserRoleId=[Select id from UserRole where name like '%Finance%' limit 1].Id;
        financeUser.Alias='FinU';
        financeUser.TimeZoneSidKey='America/Los_Angeles';
        financeUser.LocaleSidKey='en_US';
        financeUser.EmailEncodingKey='UTF-8';
        financeUser.LanguageLocaleKey='en_US';
        userList.add(financeUser);
        
        User custSuccessUser = new User();
        custSuccessUser.FirstName='FirstNameCust';
        custSuccessUser.LastName='LastNameCust';
        custSuccessUser.Email='FirstNameCust.LastNameCust@zeemail.com';
        custSuccessUser.Username='FirstNameSales.LastNameSales@zeemail.com.customerSuccess';
        custSuccessUser.ProfileId=[Select id from Profile where name like '%Sales%' limit 1].Id;
        custSuccessUser.UserRoleId=[Select id from UserRole where name like '%CSM%' limit 1].Id;
        custSuccessUser.Alias='CusU';
        custSuccessUser.TimeZoneSidKey='America/Los_Angeles';
        custSuccessUser.LocaleSidKey='en_US';
        custSuccessUser.EmailEncodingKey='UTF-8';
        custSuccessUser.LanguageLocaleKey='en_US';
        userList.add(custSuccessUser);
        
        User delegatedAdminUser = new User();
        delegatedAdminUser.FirstName='FirstNameDelAdmin';
        delegatedAdminUser.LastName='LastNameDelAdmin';
        delegatedAdminUser.Email='FirstNameDelAdmin.LastNameDelAdmin@zeemail.com';
        delegatedAdminUser.Username='FirstNameSales.LastNameSales@zeemail.com.delAdmin';
        delegatedAdminUser.ProfileId=[Select id from Profile where name like '%Sales%' limit 1].Id;
        delegatedAdminUser.UserRoleId=[Select id from UserRole where name like '%Delegated Admin%' limit 1].Id;
        delegatedAdminUser.Alias='DelU';
        delegatedAdminUser.TimeZoneSidKey='America/Los_Angeles';
        delegatedAdminUser.LocaleSidKey='en_US';
        delegatedAdminUser.EmailEncodingKey='UTF-8';
        delegatedAdminUser.LanguageLocaleKey='en_US';
        userList.add(delegatedAdminUser);
        
        if (userList!= null && userList.size()>0)
        {
            insert userList;
        }
        test.stopTest();
    }
    
    @isTest
    private static void updateAssignedLeadsOnUserTest(){
        test.startTest();
            Map<Id, Integer> usIdMap = new Map<Id, Integer>();
            usIdMap.put(userinfo.getUserId(), 1);
            updateAssignedLeadsOnUser.updateCurrentAssignedLeadOnUser(usIdMap);
        test.stopTest();
    }
}