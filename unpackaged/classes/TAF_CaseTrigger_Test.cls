@isTest
private class TAF_CaseTrigger_Test {
	@testSetup
    static void setupdata(){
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
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
         createTestUser();
        
        // Id profileid=[select id from profile where name='Standard Support User' limit 1 ].id;
        // Id roleId =  [select id from userrole where name =  'Tech Support - Tier II Rep' limit 1 ].id;
        
        // createTestUser('test12072019.user1@test.com','test.user12072019@test.com',UserInfo.getProfileId(),UserInfo.getuserroleId(),'',true);
        // createTestUser('test11072019.user2@test.com','test.user11072019@test.com',profileid,roleId,'Customer Happiness Tech Support',true);
        
    }
    
    static testmethod void testCaseTrigger()
    {
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        Case c = new Case();        
            c.contactId = objContact.id;
            c.Case_Comment__c = 'test';
            c.type='support';
            c.Case_Reason_dependent__c='Billing';
      //      c.modules__c='Billing Flow'; 
      		c.modules__c='Past Due'; 
            c.accountid=acc.id;
            c.Checkin_request_sent__c=false;
            c.NPS_Score__c=9;
            c.Survey_Type__c='Training';
            c.Reopen_Case_Counter__c=1;
            c.Origin='Email';
            c.SuppliedEmail='test@gmail.com';
            c.subject='Subject';
        insert c;
        
        c.subject = 'Subject1';
        update c;
        
        delete c;
        
        undelete c;
    }
    
    static testmethod void testCaseOldTrigger()
    {
        TAF_Case_BeforeInsert.isTestRunOldTriger = true;
         testCaseTrigger();
        TAF_Case_BeforeInsert.isTestRunOldTriger = false;
         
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
   
    
}