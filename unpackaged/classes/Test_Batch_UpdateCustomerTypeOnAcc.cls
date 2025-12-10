@isTest
public class Test_Batch_UpdateCustomerTypeOnAcc {
    
    //Test setup method
    @testsetup
    Public static Void testsetup(){
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Forecasting__c > customSet2=new List<Forecasting__c >();
        customSet2.add(new Forecasting__c (Name='Mid Market',Value__c=85));
        customSet2.add(new Forecasting__c (Name='Commercial',Value__c=112));
        customSet2.add(new Forecasting__c (Name='Enterprise',Value__c=130));
        customSet2.add(new Forecasting__c (Name='Channel',Value__c=85));
        customSet2.add(new Forecasting__c (Name='Next_Step_Date__c',Value__c=10));
        customSet2.add(new Forecasting__c (Name='closeDate',Value__c=27));
        customSet2.add(new Forecasting__c (Name='Push_Counter__c',Value__c=3));
        
        customSet2.add(new Forecasting__c (Name='NB Align Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Align Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Align Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Align Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Align Channel',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Acceptance Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Acceptance Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Acceptance Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Acceptance Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Acceptance Channel',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Negotiate Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Negotiate Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Negotiate Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Negotiate Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Negotiate Channel',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Finalize Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Finalize Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Finalize Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Finalize Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='NB Finalize Channel',Value__c=0));
        
        customSet2.add(new Forecasting__c (Name='EB Align Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Align Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Align Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Align Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Align Channel',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Acceptance Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Acceptance Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Acceptance Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Acceptance Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Acceptance Channel',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Negotiate Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Negotiate Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Negotiate Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Negotiate Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Negotiate Channel',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Finalize Small Business',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Finalize Mid Market',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Finalize Commercial',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Finalize Enterprise',Value__c=0));
        customSet2.add(new Forecasting__c (Name='EB Finalize Channel',Value__c=0));
        
        insert customSet2;
        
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
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_US_User', FieldValue__c='00536000008H3FLAA0'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_UK_User', FieldValue__c='0055b00000RqKjRAAV'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_AU_User', FieldValue__c='0055b00000Rpa8oAAB'));
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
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
        
        List<Account> listOfAccounts = new List<Account>();
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(), Actual_Locations__c = 15);
        Insert acc;
        
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar56786566@birdeye.com';
        objContact.Phone = '9121189122';
        objContact.mobilePhone = '9122718122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New'));
        //lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        
    }
    
    @isTest
    Public static void testBatch_UpdateCustomerTypeOnAcc(){
        
        list<Opportunity> oppList = new List<Opportunity>();
        Opportunity oppRec = [Select Id, Name,contactId,accountid,Type,StageName,Opportunity_Sales_Segment__c,payment_status__c,onboard_status__c from Opportunity where type ='New Business' LIMIT 1];
        oppRec.Stagename='Closed Won';
        oppRec.payment_status__c='Paid';
        oppRec.onboard_status__c='Skipped';
        oppRec.Docusign_Status__c = 'Completed';
        update oppRec;
        
        Account accRec = [Select Id, Name,Customer_Type__c,Current_Contract_Start_Date__c,accountnumber,PARENTID,Account_Ultimate__c,Test_Account__c from Account where Id =: oppRec.accountid  LIMIT 1];
        accRec.Customer_Type__c = 'Future';
        accRec.Current_Contract_Start_Date__c = System.today().addDays(-5);
        accRec.accountnumber = '21132135';
        update accRec;
        
        Batch_UpdateCustomerTypeOnAcc batch = new Batch_UpdateCustomerTypeOnAcc();
        Database.executeBatch(batch, 25);
    }
    
    @isTest
    Public static void testSchedule_UpdateCustomerTypeOnAcc(){
        list<Opportunity> oppList = new List<Opportunity>();
        Opportunity oppRec = [Select Id, Name,contactId,accountid,Type,StageName,Opportunity_Sales_Segment__c,payment_status__c,onboard_status__c from Opportunity where type ='New Business' LIMIT 1];
        oppRec.Stagename='Closed Won';
        oppRec.payment_status__c='Paid';
        oppRec.onboard_status__c='Skipped';
        oppRec.Docusign_Status__c = 'Completed';
        update oppRec;
        
        Account accRec = [Select Id, Name,Customer_Type__c,Current_Contract_Start_Date__c,accountnumber,PARENTID,Account_Ultimate__c,Test_Account__c from Account where Id =: oppRec.accountid  LIMIT 1];
        accRec.Customer_Type__c = 'Future';
        accRec.Current_Contract_Start_Date__c = System.today().addDays(-5);
        accRec.accountnumber = '21132135';
        update accRec;
        
        Schedule_UpdateCustomerTypeOnAcc scheduler = new Schedule_UpdateCustomerTypeOnAcc();
        String cronExp = '0 0 5 * * ?';
        Test.startTest();
        String jobId = System.schedule('Test Schedule Update Customer Type', cronExp, scheduler);
        Test.stopTest();
    }
    
}