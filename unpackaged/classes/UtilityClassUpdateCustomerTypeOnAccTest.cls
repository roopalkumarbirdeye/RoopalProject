@isTest
public class UtilityClassUpdateCustomerTypeOnAccTest {
    //Test setup method
    @testsetup
    Public static Void testsetup()
    {
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Closed_Lost_Survey__c> customSet1=new List<Closed_Lost_Survey__c>();
        customSet1.add(new Closed_Lost_Survey__c(Name='api_key=',Value__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd'));
        customSet1.add(new Closed_Lost_Survey__c(Name='bid=',Value__c='150041257014140'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostChannel#Tag',Value__c='ClosedLostChannel'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostCommercial#Tag',Value__c='ClosedLostCommercial'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostENT#Tag',Value__c='ClosedLostEnterprise'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostMM#Tag',Value__c='ClosedLostMM'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostSMB#Tag',Value__c='ClosedLostSMB'));
        customSet1.add(new Closed_Lost_Survey__c(Name='endPoint',Value__c='https://api.birdeye.com/resources/v1/customer/checkin?'));
        insert customSet1;
        
        List<Quota_Credit_Config__c> listQCConfig = new List<Quota_Credit_Config__c>();
        listQCConfig.add(new Quota_Credit_Config__c(Name='Channel_Renewal',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Commercial_Existing Business',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Small Business_Renewal',ACV_Limit__c= 0,No_of_Month__c= 90,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Channel_Existing Business',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Mid Market_Existing Business',ACV_Limit__c= 10000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Small Business_Existing Business',ACV_Limit__c= 0,No_of_Month__c= 90,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Enterprise_Renewal',ACV_Limit__c= 25000,No_of_Month__c= 365,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Mid Market_Renewal',ACV_Limit__c= 10000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Commercial_Renewal',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Enterprise_Existing Business',ACV_Limit__c= 25000,No_of_Month__c= 365,QC_Percent__c= 1,Rule_Applied__c= null));
        insert listQCConfig;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        Sub_Industry__c SI3 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Contract Law', Industry__c = 'Legal' );
        Sub_Industry__c SI4 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Banking', Industry__c = 'Finance' );
        Sub_Industry__c SI5 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Loan', Industry__c = 'Finance' );
        Sub_Industry__c SI6 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Broker', Industry__c = 'Finance' );
        SIList.add(SI1);
        SIList.add(SI2);
        SIList.add(SI3);
        SIList.add(SI4);
        SIList.add(SI5);
        SIList.add(SI6);
        insert SIList;

        Id recId= Schema.SObjectType.Opportunity.getRecordTypeInfosByName()?.get('Channel')?.getRecordTypeId();
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
            
        System.debug('tsttt==Record Id'+recId);
        
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(name='BillingSetup',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='billingSetup'));
        lstApiConfig.add(new API_Config__c(name='UpdateFeature',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='UpdateFeature'));
        insert lstApiConfig;
        
        List<RoleRestriction__c> lstRole=new List<RoleRestriction__c> ();
        lstRole.add(new RoleRestriction__c(Name='Channel BDR'));
        lstRole.add(new RoleRestriction__c(Name='Executive'));   
        insert lstRole;
        
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        lstCRMDetails.add(new CRM_Detail__c(Name='ABELDent',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0'));
        insert lstCRMDetails;
        
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar5666@birdeye.com';
        objContact.Phone = '9111189122';
        objContact.mobilePhone = '9122718122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        
        Opportunity opp = new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
        insert opp;
    }
    
    @isTest
    static void testMethod1(){
        Account existingAccounts = [Select Id,Payment_Status__c,ACV__c,Subscription_Plan__c from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName,Docusign_Status__c,Payment_Status__c,Contract_Start_Date__c,Contract_End_Date__c,Amount,MRR__c,Setup_Fees__c,Subscription_Plan__c  From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        
        oppRec.Docusign_Status__c = 'Completed';
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Amount = 100;
        oppRec.Contract_Start_Date__c = system.today();
        oppRec.Contract_End_Date__c = system.today().addMonths(13);
        
        update oppRec;
        
        list<String> auIndustry = new list<String>{'Plumbing'};
        UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(existingAccounts, oppRec, auIndustry);
    }
    
    @isTest
    static void testMethod2(){
        Account existingAccounts = [Select Id,Payment_Status__c,ACV__c,Subscription_Plan__c from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName,Docusign_Status__c,Payment_Status__c,Contract_Start_Date__c,Contract_End_Date__c,Amount,MRR__c,Setup_Fees__c,Subscription_Plan__c  From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        
        existingAccounts.Subscription_Plan__c = 'Pilot';
        existingAccounts.Is_Pilot_Account__c = true;
        existingAccounts.Segment__c = 'Small Business';
        update existingAccounts;
        
        oppRec.Docusign_Status__c = 'Completed';
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Amount = 0;
        oppRec.Setup_Fees__c = 100;
        oppRec.Contract_Start_Date__c = system.today();
        oppRec.Contract_End_Date__c = system.today().addMonths(13);
        update oppRec;
        
        list<String> auIndustry = new list<String>{'Plumbing'};
        UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(existingAccounts, oppRec,auIndustry);
    }
    
    @isTest
    static void testMethod3(){
        Account existingAccounts = [Select Id,Payment_Status__c,ACV__c,Subscription_Plan__c from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName,Docusign_Status__c,Payment_Status__c,Contract_Start_Date__c,Contract_End_Date__c,Amount,MRR__c,Setup_Fees__c,Subscription_Plan__c  From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        
        existingAccounts.Account_Status__c = 'Freemium';
        update existingAccounts;
        
        oppRec.Docusign_Status__c = 'Completed';
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Amount = 0;
        oppRec.Setup_Fees__c = 100;
        oppRec.Contract_Start_Date__c = system.today();
        oppRec.Contract_End_Date__c = system.today().addMonths(13);
        update oppRec;
        
        list<String> auIndustry = new list<String>{'Plumbing'};
        UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(existingAccounts, oppRec, auIndustry);
    }
    
    @isTest
    static void testMethod4(){
        Account existingAccounts = [Select Id,Payment_Status__c,ACV__c,Subscription_Plan__c from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName,Docusign_Status__c,Payment_Status__c,Contract_Start_Date__c,Contract_End_Date__c,Amount,MRR__c,Setup_Fees__c,Subscription_Plan__c  From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        
        existingAccounts.Payment_Status__c = 'Future';
        update existingAccounts;
        
        oppRec.Docusign_Status__c = 'Completed';
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Amount = 0;
        oppRec.Setup_Fees__c = 100;
        oppRec.Contract_Start_Date__c = system.today();
        oppRec.Contract_End_Date__c = system.today().addMonths(13);
        update oppRec;
        
        list<String> auIndustry = new list<String>{'Plumbing'};
        UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(existingAccounts, oppRec, auIndustry);
    }

}