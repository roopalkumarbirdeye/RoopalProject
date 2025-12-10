/**
Test class for Email message Trigger Handler
**/
@isTest
Public Class EmailMessageTriggerhandler_Test
{

    @testSetup 
    static void setup(){
        
		List<User> users = [Select Id, Name, UserRoleId from User where Id=:UserInfo.getUserId()];
      	List<UserRole> roles = [Select Id, Name from UserRole where Name like '%TechSupport%'];
        users[0].UserRoleId = roles[0].Id;
        update Users;
	}
    
    public static testmethod void testmethod1()
    {
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        Id prospectRT = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c=UserInfo.getUserId()));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c=prospectRT));
        insert customSet;
        Id defaultOwner = Account_SDR_Assignment__c.getInstance('DefaultOwner').Value__c; 
        Account acc= new Account(name='test2',Type='Prospect',Account_Status__c='Active',Onboard_Status__c='Pending',Onboard_Scheduled_For__c=Datetime.now().adddays(-31),accountnumber='21132132',Engagement_Status__c='New',Recordtypeid = prospectRT,ownerid=defaultOwner);
        insert acc;
        //Create a contact
        Contact con = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert con;
        /*contact con = new contact(lastname='abc',email='test@test.com', accountId=acc.Id);
        insert con;*/
        
        case c= new case(subject='Test',origin='Dashboard',contactid=con.id,auto_response__c=true);
        insert c;
        
        c = [Select id,subject,casenumber,origin,contactid,auto_response__c from case where id=: c.id];
        
        emailmessage em1 = new emailmessage(subject='Case Created #'+c.casenumber,parentid=c.id,htmlbody='test',Incoming=true,toaddress='test@test.com');
        insert em1;
        
        emailmessage em2 = new emailmessage(subject='Case Created #00324930',parentid=c.id,htmlbody='test',Incoming=false,toaddress='test@test.com');
        insert em2;
    }

    @isTest
    static void testUpdateLastActivityDateTime(){
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        test.startTest();
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        insert c;
        emailmessage em = new emailmessage();
        em.Subject = 'Activity in Case';
        em.Parentid = c.id;
        em.Htmlbody = 'Last Activity Date/Time in Case';
        insert em;
        List<Case> parentCase = [Select Id, Last_Activity_Date_Time__c from case where Id =:c.Id];
        test.stopTest();
        //System.assertEquals(System.today(), parentCase[0].Last_Activity_Date_Time__c.date());
    }
    
    @isTest
    static void testUpdateCaseStatusToInSupport(){
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
    	test.startTest();
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'Awaiting Customer';
        insert c;
        emailmessage em = new emailmessage();
        em.Subject = 'Activity in Case';
        em.Parentid = c.id;
        em.Incoming = true;
        em.FromAddress = 'test@test.com';
        em.Htmlbody = 'Last Activity Date/Time in Case';
        insert em;
        List<Case> parentCase = [Select Id, Status from case where Id =:c.Id];
        test.stopTest();
        System.assertEquals('In Support', parentCase[0].Status);
       
    }
    
    @isTest
    static void testUpdateCaseStatusToReopen(){
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
    	test.startTest();
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'Closed';
        insert c;
        emailmessage em = new emailmessage();
        em.Subject = 'Activity in Case';
        em.Parentid = c.id;
        em.Incoming = true;
        em.FromAddress = 'test@test.com';
        em.Htmlbody = 'Last Activity Date/Time in Case';
        insert em;
        update em;
        List<Case> parentCase = [Select Id, Status from case where Id =:c.Id];
        test.stopTest();
    //    System.assertEquals('Reopen', parentCase[0].Status);
    }
    
    @isTest
    static void testUpdateCaseStatusAndCategory() {
        String contentQueue = 'content@company.com';
        String reviewsQueue = 'reviews@company.com';
        String listingsQueue = 'listings@company.com';
        
        Case case1 = new Case(Status='New', Subject='Case 1', Origin = 'Email');
        Case case2 = new Case(Status='New', Subject='Case 2', Origin = 'Email');
        Case case3 = new Case(Status='New', Subject='Case 3', Origin = 'Email');
        insert new List<Case>{ case1, case2, case3 };

        // Create test EmailMessages
        EmailMessage email1 = new EmailMessage(ParentId = case1.Id,ToAddress = contentQueue,Incoming = true,Subject = 'Content Queue Email');
        EmailMessage email2 = new EmailMessage(ParentId = case2.Id,ToAddress = reviewsQueue,Incoming = true,Subject = 'Reviews Queue Email');
        EmailMessage email3 = new EmailMessage(ParentId = case3.Id,ToAddress = listingsQueue,Incoming = true,Subject = 'Listings Queue Email');
        insert new List<EmailMessage>{ email1, email2, email3 };

        Test.startTest();
            EmailMessageTriggerhandler.updateCaseStatusAndCategory(new List<EmailMessage>{ email1, email2, email3 });
        Test.stopTest();
    }
}