@isTest(seeAllData = false)
private class Batch_SendSurveyFailedSchedulerTest{

    @testSetup
    static void setupdata(){
    
     List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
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
        List<Case_checkin_config__c> cccList = new List<Case_checkin_config__c>();
        cccList.add(ccc);
        insert cccList;
        List<NPS_Send_API__c> npsConfig= new List<NPS_Send_API__c>();
        npsConfig.add(new NPS_Send_API__c(Name='api_key=',Value__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hre') );
        npsConfig.add(new NPS_Send_API__c(Name='bid=',Value__c='154831651582152') );
        npsConfig.add(new NPS_Send_API__c(Name='endPoint',Value__c='http://api.demo14.birdeye.com:8080/resources/v1/customer/checkin?') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#surveyEmailTemplateId',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#surveyId',Value__c='2574') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#Tag',Value__c='2573') );
        npsConfig.add(new NPS_Send_API__c(Name='NOnboard#surveySmsTemplateId',Value__c='68948') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#surveyEmailTemplateId',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#surveyId',Value__c='2695') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#surveySmsTemplateId',Value__c='68948') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#surveyEmailTemplateId',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#surveyId',Value__c='2732') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#surveySmsTemplateId',Value__c='13101') );
        npsConfig.add(new NPS_Send_API__c(Name='Onboard#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='Training#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardSMB#isEnabled',Value__c='True') ); 
        npsConfig.add(new NPS_Send_API__c(Name='OnboardMM#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardCOM#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardENT#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardChannel#isEnabled',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardSMB#Tag',Value__c='onboarding') ); 
        npsConfig.add(new NPS_Send_API__c(Name='OnboardMM#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardCOM#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardENT#Tag',Value__c='onboarding') );
        npsConfig.add(new NPS_Send_API__c(Name='OnboardChannel#Tag',Value__c='Tronboardingue') );
        
        insert npsConfig;
        
    }
   
    
    static testMethod void testOnboardSurvey(){
        Account acc = new Account(name='test',segment__c='Small Business',Customer_Segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'Test';
        objContact.LastName = 'Nps';
        objContact.accountId=acc.Id;
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        insert objContact;*/
                
        List<Case> caseToTest = new List<Case>();
        caseToTest.add(new case(Origin='Email', contactId = objContact.id,type='support',Case_Reason_dependent__c='Onboard',Modules__c='New Onboard',accountid=acc.id,status = 'New',SendNPSSurvey__c='SOnboard#Failed'));
        caseToTest.add(new case(Origin='Email', contactId = objContact.id,type='support',Case_Reason_dependent__c='Upsell',Modules__c='Surveys AI',accountid=acc.id,status = 'New',SendNPSSurvey__c='NOnboard#Failed'));
        caseToTest.add(new case(Origin='Email', contactId = objContact.id,type='support',Case_Reason_dependent__c='Training',Modules__c='Web Chat',accountid=acc.id,status = 'New',SendNPSSurvey__c='Training#Failed'));
        
        insert caseToTest;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.StartTest();
        
        Batch_SendSurveyFailed failedSurvey= new Batch_SendSurveyFailed();
        ID batchprocessid = Database.executeBatch(failedSurvey,5);
        Test.StopTest(); 
        
    }
    static testMethod void testTrainingSurvey(){
        
        Account acc = new Account(name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'Test';
        objContact.LastName = 'Nps';
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        objContact.MobilePhone='(469) 664-3650';
        objContact.accountId=acc.Id;
        insert objContact;*/
        
        List<Case> caseToTest = new List<Case>();        
        caseToTest.add(new case(Origin='Email',contactId = objContact.id,type='support',Case_Reason_dependent__c='Training',Modules__c='Web Chat',accountid=acc.id,status = 'New',SendNPSSurvey__c='Training#Failed#Another customer with same phone already present'));
        insert caseToTest;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.StartTest();
        
        Batch_SendSurveyFailed failedSurvey= new Batch_SendSurveyFailed();
        ID batchprocessid = Database.executeBatch(failedSurvey,1);
        Test.StopTest(); 
        
    }
    
    static testMethod void testNotOnboardSurvey(){
        
        Account acc = new Account(name='test',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid());
        insert acc;
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'Test';
        objContact.LastName = 'Nps';
        objContact.accountId=acc.Id;
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        insert objContact;*/
        
        //Integration_Detail__c  objID = new Integration_Detail__c(account__c=acc.id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-8),refreshdate__c=datetime.now().adddays(-8),name='D1233');
        //insert obJID;
        
        List<Case> caseToTest = new List<Case>();
        caseToTest.add(new case(Origin='Email',contactId = objContact.id,type='support',Case_Reason_dependent__c='Upsell',Modules__c='Surveys AI',accountid=acc.id,status = 'New',SendNPSSurvey__c='NOnboard#Failed#Test Not isicluded'));
        insert caseToTest;
       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.StartTest();
        Batch_SendSurveyFailedScheduler failedSurvey= new Batch_SendSurveyFailedScheduler();
        String sch = '0 0 23 * * ?';
        system.schedule('Test Batch_synchCRMTableTest', sch, failedSurvey);
        
        Test.StopTest(); 
        
    }
    
     static testMethod void testOnboardSurvey1(){
        List<Account> accList = new List<Account>();
        accList.add(new Account(name='test',segment__c='Small Business',Customer_Segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        accList.add(new Account(name='test2',segment__c='Mid Market',Customer_Segment__c='Mid Market',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        accList.add(new Account(name='test3',segment__c='Commercial',Customer_Segment__c='Commercial',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        accList.add(new Account(name='test4',segment__c='Enterprise',Customer_Segment__c='Enterprise',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        accList.add(new Account(name='test5',segment__c='Channel',Customer_Segment__c='Channel',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        insert accList;
        List<Contact> conList = new List<Contact>();
        Map<Id, Account> accMap = new Map<Id, Account>(accList);
         Integer i = 0;
         for(Account acc : accList){   
             i++;
             Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
             objContact.Email = string.valueOf(i)+'Om.shankar@mailinator.com';
             objContact.Phone = '(469) 664-365'+string.valueOf(i);
             conList.add(objContact);
         }
         insert conList;
         List<Case> caseToTest = new List<Case>();
         for(Account acc : [SELECT Id, (SELECT Id FROM Contacts) FROM Account Where Id IN :accMap.keySet()]){
           caseToTest.add(new case(Origin='Email', contactId = acc.contacts[0].Id,type='support',Case_Reason_dependent__c='Onboard',Modules__c='New Onboard',accountid=acc.id,status = 'New',SendNPSSurvey__c='Onboard#Failed'));
         
         }
        insert caseToTest;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        Test.StartTest();
        
        Batch_SendSurveyFailed failedSurvey= new Batch_SendSurveyFailed();
        ID batchprocessid = Database.executeBatch(failedSurvey,5);
        Test.StopTest(); 
        
    }
    
   
}