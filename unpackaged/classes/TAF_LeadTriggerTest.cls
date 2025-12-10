@isTest
public class TAF_LeadTriggerTest {
    
    @testSetup
    static void setupTestData (){
        
        List<Master_Config__c> mconf=new List<Master_Config__c>();
        mconf.add(new Master_Config__c(Name='BusinessHours',FieldValue__c='01m36000000XcYb'));
        insert mconf;
        
        List<Lead_Escalations__c> ldConfig=new List<Lead_Escalations__c>();
        ldConfig.add(new Lead_Escalations__c(Name='Small Business',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Channel',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Commercial',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Enterprise',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Mid Market',Escalation_Level1__c=120,Escalation_Level2__c=240));
        insert ldConfig;        
        
        Lead_Duplicate_Check_Access__c lDCA=new Lead_Duplicate_Check_Access__c();
        lDCA.SetupOwnerId=UserInfo.getUserId();
        insert lDCA;
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=true);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        
        Clone_Converted_Lead_Config__c ccc = new Clone_Converted_Lead_Config__c(name='Small Business',enabled__c=true);
        insert ccc;
        
        Lead_Clone_Config__c lcc = new Lead_Clone_Config__c(name='clone1',source_field__c='lastname',target_field__c='lastname');
        insert lcc;
        
        Lead_Clone_Config__c lcc1 = new Lead_Clone_Config__c(name='remove1',source_field__c='phone');
        insert lcc1;
        
        insert lstclc;        
        
        Id profileidSDR=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name='US-SDR-All-IC-1' limit 1 ].id;
        
        Id profileidSale=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleIdSales =  [select id from userrole where name like '%Sales-SmallBusiness-IC%' limit 1 ].id;
        
        ID roleIdOnboarding = [Select id from userrole where name like '%Onboarding%' limit 1].id;
        
        createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR);
        createTestUser('test2133.user2@test.com','test.user222@test.com',profileidSale,roleIdSales);
        createTestUser('test2134.user3@test.com','test.user224@test.com',profileidSale,roleIdOnboarding);
        
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<DomainName__c> cstdoma=new List<DomainName__c>();
        cstdoma.add(new DomainName__c(Name='gmail.com'));
        insert cstdoma;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true, Fallback_for_All__c = true );
        scList.add(sc);
        
        insert scList;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpCampaignCallout());
        Campaign CampaignObj= new Campaign();
        CampaignObj.Name='Testing1';
        CampaignObj.IsActive=true;
        CampaignObj.StartDate=system.today();
        CampaignObj.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj.status='Planned';
        insert CampaignObj;
        
        Campaign CampaignObj1= new Campaign();
        CampaignObj1.Name='Testing2';
        CampaignObj1.IsActive=true;
        CampaignObj1.StartDate=system.today();
        CampaignObj1.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj1.status='Planned';
        insert CampaignObj1;
        
        List<Lead_add_user_config__c> configList = new List<Lead_add_user_config__c>{ new Lead_add_user_config__c( Name = 'Lead Add User', Api_Key__c = 'uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd', Api_Url__c = 'http://api.demo17.birdeye.com:8080/resources/v1/user/signup', Api_Timeout__c = 6000, enabled__c=true)};
        insert configList;
        
        Integer month = date.today().month()-1;
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
        
        Lead leadObj= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        leadObj.Title = 'Test Title';
        leadObj.Department__c='Executive';
        leadObj.Seniority__c='Founder/Owner';
        lstToBeInsert.add(leadObj);
        Lead leadObj2= new Lead( LastName = 'Tester Dental67', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste656r@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj2);
         Lead leadObj3= new Lead( LastName = 'Tester1 Dental168', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco1', Email = 'teste986r@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj3);
        insert lstToBeInsert;
        
        lstToBeInsert.get(1).Status = 'Downgrade';
        update lstToBeInsert;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
    }
    
    @future
    private static void createTestUser(String userName,string emailid, id profileid, id roleId){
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
            //Current_Assigned_Accounts__c=0,
            //Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            userroleid=roleId
        );
        insert u;
    }
    
    Static testmethod void CampaignMemberTest(){
        Test.startTest();
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        Campaign c1=[select Id from Campaign where Name=:'Testing1'];
        Campaign c2=[select Id from Campaign where Name=:'Testing2'];
        
        List<Lead> lstToBeInsert=new List<Lead>(); 
        Lead leadObj= new Lead( LastName = 'Tester12 Dental',Campaign_id__c=c1.Id, OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-20),MQL_DateTime__c=datetime.now().adddays(-15),LeadSource='Web Lead',Lead_Campaign__c ='bingjkj',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester12@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj);
        insert lstToBeInsert;
        
        lstToBeInsert.get(0).Campaign_id__c=c2.Id;
        Update lstToBeInsert.get(0);
        Test.stopTest();
        
    }
    
    static testMethod void duplicateLead(){
        Test.setMock(HttpCalloutMock.class, new LeadMockHttpResponseGenerator());
        
        SMS_API__C ObjSMS = new SMS_API__C(Enable_SMS__c=True,name='Lead SMS API',API_URL__c='https://test.com',BirdEye_API_Key__c='test',Business_ID__c='test',Time_Out__c=1);
        insert ObjSMS;   
        
        Test.startTest();
        Lead OriginalLead = new Lead( LastName = 'Tester Dental9', Company = 'Testco', Email = 'tester78@test.com', Status = 'New',industry__c='Retail',zip_code__c='90404');
        insert OriginalLead;
        try{
            Lead DuplicateLead = new Lead( LastName = 'Tester', Company = 'Testco', Email = 'tester78@test.com', Status = 'new',industry__c='Retail',zip_code__c='90404' );
            insert DuplicateLead;
        }catch( Exception e ){
            System.debug( '--> '+e.getMessage() );
            Boolean isDuplicate = e.getMessage().contains( 'Duplicate Records Found' );
            System.assert( isDuplicate );
        }
        Lead DupliAllowedLead = new Lead( LastName = 'Tester', Company = 'Testco', Email = 'tester56566777@test.com', Status = 'Downgrade - Not Qualified',industry__c='Retail',zip_code__c='90404' );
        insert DupliAllowedLead;
        Test.stopTest();
        
        //System.assert( 'Open' == [SELECT Status FROM Lead WHERE Id=:DupliAllowedLead.Id].Status );
    }
    
    static testmethod void updateTransferLead(){
        Test.startTest(); 
        Account acc=new Account();
        acc.Domain_Name__c='google.com';
        acc.Name='test';
        acc.type='Prospect';
        acc.Ownerid=Label.assignment_user;
        insert acc;
        test.stopTest();
        Lead ld=[Select id from Lead where website=:'www.google.com' LIMIT 1];
        ld.status='Open';
        ld.website='https://www.amazon.com';
        Update ld;
    }
    
    static testmethod void updateLeadValuesTest(){
        Lead leadObj= new Lead( LastName = 'Test Dent5464al',status='Open',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-90),MQL_DateTime__c=datetime.now().adddays(-95),LeadSource='Web Lead',Lead_Campaign__c ='binuhgg',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste8856r@test.com',industry__c='Dental',business_location__c=2,zip_code__c='90404');
        insert leadObj;
    }
    
    static testMethod void testLeadConvert(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
        Lead leadObj= new Lead( LastName = 'Tester Dental5456', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = '5778tester@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj);
        Lead leadObj1= new Lead( LastName = 'Tester jhjh', LeadSource='Outbound Lead',Lead_Campaign__c ='refejbrral',Lead_Sub_Campaign__c ='sijkka',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'testevrjhg88917hm8@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='9404');
        lstToBeInsert.add(leadObj1);
        insert lstToBeInsert;
        
        lstToBeInsert.get(1).Status='Downgrade';
        lstToBeInsert.get(0).MQL_DateTime__c=datetime.now();
        lstToBeInsert.get(0).Expired_Date__c=Date.today().adddays(-40);
        lstToBeInsert.get(0).Title = 'Test Title';
        lstToBeInsert.get(0).Department__c='Executive';
        lstToBeInsert.get(0).Seniority__c='Founder/Owner';
        update lstToBeInsert;
        
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(lstToBeInsert.get(0).id);
        lc.setOwnerId(UserInfo.getUserId());
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);
        System.debug('Lead before conversion-->'+lc);
        Test.startTest();
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        
        Lead convertedLead=[Select Id,LT_MQL_Date_Time__c ,Segment__c,convertedaccountId,convertedopportunityid FROM LEAD Where isconverted=true LIMIT 1];
        system.debug('convertedLead$$$'+convertedLead);
        Test.stopTest();
    }
    
    static testmethod void updateLeadValuestoNull(){
        Lead leadObj= new Lead( LastName = 'Test Denta5667l',status='New',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-80),MQL_DateTime__c=datetime.now().adddays(-35),LeadSource='Web Lead',Lead_Campaign__c ='binjhjg',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste78r@test.com',industry__c='Dental',business_location__c=2,zip_code__c='90404');
        insert leadObj;
        leadObj.Status = 'Downgrade';
        update leadObj;
        leadObj.Status = 'Open';
        update leadObj;
    }
    
    @isTest
    static void testUpdateDomainName() {
        test.startTest();
        Lead ld = new Lead();
        ld = [Select Id,Name,Website from Lead LIMIT 1];
        ld.Website = 'http://Website.com/Folder/123';
        update ld;
        test.stopTest();        
    }
    
    @isTest
    static void testUpdateMQLDateTime(){
        User sdrUser= [Select id,name FROM USER WHERE Id =: Label.Integration_User LIMIT 1];
        system.runAs(sdrUser){
            List<Lead> existingLead = [Select Id, Name,Status ,MQL_DateTime__c , Open_Date__c from Lead where LastName = 'Test Dental' LIMIT 1];
            existingLead[0].Status = 'Working';
            existingLead[0].Started_Working__c = System.now();
     //       existingLead[0].Attack_Time_In_Min__c = 20; 
            //existingLead[0].LeadAttackedTime__c = System.now();
            //existingLead[0].LeadAttacked__c = true;
            //existingLead[0].LeadAttackedTimeInMin__c = 20;
            update existingLead;
        }
    }
    
    @isTest
    static void testUpdateDowngradeCounter(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        Lead leadObj= new Lead( LastName = 'Tester Dental66723', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-100),MQL_DateTime__c=datetime.now().adddays(-75),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'testejhadjr@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        List<Lead> lstToBeInsert = new List<Lead>();
        lstToBeInsert.add(leadObj);
        insert lstToBeInsert;
        lstToBeInsert[0].Status = 'Downgrade';
        update lstToBeInsert;
    }
    
    /*@isTest
    static void testUpdateDeleteLead(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        Lead leadObj= new Lead( LastName = 'Tester Dental66723', Auto_Assignment__c = true,  LT_MQL_Date_Time__c=datetime.now().adddays(-100),MQL_DateTime__c=datetime.now().adddays(-75),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'testejhadjr@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        insert leadObj;
        delete leadObj;
    }*/
    
    @isTest
    static void testBeforeInsertUpdateLeadType(){
        
        Lead leadRec=[Select id from Lead where name='Tester Dental67' LIMIT 1];
        
        List<user> userId = [Select id , Userrole.name from user where email in ('test.user222@test.com')];
        System.runAs(userId[0]) {
            leadRec.Status = 'Downgrade';
            leadRec.MQL_DateTime__c=datetime.now();
            leadRec.Expired_Date__c=Date.today().adddays(-40);
            leadRec.Title = 'Test Title';
            leadRec.Department__c='Executive';
            leadRec.Seniority__c='Founder/Owner';
            update leadRec;
        }
   }
    
    @isTest
    static void testBeforeInsertUpdateLeadTypeExpiredDate(){
        Lead leadRec=[Select id from Lead where name='Tester Dental67' LIMIT 1];
        List<user> userId = [Select id , Userrole.name from user where email in ('test.user222@test.com')];
        System.runAs(userId[0]) {
            leadRec.Status = 'Downgrade';
            leadRec.MQL_DateTime__c=datetime.now();
            leadRec.expired_date__c =Date.today().adddays(-200);
            leadRec.Title = 'Test Title';
            leadRec.Department__c='Executive';
            leadRec.Seniority__c='Founder/Owner';
            update leadRec;
        }
    }
    
    @isTest
    static void testBeforeInsertUpdateLeadTypeSDR(){
        
        Lead leadRec=[Select id from Lead where name='Tester Dental67' LIMIT 1];
        
        List<user> userId = [Select id , Userrole.name from user where email in ('test.user112@test.com')];
        System.runAs(userId[0]) {
            leadRec.Status = 'Downgrade';
            leadRec.Downgrade_Other_Description__c = 'test Downgrade Other';
            leadRec.Downgrade_Reason__c = 'Budget';
        	leadRec.MQL_DateTime__c=datetime.now();
            leadRec.Expired_Date__c=Date.today().adddays(-40);
            leadRec.Title = 'Test Title';
            leadRec.Department__c='Executive';
            leadRec.Seniority__c='Founder/Owner';
            update leadRec;
        }
   }
    
    @isTest
    static void testBeforeUpdateBusinessRules(){
        List<Lead> existingLead = [Select Id, Name,Status ,MQL_DateTime__c , Open_Date__c from Lead where LastName = 'Test Dental' LIMIT 1];
        
        List<user> userId = [Select id , Userrole.name from user where Id=:Label.Web_Form_User];
        System.runAs(userId[0]) {
            existingLead[0].Status = 'Open';
            existingLead[0].Started_Working__c = System.now();
     //       existingLead[0].Attack_Time_In_Min__c = 20; 
            //existingLead[0].LeadAttackedTime__c = System.now();
            //existingLead[0].LeadAttacked__c = true;
            //existingLead[0].LeadAttackedTimeInMin__c = 20;
            //existingLead[0].LeadAttacked__c = true;
            update existingLead;
        }
    }
    
    @isTest
    static void testLeadReassignReasonAndNotes(){
        List<user> userId = [select Id, Name, Profile.Name, ProfileId, User_Role__c From User where UserRole.Name like '%SmallBusiness-IC%' and  Profile.Name = 'Birdeye Sales User' and IsActive = true ];
        System.runAs(userId[0]){
            List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
            };
            insert SIList1;
            Lead leadObj = new Lead( LastName = 'Tester123 Dental', OwnerId=userId[0].Id ,LT_MQL_Date_Time__c=datetime.now().adddays(-20),MQL_DateTime__c=datetime.now().adddays(-15),LeadSource='Web Lead',Lead_Campaign__c ='bingjkj',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester123@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
            insert leadObj;
            leadObj.OwnerId = System.label.LDR_Queue;
      //      leadObj.Reassign_Reason__c = 'Incorrect no of locations';
      //      leadObj.Reassign_Notes__c = 'Incorrect no of locations added on the lead';
            update leadObj;
        }
    }
    
    static testmethod void executeOldCode(){
        LeadTriggerHandler_New.isRunLeadTestClass = false;
        testLeadReassignReasonAndNotes();
        LeadTriggerHandler_New.isRunLeadTestClass = true;
    }

    @isTest
    static void testLeadSync(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
        Lead leadObj= new Lead( LastName = 'Tester Dental5456', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Outbound Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester767679@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        leadObj.Title = 'Test Title';
        leadObj.Department__c='Executive';
        leadObj.Seniority__c='Founder/Owner';
        insert leadObj;
        
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(leadObj.id);
        lc.setOwnerId(UserInfo.getUserId());
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);
        System.debug('Lead before conversion-->'+lc);
        
        Test.startTest();
        Database.LeadConvertResult lcr = Database.convertLead(lc);        
        Lead convertedLead=[Select Id,LT_MQL_Date_Time__c ,Segment__c,convertedaccountId,convertedopportunityid FROM LEAD Where isconverted=true LIMIT 1];
        system.debug('convertedLead$$$'+convertedLead);
        Test.stopTest();
    }
}