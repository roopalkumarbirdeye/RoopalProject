@isTest
private class Schedule_Batch_automatedNPSSurveysTest{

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
        
        List<NPS_Send_API__c> npsConfig= new List<NPS_Send_API__c>();
        npsConfig.add(new NPS_Send_API__c(Name='api_key#',Value__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd') );
        npsConfig.add(new NPS_Send_API__c(Name='bid#',Value__c='155000830365028') );
        npsConfig.add(new NPS_Send_API__c(Name='endPoint#',Value__c='http://api.demo14.birdeye.com:8080/resources/v1/customer/checkin?') );
        npsConfig.add(new NPS_Send_API__c(Name='isEnabled#',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='surveyId#',Value__c='2773') );
        npsConfig.add(new NPS_Send_API__c(Name='surveyEmailTemplateId#',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='surveySmsTemplateId#',Value__c='75975') );
        npsConfig.add(new NPS_Send_API__c(Name='Autonps#Tag',Value__c='autonps') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsSMB#Tag',Value__c='utonps') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsMMENT#Tag',Value__c='uonps') );
        insert npsConfig;
        Date threeMonths,nineMonths;
        List<sObject> ls = Test.loadData(Automated_NPS_Config__c.sObjectType, 'Automated_NPS_Test');
        
        
    Id profileid=[select id,name from profile where name='Standard User'].id;
        User testUser = new User(
            FirstName = 'schTest',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testusersch@example.com',
            Alias = 'tuser',
            CommunityNickname = 'tuser',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey='en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = profileid
        );
        insert testUser;


        
        threeMonths=Datetime.now().dategmt().addMonths(-3);
        nineMonths=Datetime.now().dategmt().addMonths(-9);
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(name='test 1',segment__c='Small Business',Customer_Segment__c='Channel',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),Onboard_Implemented_O__c=threeMonths));
        lstAccount.add(new Account(name='test 2',segment__c='Small Business',Customer_Segment__c='Commercial',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),Onboard_Implemented_O__c=nineMonths));
        insert lstAccount;
        List<Contact> lstContact=new List<Contact>();
        Integer i=0;
        for (Account acc:lstAccount){
            i++;
            Contact objContact = new Contact();
            objContact.FirstName = 'Testcon';
            objContact.LastName = acc.Name;
            objContact.accountId= acc.Id;
            objContact.Email = 'test'+i+'@mailinator.com';
            objContact.Phone = '4696643650';
            objContact.MobilePhone = '4656643650';
            objContact.HasOptedOutOfEmail =false;
            objContact.Title = 'Test Title'+i;
            objContact.Department__c = 'Sales'+i;
            objContact.Notes__c='CSM Contact';
        //    objContact.Seniority_Level__c  = 'Manager'+i;
            objContact.Seniority_Level__c  = 'Executive';
            lstContact.add(objContact);
        }
        insert lstContact;

    }
    
    
    static testMethod void testautomatedNPSSurveysBatch(){
        
        Test.StartTest();
        Batch_automatedNPSSurveys  autoSurvey= new Batch_automatedNPSSurveys();
        ID batchprocessid = Database.executeBatch(autoSurvey,5);
        Test.StopTest(); 
            
                    
    }

 static testMethod void testautomatedNPSSurveysBatchwithcallout(){
        Account npsObj=[Select id,segment__c,Customer_Segment__c,account_Status__c,onboard_rep__c,Onboard_Implemented_O__c FROM Account  WHERE Name ='test 1' LIMIT 1];
        npsObj.Customer_Segment__c='Mid Market';
        update npsObj;
     
        Test.StartTest();
        Batch_automatedNPSSurveys  autoSurvey= new Batch_automatedNPSSurveys();
        ID batchprocessid = Database.executeBatch(autoSurvey,1);
        Test.StopTest(); 
        
        
    }
   static testMethod void testautomatedNPSSurveysScheduler(){
        Test.StartTest();
        Schedule_Batch_automatedNPSSurveys Survey= new Schedule_Batch_automatedNPSSurveys();
        String sch = '0 0 23 * * ? ';
        system.schedule('Test_automatedNPSSurveys', sch, Survey);
        
        Test.StopTest(); 
        
    }
    
}