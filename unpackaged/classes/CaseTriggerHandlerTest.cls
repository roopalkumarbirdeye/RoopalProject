@isTest(seeAllData = false)
private class CaseTriggerHandlerTest{
    
    @testSetup
    static void setupdata(){
        
        List<Detractor_Survey_Config__mdt> dscList = CaseTriggerHandler.getDSCSetting();
        
        Case_checkin_config__c ccc = new Case_checkin_config__c();
        ccc.Name = 'Closed Case check-in';
        ccc.Api_url__c = 'https://api.birdeye.com/resources/v1/customer/checkin';
        ccc.Api_key__c = '';
        ccc.BusinessId__c = '150041257014140';
        ccc.Case_CheckIn__c = true;
        ccc.Review_email_templateId__c = '447964';
        ccc.Review_sms_templateId__c = '929372';
        ccc.Sms_enabled__c = true;
        ccc.Api_timeout__c = 60000;
        //insert master config/
        List<master_config__c> mConfig= new List<master_config__c>();
        BusinessHours bh=[Select id,Name from BusinessHours where name='Support Team' LIMIT 1];
        mConfig.add(new master_config__c(Name='CaseBusinessHours',FieldValue__c=bh.id));
        mConfig.add(new master_config__c(Name='CaseBusinessHoursAUS',FieldValue__c=bh.id));
        mConfig.add(new master_config__c(Name='CustomerCheckinAPIEndpoint',FieldValue__c='http://api.demo14.birdeye.com:8080/resources/v1/customer/checkin?'));
        insert mConfig;
        List<Case_checkin_config__c> cccList = new List<Case_checkin_config__c>();
        cccList.add(ccc);
        insert cccList;
        List<NPS_Send_API__c> npsConfig= new List<NPS_Send_API__c>();
        npsConfig.add(new NPS_Send_API__c(Name='api_key=',Value__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hre') );
        npsConfig.add(new NPS_Send_API__c(Name='bid=',Value__c='154831651582152') );
        npsConfig.add(new NPS_Send_API__c(Name='endPoint',Value__c='http://api.demo14.birdeye.com:8080/resources/v1/customer/checkin?') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#SMBisEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#MMENTisEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#ChannelisEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#surveyEmailTemplateId',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#surveyId',Value__c='2574') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#surveySmsTemplateId',Value__c='68948') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#surveyEmailTemplateId',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#surveyId',Value__c='2695') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#surveySmsTemplateId',Value__c='68948') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#surveyEmailTemplateId',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#surveyId',Value__c='2732') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#surveySmsTemplateId',Value__c='13101') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardChannel#isEnabled',Value__c='True') );
        
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#SMBTag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#MMENTTag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#ChannelTag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardChannel#Tag',Value__c='OnboardingChannel') );
        npsConfig.add(new NPS_Send_API__c(Name='Autonps#Tag',Value__c='autonps') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsChannel#Tag',Value__c='autonpsChannel') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsMMENT#Tag',Value__c='autonpsMMENT') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsSMB#Tag',Value__c='autonpsSMB') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsMM#Tag',Value__c='autonpsMMENT') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsENT#Tag',Value__c='autonpsMMENT') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsCOM#Tag',Value__c='autonpsMMENT') );
        npsConfig.add(new NPS_Send_API__c(Name='Autonps#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsChannel#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsMMENT#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsSMB#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsMM#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsENT#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsCOM#isEnabled',Value__c='TRUE') );
        npsConfig.add(new NPS_Send_API__c(Name='bid#',Value__c='Test') );
        npsConfig.add(new NPS_Send_API__c(Name='endPoint#',Value__c='http://demo14.birdeye.com:8080/resources/v1/customer/checkin?') );
        npsConfig.add(new NPS_Send_API__c(Name='api_key#',Value__c='Test') );
        npsConfig.add(new NPS_Send_API__c(Name='Timeout#',Value__c='12000') );
        insert npsConfig;
        
        List<Detractor_followup_Config__c> detFollowUp = new  List<Detractor_followup_Config__c>();
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter1',Type__c='Tech Support',Industry__c='All',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter2',Max_ACV__c=3999,Industry__c='All',case_owner__c=userinfo.getuserid(),Type__c='Implementation',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter3',Min_ACV__c=4000,Type__c='Implementation',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter4',Max_ACV__c=3999,Industry__c='All',case_owner__c=userinfo.getuserid(),Type__c='Training',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter5',Min_ACV__c=4000,Type__c='Training',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter6',Max_ACV__c=3999,Industry__c='All',case_owner__c=userinfo.getuserid(),Type__c='Auto NPS',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Filter7',Min_ACV__c=4000,Type__c='Auto NPS',Send_to_Manager__c=true,Additional_Recipient__c='gaurav.bhardwaj@birdeye.com'));
        insert detFollowUp;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
         createTestUser();
         List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        // Id profileid=[select id from profile where name='Standard Support User' limit 1 ].id;
        // Id roleId =  [select id from userrole where name =  'Tech Support - Tier II Rep' limit 1 ].id;
        
        // createTestUser('test12072019.user1@test.com','test.user12072019@test.com',UserInfo.getProfileId(),UserInfo.getuserroleId(),'',true);
        // createTestUser('test11072019.user2@test.com','test.user11072019@test.com',profileid,roleId,'Customer Happiness Tech Support',true);
        
    }
  /*
    static testmethod void testJIRAmethod()
    {
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        acc.Current_Contract_End_Date__c=System.today();
        insert acc; 
        
        Account acc1 = new Account(Industry='Legal',name='test',segment__c='Small Business');
        acc1.Current_Contract_End_Date__c=System.today();
        insert acc1;
        
        Account acc2 = new Account(Industry='Legal',name='test',segment__c='Small Business');
        acc2.Current_Contract_End_Date__c=System.today();
        insert acc2;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Amit';
objContact.LastName = 'Kushawaha';
objContact.Email = 'amit.kushawaha@birdeye.com';
objContact.Phone = '8527680051';
objContact.accountid=acc.id;
insert objContact;
              Opportunity testOppty = new Opportunity(Name='Test Opportunity', AccountId=acc.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty.Type = 'Renewal';
        	testOppty.Original_Contract_Start_Date__c = System.today();
        testOppty.Auto_Renewal__c = false;
            insert testOppty;
        System.debug('testOppty>>'+testOppty.isClosed);
        System.debug('testOppty>>'+testOppty.Type);
        List<Opportunity> opps = [SELECT Id, Name, StageName, Type, isClosed FROM Opportunity WHERE AccountId = :acc.Id and isClosed = false And Type = 'Renewal' limit 1];
		System.debug('Opportunities for Account: ' + opps);
        MAP<Id, Account> accMap = new Map<Id, Account>([Select Id, Current_Contract_End_Date__c, (Select id,CloseDate,StageName,Prior_Close_Date__c,Original_Contract_Start_Date__c,Opportunity_Sales_Segment__c,Past_ACV__c,CTP_Amount__c,Cancellation_Case_Type__c From Opportunities where isClosed = false And Type = 'Renewal' limit 1) From Account Where Id =: acc.id]);
		System.debug('accMap>>'+accMap);
        Test.startTest();
        
        Opportunity testOppty1 = new Opportunity(Name='Test Opportunity1', AccountId=acc1.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty1.Type = 'Renewal';
        	testOppty1.Original_Contract_Start_Date__c = System.today();
        testOppty1.Auto_Renewal__c = false;
            insert testOppty1;
        
        Opportunity testOppty2 = new Opportunity(Name='Test Opportunity1', AccountId=acc2.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty2.Type = 'Renewal';
        	testOppty2.Original_Contract_Start_Date__c = System.today();
        testOppty2.Auto_Renewal__c = false;
            insert testOppty2;        
        
        Case c = new Case();
		c.Subject = 'Test chargeBack';
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
    //    c.modules__c='Billing Flow'; 
        c.modules__c='Past Due';
        c.accountid=acc.id;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        //c.Account_Status__c='Active';
        //c.ContactEmail='test@gmail.com';
        //c.ContactMobile=12345678;
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        c.Opportunity__c=testOppty.id;
        insert c;
        // Atleast one case comment is needed to close case.
        CaseComment caseCommentObj = new CaseComment( ParentId = c.Id, CommentBody='Test Case comment to close case.');
        insert caseCommentObj;
        
        c.Last_Comment_DateTime__c = System.now();
        update c;
        
        c.type='Bug';
        
        update c;
        
        c.type='Support';
        c.Case_Reason_dependent__c='Cancellation';
        c.modules__c='';
        update c;      
        
        acc.segment__c='Channel';
        acc.cc_rep__c=userinfo.getuserid();
        update acc;
        
        Case c1 = new Case();
        c1.contactId = objContact.id;
        c1.Case_Comment__c = 'test case 20';
        c1.type='Support';
        c1.Case_Reason_dependent__c='Billing';
        c1.modules__c='Low Value'; 
        c1.accountid=acc1.id;  
        c1.Checkin_request_sent__c=false;
        c1.NPS_Score__c=9;
        //c.Account_Status__c='Active';
        //c.ContactEmail='test@gmail.com';
        //c.ContactMobile=12345678;
        c1.Survey_Type__c='Training';
        c1.Reopen_Case_Counter__c=1;
        c1.Origin='Email';
        c1.SuppliedEmail='test@gmail.com';
        c1.Subject = 'New Test Case past due';
        insert c1;
        
        c1.type='Support';
        c1.Case_Reason_dependent__c='Cancellation';        
        update c1;
        
        Case c2 = new Case();
        c2.contactId = objContact.id;
        c2.Case_Comment__c = 'test case 20';
        c2.type='Support';
        c2.Case_Reason_dependent__c='Billing';
        c2.modules__c='Low Value'; 
        c2.accountid=acc2.id;  
        c2.Checkin_request_sent__c=false;
        c2.NPS_Score__c=9;
        //c.Account_Status__c='Active';
        //c.ContactEmail='test@gmail.com';
        //c.ContactMobile=12345678;
        c2.Survey_Type__c='Training';
        c2.Reopen_Case_Counter__c=1;
        c2.Origin='Email';
        c2.SuppliedEmail='test@gmail.com';
        c2.Subject = 'New Test Case eom dnr';
        insert c2;
        
        c2.type='Support';
        c2.Case_Reason_dependent__c='Cancellation';        
        update c2;
        Test.Stoptest();
        //JCFS.JiraTriggerTestHelper.testAfterUpdate('Case');
    }
    */
    static testmethod void testJIRAmethod2()
    {
        
        Account acc3 = new Account(Industry='Legal',name='test',segment__c='Small Business');
        acc3.Current_Contract_End_Date__c=System.today();
        insert acc3;
        
        Account acc4 = new Account(Industry='Legal',name='test',segment__c='Small Business');
        acc4.Current_Contract_End_Date__c=System.today();
        insert acc4;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc3).get(0);
        insert objContact;
        Test.startTest();
        Opportunity testOppty3 = new Opportunity(Name='Test Opportunity1', AccountId=acc3.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty3.Type = 'Renewal';
        testOppty3.Auto_Renewal__c = false;
        	testOppty3.Original_Contract_Start_Date__c = System.today();
            insert testOppty3;
        
        Opportunity testOppty4 = new Opportunity(Name='Test Opportunity1', AccountId=acc4.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty4.Type = 'Renewal';
        	testOppty4.Original_Contract_Start_Date__c = System.today();
        	testOppty4.Previous_MRR__c = 100;
        	testOppty4.Term__c = '1';
        testOppty4.Auto_Renewal__c = false;
            insert testOppty4;
        
        
        
        
        Case c3 = new Case();
        c3.contactId = objContact.id;
        c3.Case_Comment__c = 'test case 20';
        c3.type='Support';
        c3.Case_Reason_dependent__c='Billing';
        c3.modules__c='Low Value'; 
        c3.accountid=acc3.id;  
        c3.Checkin_request_sent__c=false;
        c3.NPS_Score__c=9;
        c3.Survey_Type__c='Training';
        c3.Reopen_Case_Counter__c=1;
        c3.Origin='Email';
        c3.SuppliedEmail='test@gmail.com';
        c3.Subject = 'New Test Case';
        insert c3;
        
        c3.type='Support';
        c3.Case_Reason_dependent__c='Cancellation';        
        update c3;
        
        Case c4 = new Case();
		c4.Subject = 'Test case';
        c4.contactId = objContact.id;
        c4.Case_Comment__c = 'test';
        c4.type='support';
        c4.Case_Reason_dependent__c='Billing';
        c4.modules__c='Past Due';
        c4.accountid=acc4.id;
        c4.Checkin_request_sent__c=false;
        c4.NPS_Score__c=9;
        c4.Survey_Type__c='Training';
        c4.Reopen_Case_Counter__c=1;
        c4.Origin='Email';
        c4.SuppliedEmail='test@gmail.com';
        c4.Opportunity__c=testOppty4.id;
        c4.Status='New';
        insert c4;
        c4.type='Support';
        c4.Case_Reason_dependent__c='Cancellation';
        c4.modules__c='';
        c4.Status='Closed Saved';
        c4.Retention_Category__c = 'Dedicated CSM';
        update c4; 
        
        Test.Stoptest();
        //JCFS.JiraTriggerTestHelper.testAfterUpdate('Case');
    }
    
    
    static testMethod void testWithExistingContact(){
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        Integration_Detail__c  objID = new Integration_Detail__c(account__c=acc.id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-8),refreshdate__c=datetime.now().adddays(-8),name='D1233');
        insert obJID;
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
   //     c.modules__c='Billing Flow';
   		c.modules__c='Past Due';
        c.Integration_detail__c=objID.id;
        c.accountid=acc.id;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        c.Auto_Assignment__c=true;
        c.SendNPSSurvey__c='Failed';
        list<case> caseList=new list<case>();
        caselist.add(c);
        Test.startTest();
        insert caselist;
        c.Last_Comment_DateTime__c = System.now();
        update c;
        
        Id invalidQueueId=[Select id from Group where  name='Invalid Queue'].id;
        c.ownerid=invalidQueueId;
        update c;
        
        c.type='Bug';
        update c;
        
        c.status = 'Closed';
        c.Reason = '2-week Checkin'; 
        update c;
        Test.StopTest();     
        
    }
    
    static testMethod void testWithExistingContact2(){
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        Integration_Detail__c  objID = new Integration_Detail__c(account__c=acc.id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-8),refreshdate__c=datetime.now().adddays(-8),name='D1233');
        insert obJID;
        
        Test.startTest();
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
   //     c.modules__c='Billing Flow';
   		c.modules__c='Past Due';
        c.Integration_detail__c=objID.id;
        c.accountid=acc.id;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        c.Auto_Assignment__c=true;
        c.SendNPSSurvey__c='Failed';
        list<case> caseList=new list<case>();
        caselist.add(c);
        
        Case c1 = new Case();
        c1.contactId = objContact.id;
        c1.Case_Comment__c = 'test';
        c1.SendNPSSurvey__c='test';
        c1.type='support';
        c1.Case_Reason_dependent__c='Billing';
  //      c1.modules__c='Billing Flow';
  		c.modules__c='Past Due';
        c1.Integration_detail__c=objID.id;
        c1.accountid=acc.id;
        c1.Checkin_request_sent__c=false;
        c1.NPS_Score__c=2;
        c1.Survey_Type__c='Training';
        c1.Reopen_Case_Counter__c=1;
        c1.Origin='Email';
        c1.SuppliedEmail='test@gmail.com';
        
        map<id,case> caseMap= new map<id,case>();
        caseMap.put(c1.id,c1);
        insert caselist;
        
        CaseTriggerHandler.onUpdatesendSurvey(caseList,caseMap);
        CaseTriggerHandler.wrapperClass wrap=CaseTriggerHandler.getCase(c.id);
        
        Test.StopTest();
    }
    
    static testMethod void testWithExistingContact3(){
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        Integration_Detail__c  objID = new Integration_Detail__c(account__c=acc.id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-8),refreshdate__c=datetime.now().adddays(-8),name='D1233');
        insert obJID;
        
        Test.startTest();
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
  //      c.modules__c='Billing Flow';
  		c.modules__c='Past Due';
        c.Integration_detail__c=objID.id;
        c.accountid=acc.id;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        c.Auto_Assignment__c=true;
        c.SendNPSSurvey__c='Failed';
        list<case> caseList=new list<case>();
        caselist.add(c);
        
        insert caselist;
        
        CaseTriggerHandler.closedCaseCheckInAction(new String[]{c.Id});
        CaseTriggerHandler.ReCalculateNextScheduleDate(caselist);
        BusinessHours bh=[Select TimeZoneSidKey,SundayStartTime, MondayStartTime, TuesdayStartTime,WednesdayStartTime, ThursdayStartTime, FridayStartTime,SaturdayStartTime, SundayEndTime, MondayEndTime,TuesdayEndTime,WednesdayEndTime, ThursdayEndTime, FridayEndTime,SaturdayEndTime From BusinessHours where name='Support Team' LIMIT 1];
        CaseTriggerHandler.CalculateNextBusinessDay(bh,'test');
        // Atleast one case comment is needed to close case.
        CaseComment caseCommentObj = new CaseComment( ParentId = c.Id, CommentBody='Test Case comment to close case.');
        insert caseCommentObj;
        
        Test.StopTest();
    }
    
    static testMethod void testWithExistingContact4(){
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        Integration_Detail__c  objID = new Integration_Detail__c(account__c=acc.id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-8),refreshdate__c=datetime.now().adddays(-8),name='D1233');
        insert obJID;
        
        Case cas = new Case();
        cas.contactId = objContact.id;
        cas.Case_Comment__c = 'test';
        cas.type='Support';
        cas.Case_Reason_dependent__c='Onboard';
        cas.modules__c='New Onboard';
        cas.Integration_detail__c=objID.id;
        cas.accountid=acc.id;
        cas.Checkin_request_sent__c=false;
        cas.NPS_Score__c=9;
        cas.Survey_Type__c='Training';
        cas.Reopen_Case_Counter__c=1;
        cas.Origin='Email';
        cas.SuppliedEmail='test@gmail.com';
        Test.startTest();
        insert cas;
           
        cas.status = 'Closed';
        cas.Reason = '2-week3 Checkin';
        update cas;
        
        cas.NPS_Score__c = 10;
        update cas; 
        
        Case_checkin_config__c cc = [select businessid__c from Case_checkin_config__c where name = 'Closed Case check-in' limit 1 ];
        cc.businessid__c = cc.businessid__c + '1';
        update cc;
        
        CaseTriggerHandler.closedCaseCheckInAction(new String[]{cc.Id});
        Test.StopTest();
    }
    
    @isTest 
    static void testNpsEmailSMS(){
        
        List<Account> lstacc=new List<Account>();
        Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc);
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'Om.shankar@mailinator.com'; 
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=lstacc.get(0).id;
objContact.FirstName = 'Test';
objContact.LastName = 'Nps';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        List<Case> lstcase=new List<Case>();     
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Onboard';
        c.modules__c='New Onboard';
        c.SendNPSSurvey__c='Onboard';
        c.origin='Email';
        c.subject='test';
        c.accountid=lstacc.get(0).id;
        lstcase.add(c);
        
        Case ca = new Case();
        ca.contactId = objContact.id;
        ca.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca.type='support';
        ca.Case_Reason_dependent__c='Onboard';
        ca.modules__c='New Onboard';
        ca.SendNPSSurvey__c='Onboard';
        ca.origin='Email';
        ca.subject='test';
        ca.accountid=lstacc.get(1).id;
        lstcase.add(ca);
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='New Onboard';
        ca2.SendNPSSurvey__c='Onboard';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(2).id;
        lstcase.add(ca2);
        
        insert lstcase;
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
        
        
        
        /*CaseTriggerHandler.sendSurveyNPS(lastcsId);*/
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(1).Id});
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(2).Id});
        
        Test.StopTest();
        
        
        
    }
    
    
    static testMethod void testsetCCRepOnPartner(){
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Channel',Onboard_Status__c='Pending',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=111);
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'Om.shankar@mailinator.com'; 
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Test';
objContact.LastName = 'Test2';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Onboard';
        c.modules__c='New Onboard';
        c.Origin='Email';
        c.Priority='Medium';
        c.Status='New';
        
        c.subject='New Partner Onboard';
        c.accountid=acc.id;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.StartTest();
        insert c;
        
        c.NPS_Score__c=6;
        c.Survey_Type__c='Implementation';
        update c;
        
        c.NPS_Score__c=5;
        c.Survey_Type__c='Tech Support';
        update c;
        Test.StopTest();
    }
    
    static testMethod void reopenCaseAndSendEmail(){
        
        Account acc = new Account(Industry='Legal',name='testtt',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=102);
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Amit';
objContact.LastName = 'Kushawaha';
objContact.Email = 'amit.kushawaha@test.com';
objContact.phone = '8527680051';
insert objContact;*/
        
        Case c = new Case();
        c.contactId = objContact.id;       
        c.type='support';
        c.Case_Reason_dependent__c='Question';
        c.modules__c='Aggregation';
        c.subject='Case Created #'; 
        c.NPS_Score__c=1;
        c.accountid=acc.id;
        c.origin='Email';
        
        insert c;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.startTest();
        Case caseObj=[Select id,status,NPS_Score__c,Checkin_request_sent__c,Survey_Type__c,contactemail,Account_Status__c,ContactId,contactphone,Reopen_Case_Counter__c FROM CASE where account.name='testtt' LIMIT 1];
        System.debug('cas id is'+caseObj);
        caseObj.Checkin_request_sent__c=false;
        caseObj.NPS_Score__c=9;
        caseObj.Survey_Type__c='Training';
        caseObj.status='closed';
        System.debug('before case update'+caseObj);
        
        update caseObj;
        Set<Id> cntid=new Set<id>();
        List<Id> lstcas=new list<Id>();
        lstcas.add(caseObj.Id);
        cntid.add(objContact.Id);
        CaseTriggerHandler.sendReferral(cntid);
        CaseTriggerHandler.checkInAsync(lstcas);
        Test.stopTest();        
        
    }
    
    
    static testMethod void EmailToOwnerManagerAutoNPS(){
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=102,Customer_Segment__c= 'Small Business');
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
    objContact.Phone = '987654321';        
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Amit';
objContact.LastName = 'Kushawaha';
objContact.Email = 'amit.kushawaha@test.com';
objContact.Phone = '8527680051';
insert objContact;*/
        
        NPS_Survey_Request__c npsObj=new NPS_Survey_Request__c();
        npsObj.Account__c=acc.id;
        npsObj.Contact__c=objContact.id;
        npsObj.Survey_Frequency__c='Three';
        insert npsObj;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.startTest();
        NPS_Survey_Request__c ObjNps=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1  ];
        
        system.debug('NPS_Survey_Request__c ---'+ObjNps);
        
        ObjNps.NPS_Score__c=5;
        ObjNps.Survey_Received_Date_Time__c=system.now();
        update ObjNps;
        Database.executeBatch(new Batch_QBRSendSurvey(new List<NPS_Survey_Request__c>{ObjNps},'Autonps'));
        Database.executeBatch(new Batch_QBRSendSurvey(new List<NPS_Survey_Request__c>{ObjNps},'test'));
        acc.Customer_Segment__c = 'Mid Market';
        update acc;
        Database.executeBatch(new Batch_QBRSendSurvey(new List<NPS_Survey_Request__c>{ObjNps},'Autonps'));
        acc.Customer_Segment__c = 'Commercial';
        update acc;
        Database.executeBatch(new Batch_QBRSendSurvey(new List<NPS_Survey_Request__c>{ObjNps},'Autonps'));
        acc.Customer_Segment__c = 'Enterprise';
        update acc;
        Database.executeBatch(new Batch_QBRSendSurvey(new List<NPS_Survey_Request__c>{ObjNps},'Autonps'));
        acc.Customer_Segment__c = 'Channel';
        update acc;
        Database.executeBatch(new Batch_QBRSendSurvey(new List<NPS_Survey_Request__c>{ObjNps},'Autonps'));


        Test.stopTest();        
        
    }
    
    static testMethod void testnotifyCCRep(){
        
        Account acc = new Account(Industry='Advertising / Media / Agency',name='test123',segment__c='Channel',Onboard_Status__c='Pending',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=111,CC_Rep__c=userinfo.getuserId());
        insert acc;
        Opportunity testOppty1 = new Opportunity(Name='Test Opportunity1', AccountId=acc.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty1.Type = 'Renewal';
        	testOppty1.Original_Contract_Start_Date__c = System.today();
        testOppty1.Auto_Renewal__c = false;
            insert testOppty1;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Test';
objContact.LastName = 'Test2';
objContact.Email = 'Om.shankar12@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='Support';
        c.Case_Reason_dependent__c='Cancellation';
    //    c.modules__c='Debook';
        c.modules__c='Past Due';
        c.Origin='Email';
        c.Priority='Medium';
        c.Status='New';
        
        c.subject='New Cancellation  request';
        c.accountid=acc.id;
        Test.StartTest();
        insert c;
        
        Test.StopTest();
    }
    
    
    static testMethod void TestassignCaseToActiveUserIfReopened(){
        
        Account acc = new Account(Industry='Advertising / Media / Agency',name='test123',segment__c='Channel',Onboard_Status__c='Pending',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=111,CC_Rep__c=userinfo.getuserId());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.FirstName = 'Test';
objContact.LastName = 'Test2';
objContact.Email = 'Om.shankar12@mailinator.com';
objContact.Phone = '(469) 664-3650';
objContact.accountid=acc.id;
insert objContact;*/
        
        
        
        User  lstUser=[SELECT Id,Isactive,email,Username,Department FROM USER WHERE  LastName='LastName' LIMIT 1];
        system.debug(lstUser);
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'Reopen case and check whetther it is assigning to right queue ';
        c.type='Support';
        c.Case_Reason_dependent__c='Question';
        c.modules__c='Account';
        c.Origin='Email';
        c.Priority='Medium';
        c.Status='Closed';
        c.ownerid= lstUser.id;
        c.subject='New Reopen of case in test class';
        c.accountid=acc.id;
        //c.Customer_Effort_Score__c=10;
        c.nps_score__c = 1;
        Test.StartTest();
        insert c;
        c.nps_score__c = 2;
        //c.Customer_Effort_Score__c=20;
        update c;
        
        Case caseObj=[SELECT id,Status,modules__c,Case_Reason_dependent__c from Case Where  modules__c='Account' AND Case_Reason_dependent__c='Question' ];
        caseObj.status='Closed';
        update caseObj;
        updateTestUser(lstUser.id,true);
        Case caseObj1=[SELECT id,Status,modules__c,Case_Reason_dependent__c from Case Where  modules__c='Account' AND Case_Reason_dependent__c='Question' ];
        caseObj1.status='Reopen';
        update caseObj1;
        Test.StopTest();
    }
    
    static testMethod void TestNPSaverage(){
        
        Account acc = new Account(Industry='Advertising / Media / Agency',name='test123',segment__c='Channel',Onboard_Status__c='Pending',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=111,CC_Rep__c=userinfo.getuserId());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        User  lstUser=[SELECT Id,Isactive,email,Username,Department FROM USER WHERE  LastName='LastName' LIMIT 1];
        system.debug(lstUser);
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'Reopen case and check whetther it is assigning to right queue ';
        c.type='Support';
        c.Case_Reason_dependent__c='Question';
        c.modules__c='Detractor';
        c.Origin='Email';
        c.Priority='Medium';
        c.Status='Closed';
        c.ownerid= lstUser.id;
        c.subject='New Reopen of case in test class';
        c.accountid=acc.id;
        //c.Customer_Effort_Score__c=10;
        c.nps_score__c = 1;
        Test.StartTest();
        insert c;
        c.nps_score__c = 2;
        //c.Customer_Effort_Score__c=20;
        update c;
        
        Case caseObj=[SELECT id,Status,modules__c,Case_Reason_dependent__c from Case Where  modules__c='Detractor' AND Case_Reason_dependent__c='Question' ];
        caseObj.status='Closed';
        update caseObj;
        updateTestUser(lstUser.id,true);
        Case caseObj1=[SELECT id,Status,modules__c,Case_Reason_dependent__c from Case Where  modules__c='Detractor' AND Case_Reason_dependent__c='Question' ];
        caseObj1.status='Reopen';
        update caseObj1;
        Test.StopTest();
    }
    
    private static Group[] createGroups() {
        Group[] groups = new Group[]{};
            Group gCase = new Group(
                Name = 'Case Test Queue',
                DeveloperName = 'CSM_India',
                Type = 'Queue'
            );
        groups.add(gCase);
        insert groups;
        
        // Avoid mixed DML operation error
        System.runAs(new User(Id = Userinfo.getUserId())) {
            QueueSobject[] qsos = new QueueSobject[]{};
                QueueSobject qCase = new QueueSobject(
                    QueueId = gCase.Id,
                    SObjectType = 'Case'
                );
            qsos.add(qCase);
            
            insert qsos;
        }
        
        return groups;
    }
    @future
    private static void createTestUser() {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;
        
        User u = new User(
            Username = uniqueName + '@test' + orgId + '.org',
            Email = uniqueName + '@test' + orgId + '.org',
            LastName = 'LastName',
            FirstName = 'FirstName',
            Alias = uniqueName.substring(18, 23),
            ProfileId = UserInfo.getProfileId(),
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/Los_Angeles',
            Country = 'US',
            Title = 'Territory Manager'
        );
        
        insert u;
        
    }
    @future
    private static void updateTestUser(Id userObjId,Boolean isDeactivate){
        if(isDeactivate){
            user userObj=[SELECT Id,Isactive,email,Username,Department FROM USER WHERE  id=:userObjId LIMIT 1];
            userObj.Isactive=false;
            userObj.Department='Customer Happiness Partner';
            update userObj;
            
        }
    }
    static testmethod void AwaitingNotifications(){
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'test@test.com';
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Om';
objContact.LastName = 'Shankar';
objContact.Email = 'om.shankar@test.com';
objContact.Phone = '9212345678';
objContact.accountid=acc.id;
insert objContact;*/
        
        
        Case c = new Case();
        
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
  //      c.modules__c='Billing Flow'; 
  		c.modules__c='Past Due';
        c.accountid=acc.id;
        c.Status = 'New';
        
        insert c;
        Test.startTest();
        Case cObj=[SELECT id,status  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Status='Awaiting Customer';
            update cObj;
        }
        cObj=[SELECT id,status,Case_Strike__c  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Case_Strike__c='Second Email Alert';
            update cObj;
        }
        cObj=[SELECT id,status,Case_Strike__c  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Case_Strike__c='Third Email Alert';
            update cObj;
        }
        cObj=[SELECT id,status,Case_Strike__c  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Case_Strike__c='Final Email Alert';
            update cObj;
        }
        Test.stopTest();
    }
    
    static testmethod void AwaitingNotifications1(){
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'test@test.com';
        insert objContact;
        
        Case c = new Case();
        
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
  //      c.modules__c='Billing Flow'; 
  		c.modules__c='Past Due';
        c.accountid=acc.id;
        c.Status = 'Closed';
        c.Reason_c__c = 'Closed After 3 Strikes';
        
        insert c;
        Test.startTest();
        Case cObj=[SELECT id,status  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Status='Awaiting Customer';
            update cObj;
        }
        cObj=[SELECT id,status,Case_Strike__c  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Case_Strike__c='Second Email Alert';
            update cObj;
        }
        cObj=[SELECT id,status,Case_Strike__c  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Case_Strike__c='Third Email Alert';
            update cObj;
        }
        cObj=[SELECT id,status,Case_Strike__c  FROM Case LIMIT 1];
        if(cObj!=null){
            cObj.Case_Strike__c='Final Email Alert';
            update cObj;
        }
        Test.stopTest();
    }
    
    static testmethod void validForTCSMTest(){
        Case nCase = new Case();
        Test.startTest();
        nCase.Type = 'Support';
        nCase.Case_Reason_dependent__c = 'Task';
        CaseTriggerHandler.validForTCSM(nCase);     
        Test.stopTest();
    }
    
    static testmethod void validForReviewResponseTest(){
        Case nCase = new Case();
        Test.startTest();
        nCase.Modules__c = 'Review Response';
        nCase.Subject = 'Test Subject for Test';
        nCase.Origin = 'Web';
        Boolean isValid = CaseTriggerHandler.validForReviewResponse(nCase); 
        system.assertEquals(isValid, false);
        Test.stopTest();
    }
    
    static testmethod void validForReviewResponseTestForSubject(){
        Case nCase = new Case();
        Test.startTest();
        nCase.Subject = 'Test Subject Review Response for Test';
        nCase.Modules__c = 'Test';
        nCase.Origin = 'Web';
        Boolean isValid = CaseTriggerHandler.validForReviewResponse(nCase);
        system.assertEquals(isValid, false);
        Test.stopTest();
    }
    
    static testmethod void validForReviewResponseTestForDashboard()
    {
        Case nCase = new Case();
        Test.startTest();
        nCase.Modules__c = 'Review Response';
        nCase.Subject = 'Test Subject for Test';
        nCase.Origin = 'Dashboard';
        Boolean isValid = CaseTriggerHandler.validForReviewResponse(nCase); 
        system.assertEquals(isValid, true);
        Test.stopTest();
    }
    
    static testMethod void testOnboardCaseTest(){
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Channel',Onboard_Status__c='Pending',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),MRR__c=111);
        insert acc;
        
        Group testGroup = new Group(Name='test group', Type='Queue');
        insert testGroup;
        System.runAs(new User(Id=UserInfo.getUserId()))
        {
            QueuesObject testQueue = new QueueSObject(QueueID = testGroup.id, SObjectType = 'Case');
            insert testQueue;
        }
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
objContact.FirstName = 'Test';
objContact.LastName = 'Test2';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Onboard';
        c.modules__c='New Onboard';
        c.Origin='Email';
        c.Priority='Medium';
        c.Status='New';      
        c.subject='New Partner Onboard';
        c.Auto_Assignment__c = true;
        c.accountid=acc.id;
        c.ownerId = testGroup.Id;
        Test.StartTest();
        insert c;
        Test.StopTest();
    }
    
    @isTest 
    static void testNpsEmailSMSQBR(){
        
        List<Account> lstacc=new List<Account>();
        //Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc);
        //Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc1);
        Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=lstacc.get(0).id;
objContact.FirstName = 'Test';
objContact.LastName = 'Nps';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        
        List<Case> lstcase=new List<Case>();
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='QBR - Yes';
        ca2.SendNPSSurvey__c='Autonps';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(0).id;
        lstcase.add(ca2);
        insert lstcase;       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        Test.StopTest();
        
    }
    
    @isTest 
    static void testNpsEmailSMSQBRChannel(){
        
        List<Account> lstacc=new List<Account>();
        Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc);
        //Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc1);
        //Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=lstacc.get(0).id;
objContact.FirstName = 'Test';
objContact.LastName = 'Nps';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        
        List<Case> lstcase=new List<Case>();
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='QBR - Yes';
        ca2.SendNPSSurvey__c='Autonps';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(0).id;
        lstcase.add(ca2);
        insert lstcase;       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        Test.StopTest();
        
    }
    
    @isTest 
    static void testNpsEmailSMSQBRSMB(){
        
        List<Account> lstacc=new List<Account>();
        //Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc);
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        //Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=lstacc.get(0).id;
objContact.FirstName = 'Test';
objContact.LastName = 'Nps';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        List<Case> lstcase=new List<Case>();     
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='QBR - Yes';
        ca2.SendNPSSurvey__c='Autonps';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(0).id;
        lstcase.add(ca2);
        insert lstcase;       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        Test.StopTest();
        
    }
    
    @isTest 
    static void testNpsEmailSMSQBRSMBError(){
        
        List<Account> lstacc=new List<Account>();
        //Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc);
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        //Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=lstacc.get(0).id;
objContact.FirstName = 'Test';
objContact.LastName = 'Nps';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        List<Case> lstcase=new List<Case>();     
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='QBR - Yes';
        ca2.SendNPSSurvey__c='Autonps';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(0).id;
        lstcase.add(ca2);
        insert lstcase;       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS(404));
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        Test.StopTest();
        
    }
    
    @isTest 
    static void testNpsEmailChurn(){
        
        List<Account> lstacc=new List<Account>();
        Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
        
        List<Case> lstcase=new List<Case>();
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='QBR - Yes';
        ca2.SendNPSSurvey__c='Churn';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(0).id;
        lstcase.add(ca2);
        insert lstcase;       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        Test.StopTest();
        
    }
    
    @isTest 
    static void testNotifyCancelCase(){
        
        List<Account> lstacc=new List<Account>();
        //Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc);
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        //Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Mid Market',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        //lstacc.add(acc2);
        insert lstacc;
        
        Opportunity testOppty1 = new Opportunity(Name='Test Opportunity1', AccountId=acc1.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty1.Type = 'Renewal';
        	testOppty1.Original_Contract_Start_Date__c = System.today();
        testOppty1.Auto_Renewal__c = false;
            insert testOppty1;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=lstacc.get(0).id;
objContact.FirstName = 'Test';
objContact.LastName = 'Nps';
objContact.Email = 'Om.shankar@mailinator.com';
objContact.Phone = '(469) 664-3650';
insert objContact;*/
        List<Case> lstcase=new List<Case>();     
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing cancel case closure';
        ca2.type='support';
   //     ca2.modules__c='Debook';  
   		ca2.modules__c='Past Due';      
        ca2.origin='Dashboard';
        ca2.subject='test';
        ca2.Case_Reason_dependent__c = 'Cancellation';
        ca2.accountid=lstacc.get(0).id;
        ca2.ownerId = System.label.Retention_Team_QueueId;
        ca2.Refund_chargeback_request_amount__c = 10;

        lstcase.add(ca2);
        
        insert lstcase;       
        
        Test.StartTest();        
        CaseTriggerHandler.notifyCancelRecords(lstcase, new MAP<Id,Id>{lstcase[0].Id=>System.label.Retention_Team_QueueId}, null);
        system.enqueueJob(new Queueable_Case(lstcase));
        Test.StopTest();
        
    }
    @isTest 
    static void testToUpdateResolvedDateTime(){
         List<Account> lstacc=new List<Account>();
      
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
       
        insert lstacc;
        Opportunity testOppty1 = new Opportunity(Name='Test Opportunity1', AccountId=acc1.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty1.Type = 'Renewal';
        	testOppty1.Original_Contract_Start_Date__c = System.today();
        testOppty1.Auto_Renewal__c = false;
            insert testOppty1;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
       
        List<Case> lstcase=new List<Case>();     
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing cancel case closure';
        ca2.type='support';
   //     ca2.modules__c='Debook'; 
        ca2.modules__c='Past Due'; 
        ca2.origin='Dashboard';
        ca2.subject='test';
        ca2.Case_Reason_dependent__c = 'Cancellation';
        ca2.accountid=lstacc.get(0).id;
        ca2.ownerId = System.label.Retention_Team_QueueId;
        lstcase.add(ca2);
        
        insert lstcase; 
        ca2.Status = 'Resolved';
        update ca2;
        
    }
      @isTest 
    static void testUpdateQBRDate(){
         List<Account> lstacc=new List<Account>();
      
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        insert lstacc;
        
        Test.startTest();
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
       
        List<Case> lstcase=new List<Case>();     
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing cancel case closure';
        ca2.type='support';
    //    ca2.modules__c='Debook';   
        ca2.modules__c='Past Due';
        ca2.origin='Dashboard';
        ca2.subject='test';
        ca2.Case_Reason_dependent__c = 'Business review';
        ca2.accountid=lstacc.get(0).id;
        ca2.ownerId = System.label.Retention_Team_QueueId;
        lstcase.add(ca2);
        
        insert lstcase; 
        ca2 .modules__c='QBR - Yes';
        ca2.Status = 'Closed';
        update ca2;
        Test.stopTest();
    }

    @isTest
    static void testUpdateAccountOnboardStatus(){
        Account acc = new Account();
        acc.Industry = 'Legal';
        acc.Name = 'Test';
        acc.Customer_Segment__c = 'Small Business';
        acc.Segment__c = 'Small Business';
        acc.Account_Status__c = 'Active';
        acc.Onboard_Status__c = 'Pending';
        
        insert acc;
        
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'New';
        c.AccountId = acc.Id;
        c.Case_Reason_dependent__c = 'Onboard';
        c.Type = 'Support';
        c.Modules__c = 'New Onboard';
        insert c;
       
        c.Status = 'Implementation Complete';
        update c;
        
        List<Account> accs = [Select Id, Name, Onboard_Implemented_O__c, Onboard_Status__c from Account where Id =: acc.Id];
        //System.assertEquals(System.today(), accs[0].Onboard_Implemented_O__c);
        //System.assertEquals('Implemented', accs[0].Onboard_Status__c);
    }
     @isTest
    static void testToUpdateBusinesHours(){
        Account acc = new Account();
        acc.Industry = 'Legal';
        acc.Name = 'Test';
        acc.Customer_Segment__c = 'Small Business';
        acc.Segment__c = 'Small Business';
        acc.Account_Status__c = 'Active';
        acc.Onboard_Status__c = 'Pending';
        acc.BillingCountry = 'Australia';
        
        insert acc;
        
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'New';
        c.AccountId = acc.Id;
        c.Case_Reason_dependent__c = 'Onboard';
        c.Type = 'Support';
        c.Modules__c = 'New Onboard';
        insert c;
       
        c.Status = 'Implementation Complete';
        update c;
        c.Status = 'In Development';
        update c;  
    }
     @isTest
    static void testToUpdateLastNpsScore(){
        Test.startTest();
        List<Account> lstacc=new List<Account>();
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        insert lstacc;
        
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstacc.get(0)).get(0);
        insert objContact;
       
        List<Case> lstcase=new List<Case>();     
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing cancel case closure';
        ca2.type='support';
   //     ca2.modules__c='Debook';   
  		ca2.modules__c='Past Due';     
        ca2.origin='Dashboard';
        ca2.subject='test';
        ca2.Case_Reason_dependent__c = 'Business review';
        ca2.accountid=lstacc.get(0).id;
        ca2.ownerId = System.label.Retention_Team_QueueId;
        lstcase.add(ca2);
        
        insert lstcase; 
        Test.stopTest();
        ca2.Status = 'Closed';
        update ca2;
        ca2.NPS_Score__c = 99;
        update ca2;
        Contact con= [SELECT Id,Last_Nps_Score__c FROM Contact Where Id=:ca2.ContactId];
        System.assertEquals(ca2.NPS_Score__c, con.Last_Nps_Score__c);
        //Test.stopTest();
    }
    
    @isTest
    static void testUpdateAccOpenChargeBackField(){
        Account acc = new Account();
        acc.Industry = 'Legal';
        acc.Name = 'Test';
        acc.Customer_Segment__c = 'Small Business';
        acc.Segment__c = 'Small Business';
        acc.Account_Status__c = 'Active';
        acc.Onboard_Status__c = 'Pending';
        
        
        insert acc;
        
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'New';
        c.AccountId = acc.Id;
        c.Case_Reason_dependent__c = 'Billing';
        c.Type = 'Support';
        c.Modules__c = 'Chargeback';
        insert c;
       
        c.Status = 'Implementation Complete';
        update c;
    }
    
    @isTest
    static void testUpdateAccountQBRDates(){
        Account acc = new Account();
        acc.Industry = 'Legal';
        acc.Name = 'Test';
        acc.Customer_Segment__c = 'Small Business';
        acc.Segment__c = 'Small Business';
        acc.Account_Status__c = 'Active';
        acc.Onboard_Status__c = 'Pending';
        acc.MRR__c = 500;
        
        insert acc;
        
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'New';
        c.AccountId = acc.Id;
        c.Case_Reason_dependent__c = 'Business review';
        c.Type = 'Support';
        c.Modules__c = 'Chargeback';
        insert c;
       
        c.Status = 'Closed';
        update c;
        
    }
    
    @isTest
    static void testQueueableCaseError(){
        List<Case> lstcase = new List<Case>();
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'New';
         c.Case_Reason_dependent__c = 'Business review';
        c.Type = 'Support';
        c.Modules__c = 'Chargeback';
        lstcase.add(c);
        
        System.enqueueJob(new Queueable_Case(lstcase));
    }
    
    @isTest 
    static void testNpsEmailSMSErrorStatus(){
        
        List<Account> lstacc=new List<Account>();
        Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc);
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Commercial',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Enterprise',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'test.runningTest@mailinator.com'; 
        insert objContact;
        
        List<Case> lstcase=new List<Case>();     
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Onboard';
        c.modules__c='New Onboard';
        c.SendNPSSurvey__c='Onboard';
        c.origin='Email';
        c.subject='test';
        c.accountid=lstacc.get(0).id;
        lstcase.add(c);
        
        Case ca = new Case();
        ca.contactId = objContact.id;
        ca.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca.type='support';
        ca.Case_Reason_dependent__c='Onboard';
        ca.modules__c='New Onboard';
        ca.SendNPSSurvey__c='Onboard';
        ca.origin='Email';
        ca.subject='test';
        ca.accountid=lstacc.get(1).id;
        lstcase.add(ca);
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='New Onboard';
        ca2.SendNPSSurvey__c='Onboard';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(2).id;
        lstcase.add(ca2);
        
        insert lstcase;
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS(202));
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
       
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(1).Id});
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(2).Id});
        
        Test.StopTest();
    }
    
    @isTest 
    static void testNpsEmailSMSNoResponse(){
        
        List<Account> lstacc=new List<Account>();
        Account acc = new Account(Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc);
        Account acc1 = new Account(Industry='Legal',name='test',Customer_Segment__c='Commercial',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);
        Account acc2 = new Account(Industry='Legal',name='test',Customer_Segment__c='Enterprise',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc2);
        insert lstacc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'test.runningTest@mailinator.com'; 
        insert objContact;
        
        List<Case> lstcase=new List<Case>();     
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Onboard';
        c.modules__c='New Onboard';
        c.SendNPSSurvey__c='Onboard';
        c.origin='Email';
        c.subject='test';
        c.accountid=lstacc.get(0).id;
        lstcase.add(c);
        
        Case ca = new Case();
        ca.contactId = objContact.id;
        ca.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca.type='support';
        ca.Case_Reason_dependent__c='Onboard';
        ca.modules__c='New Onboard';
        ca.SendNPSSurvey__c='Onboard';
        ca.origin='Email';
        ca.subject='test';
        ca.accountid=lstacc.get(1).id;
        lstcase.add(ca);
        
        Case ca2 = new Case();
        ca2.contactId = objContact.id;
        ca2.Case_Comment__c = 'testing NPS email and sms after case closure';
        ca2.type='support';
        ca2.Case_Reason_dependent__c='Onboard';
        ca2.modules__c='New Onboard';
        ca2.SendNPSSurvey__c='Onboard';
        ca2.origin='Email';
        ca2.subject='test';
        ca2.accountid=lstacc.get(2).id;
        lstcase.add(ca2);
        
        insert lstcase;
        
        
    //    Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS(202));
        
        Test.StartTest();
        List<Id> lastcsId=new List<Id>();
        for(Case cs:lstcase){
            lastcsId.add(cs.Id);
        }
       
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(0).Id});
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(1).Id});
        CaseTriggerHandler.sendSurveyNPS(new String[]{lstcase.get(2).Id});
        
        Test.StopTest();
    }

    @isTest 
    static void testUpdateChurnData(){
        List<Account> lstacc=new List<Account>();
        Account acc1 = new Account(Current_Contract_End_Date__c = System.today().addDays(-20), Current_Contract_Start_Date__c = System.today().addDays(-30) ,Industry='Legal',name='test',Customer_Segment__c='Commercial',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);        
        insert lstacc;
        Opportunity testOppty1 = new Opportunity(Name='Test Opportunity1', AccountId=lstacc[0].Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty1.Type = 'Renewal';
        	testOppty1.Original_Contract_Start_Date__c = System.today();
        testOppty1.Auto_Renewal__c = false;
            insert testOppty1;
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc1).get(0);
        objContact.Email = 'test.runningTest@mailinator.com'; 
        insert objContact;
        
        List<Case> lstcase=new List<Case>();     
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Cancellation';
        c.modules__c='Support';
        c.SendNPSSurvey__c='';
        c.origin='Email';
        c.subject='test';
        c.accountid=lstacc.get(0).id;
        lstcase.add(c);
        
        insert lstcase;
        Test.StartTest();
        
        Test.StopTest();
    }

    @isTest 
    static void testUpdateChurnDataChannel(){
        List<Account> lstacc=new List<Account>();
        Account acc1 = new Account(Current_Contract_End_Date__c = System.today().addDays(-355), Current_Contract_Start_Date__c = System.today().addDays(-365) ,Industry='Legal',name='test',Customer_Segment__c='Channel',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        lstacc.add(acc1);        
        insert lstacc;
        Opportunity testOppty1 = new Opportunity(Name='Test Opportunity1', AccountId=lstacc[0].Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            testOppty1.Type = 'Renewal';
        	testOppty1.Original_Contract_Start_Date__c = System.today();
        testOppty1.Auto_Renewal__c = false;
            insert testOppty1;
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc1).get(0);
        objContact.Email = 'test.runningTest@mailinator.com'; 
        insert objContact;
 
        List<Case> lstcase=new List<Case>();     
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Cancellation';
        c.modules__c='Support';
        c.SendNPSSurvey__c='';
        c.origin='Email';
        c.subject='test';
        c.accountid=lstacc.get(0).id;
        lstcase.add(c);
        
        insert lstcase;
        Test.StartTest();
        lstcase[0].Retention_Category__c='Credits Issued';
        lstcase[0].Status ='Closed Saved';
        update lstcase;
        Test.StopTest();
    }

    @isTest 
    static void testGetQuarter(){
    
        CaseTriggerHandler.getQuarter(3);
        CaseTriggerHandler.getQuarter(5);
        CaseTriggerHandler.getQuarter(7);
        CaseTriggerHandler.getQuarter(11);
        
    }
    
    @isTest
    static void testSendEmailWithAttachment(){
        Account acc = new Account(Current_Contract_End_Date__c = System.today().addDays(-20), Current_Contract_Start_Date__c = System.today().addDays(-30) ,Industry='Legal',name='test',Customer_Segment__c='Commercial',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        
        Case testCase = new Case(
            AccountId = acc.Id,
            Subject = 'Test Case Subject',
            OwnerId = UserInfo.getUserId(),
            Support_Portal_Attachment__c = 'https://www.example.com/file.xlsx'
        );
        insert testCase;
        
        // Mock the HTTP response for the URL
        Test.startTest();
        
        Set<Id> caseIdSet = new Set<Id>{testCase.Id};
        String templateId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Case_Create_Email' Limit 1].Id;
        
        // Create a fake HTTP response with a status code 200 and some dummy content
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type', 'application/octet-stream');
        mockResponse.setBodyAsBlob(Blob.valueOf('Fake content for attachment'));
        mockResponse.setStatusCode(200);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        CaseTriggerHandler.sendEmailWithAttachment(caseIdSet);
        Test.stopTest();
    }
    
    // Mock class for HTTP callout response
    class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse response;
        
        public MockHttpResponseGenerator(HttpResponse res) {
            this.response = res;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            return response;
        }
    }
}