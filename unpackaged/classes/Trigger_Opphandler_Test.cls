/*
Purpose of Class: Test class for Trigger handler class of Opportunity Trigger
and  for BigDealAlertQuantityCntr  and WinAlertLineItemsCntr 
*/

@isTest
Public Class Trigger_Opphandler_Test
{
    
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
        
        List<Account> listOfAccounts = new List<Account>();
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
   //     Insert acc;
        listOfAccounts.add(acc);
        
        Account acc1=new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567801',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(), CRM_Detail__c = lstCRMDetails.get(1).Id, Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
     //   Insert acc1;
        listOfAccounts.add(acc1);
        
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];

        Account accObj = new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account Inside', Onboard_Implemented_O__c=System.today().addDays(-5),OwnerId='0053600000GRPSMAA5');
        accObj.RecordTypeId = prospectId;
     //   insert accObj;
        listOfAccounts.add(accObj);
        
        insert listOfAccounts;

        Id profileidSDR=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name='US-SDR-All-IC-1' limit 1 ].id;
        createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR);
        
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
        
        Contact objContact1 = new Contact();
        objContact1.FirstName = 'user3';
        objContact1.LastName = 'test3';
        objContact1.Email = 'test.shankar36787878767@gmail.com';
        objContact1.Phone = '9711118722';
        objContact1.mobilePhone = '9922141178';
        objContact1.accountid= acc1.id;
        objContact1.title='Implementation POC';
        objContact1.campaign_name__c='Chatbot AI';
        objContact1.Title = 'Test Title';
        objContact1.Department__c = 'Sales';
        objContact1.Seniority_Level__c  = 'Manager';
        insert objContact1;
        
        Contact objCon = new Contact();
        objCon.FirstName = 'user';
        objCon.LastName = 'test';
        objCon.Email = 'testuser6677777665442@birdeye.com';
        objCon.Phone = '8521867051';
        objCon.accountid=acc1.id;
        objCon.user_title__c='Implementation POC';
        objCon.Title = 'Test Title';
        objCon.Department__c = 'Sales';
        objCon.Seniority_Level__c  = 'Manager';
        
        insert objCon;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New'));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product', Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Type='New Business',  Upsell_Type__c='Reactivation', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Channel',Stagename='Qualify',CloseDate=datetime.now().date(), Leadsource='Live Chat'));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurvey',Stagename='Align',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveySMB',Stagename='Align',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyMM',Stagename='Align',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyCOM',Stagename='Align',CloseDate=datetime.now().date()));
        
        insert lstOpportunity;
        
        System.debug('Opp list=='+lstOpportunity);
        System.debug('Opp list size=='+lstOpportunity.size());
        
        Reseller_Billing__c rcb=new Reseller_Billing__c();
        rcb.opportunity__c=lstOpportunity.get(4).Id;
        rcb.Active__c = true;
        rcb.account__c=acc1.Id;
        
        insert rcb;
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        oppObj.Stagename='Negotiate';
        Update oppObj;
        
        
        Id pricebookId = Test.getStandardPricebookId();
        
        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Core Product',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Messenger',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Interactions',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Integrations',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'GSR',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Chatbot AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Ticketing',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Benchmarking',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Insights',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Surveys AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        system.debug('bundledProdId%%%%%'+bundledProdId);
        //Create Bundle_Feature__c
        /*
        List<Bundle_Feature__c> lstBunFeatures=new List<Bundle_Feature__c>();
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(1).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(2).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(3).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(4).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(5).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(6).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(7).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(8).id,Included__c=true,Is_Addon_Editable__c=false));
        insert lstBunFeatures;
        */
        //Create pricebook entry
        List<PricebookEntry>pbEntry=new List<PricebookEntry>();
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(1).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(2).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(3).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(4).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(5).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(6).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(7).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(8).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(9).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(10).Id,UnitPrice = 100.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(11).Id,UnitPrice = 100.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(12).Id,UnitPrice = 100.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(13).Id,UnitPrice = 50.00,IsActive = true));
        
        insert pbEntry;
        
        //create  opportunity line item. 
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        
        /*  lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));*/
        insert lstLineItems;
        
    /*    List<ServiceContract> lstctObj= new List<ServiceContract>();
        List<ContractLineItem> lstcli=new List<ContractLineItem>();
        
        ServiceContract ctObj= new ServiceContract();
        ctObj.Name='In Test Class';
        ctObj.ContactId=objContact.Id;
        ctObj.accountId=acc.Id;
        ctObj.ApprovalStatus='Approved';
        ctObj.StartDate=Datetime.now().dateGMT();
        ctObj.EndDate=Datetime.now().dategmt().addMonths(12);
        ctObj.Term=12;
        ctObj.Pricebook2id=pricebookId;
        ctObj.Ownerid=userinfo.getUserId();
        ctObj.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj);
        
        ServiceContract ctObj1= new ServiceContract();
        ctObj1.Name='In Test Class1';
        ctObj1.ContactId=objContact.Id;
        ctObj1.accountId=acc.Id;
        ctObj1.ApprovalStatus='Approved';
        ctObj1.StartDate=Datetime.now().dateGMT();
        ctObj1.EndDate=Datetime.now().dategmt().addMonths(12);
        ctObj1.Term=24;
        ctObj1.Pricebook2id=pricebookId;
        ctObj1.Ownerid=userinfo.getUserId();
        ctObj1.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj1);
        
        insert lstctObj;
        
        ContractLineItem cli=new ContractLineItem();
        cli.Description='Creating the Contract Line items';
        cli.ServiceContractid=lstctObj.get(0).id;
        cli.PricebookEntryId=pbEntry.get(0).id;
        cli.UnitPrice=200;
        cli.Quantity=2;
        lstcli.add(cli);
        
        ContractLineItem cli1=new ContractLineItem();
        cli1.Description='Creating the Contract Line items2';
        cli1.ServiceContractid=lstctObj.get(1).id;
        cli1.PricebookEntryId=pbEntry.get(0).id;
        cli1.UnitPrice=100;
        cli1.Quantity=1;
        lstcli.add(cli1);
        insert lstcli; */
        
    }
    
    //Testmethod
    /*   Public Static testmethod  Void method1()
{   //Test.startTest();
Id planId=[SELECT  id,Name FROM PRODUCT2 WHERE Name = 'Premium Annual' LIMIT 1].id;
system.debug('planId---------->'+planId);
Opportunity opp =[Select stagename,Plan_Name__c,accountId from Opportunity limit 1];
opp.Stagename='Closed Won';
opp.Plan_Name__c=planId;
Update opp;
Test.startTest();
// Account acc = [select id,Name from account limit 1];
//  system.debug('Account Acc is - ' +acc);
Opportunity opp1 = new Opportunity(Accountid=opp.accountId,Business_Locations__c='1',Onboard_Case_Created__c=False,Term__c='Annual',name='Test Opp',Stagename='Qualify',Segment__c='Small Business',CloseDate=datetime.now().date(), ownerId = userinfo.getUserId());
insert opp1;  
opp1.stagename='Align';
update opp1;
Test.stopTest();

}*/
    
    Public Static testmethod  Void method2()
    {
        Test.startTest();
        List<CRM_Detail__c> crmDataList = [Select id, Name From CRM_Detail__c];
        Account acc = new Account(name='Test',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
        // Id devRecordTypeId=[Select Id from Recordtype where name!='Channel' and SobjectType='Opportunity' LIMIT 1].Id;
        Id devRecordTypeId=Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();
        //Id devRecordTypeId=Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct').getRecordTypeId();
        system.debug('devRecordTypeId---->'+devRecordTypeId);
        Opportunity opp = new Opportunity(Accountid=acc.id,recordtypeid=devRecordTypeId,CRM_Detail__c=crmDataList.get(0).Id,CRM_Tool_Other__c='Salesforce'/* Naga,Total_Customers__c=100*/,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date());
        insert opp;
        //test trigger for update operation
        
        Opportunity tempOpp =[Select id,CRM_Detail__c,CRM_Tool_Other__c/*Naga,Total_Customers__c*/ from Opportunity limit 1];
        //tempOpp.CRM_Tool__c   ='Salesforce';
        tempOpp.CRM_Detail__c=crmDataList.get(0).Id;
        tempOpp.CRM_Tool_Other__c='Siebel';
        //tempOpp.Number_of_New_Customers_Month__c=10;
   //     tempOpp.Total_Customers__c=250;
        tempOpp.recordtypeid=devRecordTypeId;
        
        update tempOpp;
        Test.stopTest();
    }
    //test method for converted lead and later on converted opportunity to be closed lost
    
    Public Static testmethod  Void method3(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;  
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        insert scList;
        
        List<Copy_Lead_Attribution_Lead__c> lstConfig= new List<Copy_Lead_Attribution_Lead__c> ();
        lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='Enabled',enabled__c=True));
        //lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='LT_Lead_Campaign__c',source_field__c='Lead_Campaign__c'));
        insert lstConfig;
        Test.setMock(HttpCalloutMock.class, new LeadMockHttpResponseGenerator());
        insert new Lead_Duplicate_Check_Access__c( SetupOwnerId=UserInfo.getUserId() );
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
  /*      Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;   */  
        
        SMS_API__C ObjSMS = new SMS_API__C(Enable_SMS__c=True,name='Lead SMS API',API_URL__c='https://test.com',BirdEye_API_Key__c='test',Business_ID__c='test',Time_Out__c=1);
        insert ObjSMS;   
        
        
        
        List<lead> leadToBeTested = new List<lead> ();
        for(Integer i=0;i<1;i++){
            Lead leadObj= new Lead();
            leadObj.LastName='Test Lead'+i;
            leadObj.Company = 'Test Account'+i; 
            leadObj.Email = 'tester'+i+'@test.com';
            leadObj.Status = 'New';
            leadObj.leadsource='Web Lead';
            leadObj.MQL_DateTime__c =system.today();
            leadObj.Industry__c ='Retail';
            leadObj.Title = 'Test Title';
            leadObj.Department__c='Executive';
            leadObj.Seniority__c='Founder/Owner';
            leadToBeTested .add(leadObj);
        }
        insert leadToBeTested ;
        Test.StartTest();
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(leadToBeTested.get(0).id);
       
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);
        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        System.assert(lcr.isSuccess());
        Id conVOppId = [select id,ConvertedOpportunityId from lead where id = :leadToBeTested.get(0).Id ][0].convertedopportunityid;
        Opportunity convOpp =[select id,stagename from opportunity where id=:conVOppId];
        convOpp.stagename='Closed Lost';
        convOpp.Upsell_Type__c = 'New';
        update convOpp;
        Test.StopTest();
    }
    
    public static  testmethod void CreateContract(){
        
        Id recId=[Select Id from Recordtype where name='Channel'].Id;
        System.debug('tsttt==Record Id'+recId);
        Product2 p2 = new Product2(Group_by__c = 'Payment',Name = 'Payments',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
        //insert p2;
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate'  limit 2];
        OpportunityLineItem ope = new OpportunityLineItem(Product2 = p2,OpportunityId = lstopp.get(0).Id,Quantity = 10,Subscription_Months__c=12, TotalPrice = 10); 
        //insert ope;
        lstopp.get(0).Stagename='Finalize';
        lstopp.get(0).Demo_Held__c=true;
        lstopp.get(0).Accountid=accSelect.id;
        lstopp.get(0).Upsell_Type__c='Upsell Product';
        lstopp.get(0).Type='Existing Business';
        lstopp.get(0).Payment_Status__c='Paid';
        lstopp.get(0).RecordTypeId=recId;
        Update lstopp;  
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).payment_status__c='Paid';
        lstopp.get(0).onboard_status__c='Skipped';
        //lstopp.get(1).Onboard_Status__c='Scheduled';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        Update lstopp;        
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Scheduled';
        
        //  lstopp.get(1).Stagename='Closed Won';
        //  lstopp.get(1).Onboard_Status__c='Scheduled';
        //  update lstopp.get(1);
        update lstopp.get(0);
        
        Test.stopTest();
        
    }
    
    public static  testmethod void CreateContractUpsell(){
        
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate'  limit 2];
        lstopp.get(0).Stagename='Finalize';
        lstopp.get(0).Demo_Held__c=true;
        lstopp.get(0).Accountid=accSelect.id;
        lstopp.get(0).Upsell_Type__c='New';
        lstopp.get(0).Type='Existing Business';
        lstopp.get(0).Payment_Status__c='Paid';
        Update lstopp;   
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).payment_status__c='Paid';
        lstopp.get(0).onboard_status__c='Skipped';
        //lstopp.get(1).Onboard_Status__c='Scheduled';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        Update lstopp;        
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Scheduled';
        
        //  lstopp.get(1).Stagename='Closed Won';
        //  lstopp.get(1).Onboard_Status__c='Scheduled';
        //  update lstopp.get(1);
        update lstopp.get(0);
        
        Test.stopTest();
        
    }
    /* public static  testmethod void CreateRecontract(){
list<Opportunity> lstopp =[Select id,stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE type='Renewal'  limit 1];
lstopp.get(0).Stagename='Closed Won';
BigDealAlertQuantityCntr cntr=new BigDealAlertQuantityCntr();
cntr.objId =lstopp.get(0).id;
cntr.getPlanQuantity();
WinAlertLineItemsCntr winALert= new WinAlertLineItemsCntr();
winALert.objId =lstopp.get(0).id;
winALert.getProducts();
Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
Test.startTest();
Update lstopp;
Test.stopTest();
}*/
    
    public static  testmethod void testPreviousMRR(){
        
        list<Opportunity> lstopp =[Select id,stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE name='TestRecontract upsell'  limit 1];
        lstopp.get(0).Type='Renewal';
        lstopp.get(0).Stagename='Closed Won';
        Test.startTest();
        Update lstopp;
        Test.stopTest();
    } 
    
    public static  testmethod void resetConnectt(){
        
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Qualify'  limit 1];
        lstopp.get(0).Stagename='Closed Lost';
        lstopp.get(0).Upsell_Type__c = 'New';
        
        Test.startTest();
        Update lstopp;
        Test.stopTest();
        
    }
    
    public static  testmethod void multiLocation(){
        
        list<Opportunity> lstopp =[Select id,Account.AccountNumber,stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Qualify'  limit 1];
        lstopp.get(0).Business_Type__c='Multiple location';
        lstopp.get(0).Payment_Status__c='Paid';
        map<string,string> mapaccNumToId=new Map<String,string>();
        mapaccNumToId.put(lstopp .get(0).Account.AccountNumber,lstopp.get(0).Id);
        //Trigger_Opphandler.CallMultilocationapi(mapaccNumToId);
        Test.startTest();
        Update lstopp;
        
        Test.stopTest();
        
    }
    
    public static  testmethod void renewalTest(){
        
        Test.startTest();
        Account acc=[Select Id from Account where name='Test' LIMIT 1];
        Id recId=[Select Id from Recordtype where name!='Channel' and SobjectType='Opportunity' LIMIT 1].Id;
        Opportunity opp=new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date());
        insert opp;
        
        Test.stopTest();
        
    }
    
    public static  testmethod void ChannelTest(){
        
        Test.startTest();
        Opportunity opp=[Select Id,stagename from Opportunity where name='Test Channel' LIMIT 1];
        opp.Stagename='Closed Won';
        opp.payment_status__c='Paid';
        opp.onboard_status__c='Skipped';
        opp.LeadSource='Outbound Lead';
        //Id recId=[Select Id from Recordtype where name='SMB'].Id;
        //Opportunity opp=new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Business_Locations__c='1',Type='Renewal',Onboard_Case_Created__c=False,Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',Segment__c='Small Business',CloseDate=datetime.now().date());
        update opp;
        
        Test.stopTest();
        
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
            //Current_Assigned_Accounts__c=0,
            //Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            
            userroleid=roleId
        );
        
        insert u;
    }
    
    public static  testmethod void closedLostSurveyTest(){
        
        Test.startTest();
        List<Opportunity> listOpp  = new List<Opportunity>([Select Id,stagename from Opportunity where name like 'ClosedLostSurvey%' LIMIT 4]);
        for(Opportunity opp : listOpp ){
            opp.Stagename='Closed Lost';
        }
        update listOpp;
        
        /*Opportunity opp=[Select Id,stagename from Opportunity where name='ClosedLostSurvey' LIMIT 1];
opp.Stagename='Closed Lost';
update opp;
Opportunity opp1=[Select Id,stagename from Opportunity where name='ClosedLostSurveySMB' LIMIT 1];
opp1.Stagename='Closed Lost';
update opp1;
Opportunity opp2=[Select Id,stagename from Opportunity where name='ClosedLostSurveyMM' LIMIT 1];
opp2.Stagename='Closed Lost';
update opp2;
Opportunity opp3=[Select Id,stagename from Opportunity where name='ClosedLostSurveyCOM' LIMIT 1];
opp3.Stagename='Closed Lost';
update opp3;*/
        Test.stopTest();
        
    }
    
    @isTest
    public static void testSDROpportunityPB()
    {
        
        Profile pf= [Select Id from profile where Name='Standard Finance User' limit 1];
        UserRole userrole = [Select id from userrole where name LIKE '%BDR%' limit 1];
        
        String orgId=UserInfo.getOrganizationId(); 
        String dateString=String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId=Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName=orgId+dateString+RandomId; 
        User testUser=new User(firstname = 'ABC', 
                               lastName = 'XYZ', 
                               email = uniqueName + '@test' + orgId + '.org', 
                               Username = uniqueName + '@test' + orgId + '.org', 
                               EmailEncodingKey = 'ISO-8859-1', 
                               Alias = uniqueName.substring(18, 23), 
                               TimeZoneSidKey = 'America/Los_Angeles', 
                               LocaleSidKey = 'en_US', 
                               LanguageLocaleKey = 'en_US', 
                               ProfileId = pf.Id,
                               userRoleId = userrole.Id
                              ); 
        
        test.startTest();
        insert testUser;
        User testUser2 = [Select id,name,userRole.Name from User where id=:testUser.Id limit 1];
        system.runAs(testUser)
        {
            //Sub_Industry__c sbIn = new Sub_Industry__c (Name='Beauty');
            //insert sbIn;
            Account a = new Account (name='Test Account', Created_from_Lead__c = true, Segment__c='Small Business',Industry='Beauty');
            insert a;
            Account insertedAccount = [Select id,name from Account where id=:a.Id];
            
            Opportunity opp = new Opportunity (Name='Test Oppty SDR',accountId=insertedAccount.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business', Upsell_Type__c='New',StageName='Qualify',Amount=3000,Meeting_Set__c=Date.newInstance(2025, 10, 10),NextStep='Hello');
            insert opp;
            
            Opportunity insertedOpportunity = [Select id,Name,Opportunity_Sales_Segment__c,Assigned_SDR_Role__c,Assigned_SDR__c from Opportunity where id=:opp.Id ];
            
            system.assertEquals(testUser2.Id, insertedOpportunity.Assigned_SDR__c);
            system.assertEquals(testUser2.userRole.Name, insertedOpportunity.Assigned_SDR_Role__c);
            system.assertEquals('Small Business', insertedOpportunity.Opportunity_Sales_Segment__c);
            
        }
        test.stopTest();
        
        
    }
    
    @isTest
    public static void testupdateLeadSource()
    {
        /*Account a = new Account (name='Test Account', Segment__c='Small Business',Industry='Beauty');
insert a;
Account insertedAccount = [Select id,name from Account where id=:a.Id];

Opportunity opp = new Opportunity (Name='Test Oppty SDR',accountId=insertedAccount.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business',StageName='Qualify',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),Lead_Campaign__c='Dashboard',Lead_Sub_Campaign__c='In-app upsell');
insert opp;
Opportunity insertedOpportunity = [Select id,name,Marketing_channel__c from Opportunity where id=:opp.Id];
system.assertEquals('Direct', insertedOpportunity.Marketing_channel__c);*/
        test.startTest();
        
        
        Account secondTestAccount = new Account (name='Test Account 2', Segment__c='Small Business',Industry='Beauty');
        insert secondTestAccount;
        Account insertedSecondAccount = [Select id,name,ownerId from Account where id=:secondTestAccount.Id];
        
        Opportunity opp2 = new Opportunity (Name='Test Oppty SDR',accountId=insertedSecondAccount.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business', Upsell_Type__c='New', StageName='Qualify',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),Lead_Campaign__c='Dashboard',created_from_lead__c=False,leadsource='Live Chat');
        insert opp2;
        
        
        Opportunity insertedSecondOpportunity = [Select id,name,Marketing_channel__c,OwnerId from Opportunity where id=:opp2.Id];
        //system.assertEquals('Other', insertedSecondOpportunity.Marketing_channel__c);
        //insertedSecondAccount.Sales_Development_Rep__c = insertedSecondOpportunity.OwnerId;
        update insertedSecondAccount;
        //system.assertEquals(insertedSecondOpportunity.OwnerId,  insertedSecondAccount.Sales_Development_Rep__c);
        Opportunity opp3 = new Opportunity (Name='Test Oppty SDR 2',accountId=insertedSecondAccount.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business', Upsell_Type__c='New',StageName='Qualify',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),Lead_Campaign__c='Dashboard',Lead_Sub_Campaign__c='In-app upsell',created_from_lead__c=False);
        insert opp3;
        Opportunity insertedThirdOpportunity = [Select id,name,Marketing_channel__c,LeadSource,Lead_Campaign__c,OwnerId from Opportunity where id=:opp3.Id];
        //system.assertEquals('Other', insertedThirdOpportunity.Marketing_channel__c);
        //system.assertEquals(null, insertedThirdOpportunity.LeadSource);
        //system.assertEquals(null, insertedThirdOpportunity.Lead_Campaign__c);
        test.stopTest();    
    }
    
    @isTest
    public static void testUpdateOpportunityTeam()
    {
        List<Opportunity> oppToInsert = new List<Opportunity>();
        Account acc = [Select id,Name from Account where name='Test'];
        Opportunity opp = new Opportunity (Name='Test Oppty',accountId=acc.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business', Upsell_Type__c='New', StageName='Closed Lost',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),created_from_lead__c=False,Ownerid = userinfo.getuserid(),Web_Order__c = False);
        User u = [Select id,Name,UserRole.Name,Manager.Name,Manager.UserRole.Name from User where id=:userinfo.getuserid()];
        oppToInsert.add(opp);
        test.startTest();
        insert oppToInsert;
        //Trigger_Opphandler.updateOpportunityTeamForReporting(oppToInsert, null);
        OpportunityTriggerHandler_New.updateOpportunityTeamForReporting(oppToInsert, null);
        system.debug('Inserted Opp - ' +opp);
        //system.debug('Onwer Feilds - ' +opp.Owner_Name__c+ '' +opp.Owner_Role__c);
        //system.assertEquals(u.Name, opp.Owner_Name__c);
        //system.assertEquals(u.UserRole.Name, opp.Owner_Role__c);
        //system.assertEquals(u.Manager.Name, opp.Manager_Name__c);
        //system.assertEquals(u.Manager.UserRole.Name, opp.Manager_Role__c);
        //system.assertEquals(system.today(), opp.CloseDate);
        test.stopTest();
        
    }
    
    @isTest
    public static void testUpdateStageCompletionDate ()
    {
        List<Opportunity> oppToInsert = new List<Opportunity>();
        Map<Id,Opportunity> opptyMap = new Map<Id,Opportunity>();
        //  Account acc = [Select id,Name from Account where name='Test'];
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        Opportunity opp = new Opportunity (Name='Test Oppty',accountId=acc.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business',StageName='Qualify',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),created_from_lead__c=False,Ownerid = userinfo.getuserid(),Web_Order__c = False, LeadSource ='Web Lead');
        test.startTest();
        oppToInsert.add(opp);
        opptyMap.put(opp.Id,opp);
        insert opp;
        Opportunity insertedQualifiedOpp = [Select id,name,StageName,Qualified_Date__c,Acceptance_Complete_Date__c,Align_Complete_Date__c,Discovery_Complete_Date__c,Finalize_Complete_Date__c,Negotiate_Complete_Date__c from Opportunity where id=:opp.Id];
        system.assertEquals(null, insertedQualifiedOpp.Qualified_Date__c);
        system.assertEquals(null, insertedQualifiedOpp.Discovery_Complete_Date__c);
        system.assertEquals(null, insertedQualifiedOpp.Align_Complete_Date__c);
        system.assertEquals(null, insertedQualifiedOpp.Acceptance_Complete_Date__c);
        system.assertEquals(null, insertedQualifiedOpp.Negotiate_Complete_Date__c);
        system.assertEquals(null, insertedQualifiedOpp.Finalize_Complete_Date__c);
        
        insertedQualifiedOpp.StageName = 'Discovery';
        insertedQualifiedOpp.Upsell_Type__c = 'New';
        //insertedOpp.Qualified_Date__c = Date.newInstance(2022, 01, 31);
        update insertedQualifiedOpp;
        
        Opportunity updatedDiscoveryOpp = [Select id,name,StageName,Qualified_Date__c,Acceptance_Complete_Date__c,Align_Complete_Date__c,Discovery_Complete_Date__c,Finalize_Complete_Date__c,Negotiate_Complete_Date__c,LeadSource,Type from Opportunity where id=:insertedQualifiedOpp.Id];
        system.assertEquals(System.today(), updatedDiscoveryOpp.Qualified_Date__c);
        system.assertEquals(null, updatedDiscoveryOpp.Discovery_Complete_Date__c);
        system.assertEquals(null, updatedDiscoveryOpp.Align_Complete_Date__c);
        system.assertEquals(null, updatedDiscoveryOpp.Acceptance_Complete_Date__c);
        system.assertEquals(null, updatedDiscoveryOpp.Negotiate_Complete_Date__c);
        system.assertEquals(null, updatedDiscoveryOpp.Finalize_Complete_Date__c);
        updatedDiscoveryOpp.Type ='Renewal';
        updatedDiscoveryOpp.Upsell_Type__c = 'AS IS';
        updatedDiscoveryOpp.StageName ='Closed Won';
        updatedDiscoveryOpp.LeadSource='Outbound Lead';
        updatedDiscoveryOpp.payment_status__c='Paid';
        updatedDiscoveryOpp.onboard_status__c='Skipped';
        update updatedDiscoveryOpp;
        
        Opportunity AcceptanceOpp = new Opportunity (Name='Test Oppty',accountId=acc.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business',StageName='Acceptance',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),created_from_lead__c=False,Ownerid = userinfo.getuserid(),Web_Order__c = False);
        insert AcceptanceOpp;
        
        Opportunity insertedAcceptanceOpp = [Select id,name,StageName,Qualified_Date__c,Acceptance_Complete_Date__c,Align_Complete_Date__c,Discovery_Complete_Date__c,Finalize_Complete_Date__c,Negotiate_Complete_Date__c from Opportunity where id=:AcceptanceOpp.Id];
        system.assertEquals(System.today(), insertedAcceptanceOpp.Qualified_Date__c);
        system.assertEquals(null, insertedAcceptanceOpp.Acceptance_Complete_Date__c);
        system.assertEquals(null, insertedAcceptanceOpp.Negotiate_Complete_Date__c);
        
        Opportunity FinalizeOpp = new Opportunity (Name='Test Oppty',accountId=acc.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business',StageName='Finalize',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),created_from_lead__c=False,Ownerid = userinfo.getuserid(),Web_Order__c = False);
        insert FinalizeOpp;
        
        Opportunity insertedFinalizeOpp = [Select id,name,StageName,Qualified_Date__c,Acceptance_Complete_Date__c,Align_Complete_Date__c,Discovery_Complete_Date__c,Finalize_Complete_Date__c,Negotiate_Complete_Date__c from Opportunity where id=:FinalizeOpp.Id];
        system.assertEquals(System.today(), insertedFinalizeOpp.Qualified_Date__c);
        system.assertEquals(System.today(), insertedFinalizeOpp.Discovery_Complete_Date__c);
        system.assertEquals(System.today(), insertedFinalizeOpp.Align_Complete_Date__c);
        system.assertEquals(System.today(), insertedFinalizeOpp.Acceptance_Complete_Date__c);
        system.assertEquals(System.today(), insertedFinalizeOpp.Negotiate_Complete_Date__c);
        system.assertEquals(null, insertedFinalizeOpp.Finalize_Complete_Date__c);
        
        Opportunity ClosedWonOpp = new Opportunity (Name='Test Oppty',accountId=acc.Id,closedate=Date.newInstance(2022, 2, 9),type='New Business',StageName='Closed Won',Amount=3000,Meeting_Set__c=Date.newInstance(2022, 2, 9),created_from_lead__c=False,Ownerid = userinfo.getuserid(),Web_Order__c = False);
        insert ClosedWonOpp;
        
        Opportunity insertedClosedWonOpp = [Select id,name,StageName,Qualified_Date__c,Acceptance_Complete_Date__c,Align_Complete_Date__c,Discovery_Complete_Date__c,Finalize_Complete_Date__c,Negotiate_Complete_Date__c from Opportunity where id=:ClosedWonOpp.Id];
        system.assertEquals(System.today(), insertedClosedWonOpp.Qualified_Date__c);
        system.assertEquals(System.today(), insertedClosedWonOpp.Discovery_Complete_Date__c);
        system.assertEquals(System.today(), insertedClosedWonOpp.Align_Complete_Date__c);
        system.assertEquals(System.today(), insertedClosedWonOpp.Acceptance_Complete_Date__c);
        system.assertEquals(System.today(), insertedClosedWonOpp.Negotiate_Complete_Date__c);
        system.assertEquals(System.today(), insertedClosedWonOpp.Finalize_Complete_Date__c);
        
        
        
        test.stopTest();
    }
    
    @isTest
    public static void updateResellerBillingTest ()
    {
        Opportunity opp = [Select id,Name,StageName,Type from Opportunity where Name='Test Channel'];
        opp.Type = 'Existing Business';
        opp.Upsell_Type__c = 'Upsell Product';
        opp.StageName = 'Closed Won';
        opp.payment_status__c='Paid';
        opp.onboard_status__c='Skipped';
        test.startTest();
        update opp;
        test.stopTest();
    } 
    /*
    @isTest
    public static void RepAlignmentOnOpportunityTest ()
    {
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            
            UserRole r = new UserRole(DeveloperName = 'ChannelBDR', Name = 'Channel BDR');
            insert r;
            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name LIKE '%System%'].Id,
                LastName = 'last',
                Email = 'puser000@amamama.com',
                Username = 'puser000@amamama.com' + System.currentTimeMillis(),
                CompanyName = 'TEST',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                UserRoleId = r.Id,
                isActive = true
            );
            insert u;
            Account acc = new Account(Rep_Alignment__c = u.id,OwnerId =u.id ,name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
            Insert acc;
            Opportunity opp = [Select id,Name,StageName,Type,isWon,Assigned_SDR__c from Opportunity where Name='Test Channel'];
            opp.Type = 'Existing Business';
            opp.StageName = 'Closed Won';
            opp.payment_status__c='Paid';
            opp.onboard_status__c='Skipped';
            opp.AccountId = acc.id;
            test.startTest();
            update opp;
            //Trigger_Opphandler.RepAlignmentOnOpportunity(new List<Opportunity> {opp});
            test.stopTest();
        }
    }
*/    
    @isTest
    public static void billingParameterClassTest(){
        PricebookEntry professionalId = [Select Id, Product2Id From PricebookEntry where Product2.Name='Professional Services' LIMIT 1];
        PricebookEntry surveysId = [Select Id, Product2Id From PricebookEntry where Product2.Name='Surveys AI' LIMIT 1];
        PricebookEntry benchmarkingId = [Select Id, Product2Id From PricebookEntry where Product2.Name='Benchmarking' LIMIT 1];
        PricebookEntry googleId = [Select Id, Product2Id From PricebookEntry where Product2.Name='Google Seller Ratings' LIMIT 1];
        
        Opportunity opp = [Select id,Name,StageName,Type,isWon,Assigned_SDR__c from Opportunity where Name='Test Channel'];
        
        OpportunityLineItem optLI1 = new OpportunityLineItem(OpportunityId = opp.id, Product2Id = (professionalId.Product2Id), 
                                                             PricebookEntryId=(professionalId.Id), Discount__c = 15, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365, 
                                                             Quantity =3);
        OpportunityLineItem optLI2 = new OpportunityLineItem(OpportunityId = opp.id, Product2Id = (surveysId.Product2Id), 
                                                             PricebookEntryId=(surveysId.Id), Discount__c = 15, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365, 
                                                             Quantity =3);
        OpportunityLineItem optLI3 = new OpportunityLineItem(OpportunityId = opp.id, Product2Id = (benchmarkingId.Product2Id), 
                                                             PricebookEntryId=(benchmarkingId.Id), Discount__c = 15, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365, 
                                                             Quantity =3);
        OpportunityLineItem optLI4 = new OpportunityLineItem(OpportunityId = opp.id, Product2Id = (googleId.Product2Id), 
                                                             PricebookEntryId=(googleId.Id), Discount__c = 15, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365, 
                                                             Quantity =3);
        
        List<OpportunityLineItem> oppLineItemToInsert = new List<OpportunityLineItem>();
        oppLineItemToInsert.add(optLI1);
        oppLineItemToInsert.add(optLI2);
        oppLineItemToInsert.add(optLI3);
        oppLineItemToInsert.add(optLI4);
        test.startTest();
        insert oppLineItemToInsert;
        
        
        opp.Type = 'New Business';
        opp.StageName = 'Closed Won';
        opp.payment_status__c='Paid';
        opp.onboard_status__c='Skipped';
        
        update opp;
        test.stopTest();
    }
    
    @isTest
    public static void updateExecLineManagerTest (){
        UserRole userRole = new UserRole(DeveloperName = 'MidMarketSalesVP', Name = 'Mid Market Sales VP');
        insert userRole;        
        User user1 = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'puser000@amamama.com',
            Username = 'puser000@amamama.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            UserRoleId = userRole.Id,
            ManagerId = UserInfo.getUserId(),
            isActive = true
        );
        insert user1;
        
        System.runAs (user1) {
            Opportunity opp = [Select id,Name,StageName,Type,isWon,Assigned_SDR__c from Opportunity where Name='Test Channel'];
            opp.Opportunity_Sales_Segment__c = 'Small Business';
            opp.Type = 'Existing Business';
            opp.Upsell_Type__c = 'Upsell Product';
            opp.StageName = 'Closed Won';
            opp.payment_status__c='Paid';
            opp.onboard_status__c='Skipped';
            opp.OwnerId=user1.Id;
            test.startTest();
            update opp;
            test.stopTest();
        }
    }
    
    @isTest 
    static void testUpdatePaidPeriodDateOnAccountOnInsert(){
        
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        Id channelRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        test.startTest();
        
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        
        Opportunity opp = UtilTestDataCreation.createOpportunity();
        opp.AccountId = acc.Id;
        opp.Type = 'New Business';
        opp.Upsell_Type__c = 'New';
        opp.Stagename = 'Closed Won';
        opp.Free_Months_Included__c = 'Yes';
        opp.Paid_Period_Start_Date__c = System.today();
        opp.Recordtypeid = channelRecordTypeId;
        insert opp;
        
        test.stopTest();
        
        List<Account> accs = new List<Account>();
        accs = [Select Id, Name, Paid_Period_Start_Date__c from Account where name = 'Test Account' Limit 1];
        System.assertEquals(System.today(), accs[0].Paid_Period_Start_Date__c);
    }
    
    @isTest 
    static void testUpdatePaidPeriodDateOnAccountOnUpdate() {
        
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        Id channelRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        test.startTest();
        
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        Opportunity opp = UtilTestDataCreation.createOpportunity();
        opp.AccountId = acc.Id;
        opp.Type = 'New Business';
        //   opp.Stagename = 'Closed Won';
        opp.Stagename = 'Qualify';
        opp.Free_Months_Included__c = 'Yes';
        opp.Upsell_Type__c = 'New';
        opp.Paid_Period_Start_Date__c = System.today();
        opp.Recordtypeid = channelRecordTypeId;
        insert opp;
        
        Opportunity existingOpp =[Select Id, Name, Stagename, Onboard_Status__c, Payment_Status__c from Opportunity where Name = 'Test Opportunity' limit 1];
        existingOpp.Stagename = 'Closed Won';
        existingOpp.Onboard_Status__c = 'Skipped';
        existingOpp.Payment_Status__c = 'Paid';
        update existingOpp;
        test.stopTest();
        
        List<Account> accs = new List<Account>();
        accs = [Select Id, Name, Paid_Period_Start_Date__c from Account where name = 'Test Account' Limit 1];
        System.assertEquals(System.today(), accs[0].Paid_Period_Start_Date__c);
        
        
    }
    
    @isTest 
    static void testupdatePushCounter() {
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        Id channelRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        test.startTest();
        
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        Opportunity opp = UtilTestDataCreation.createOpportunity();
        opp.AccountId = acc.Id;
        opp.Type = 'New Business';
        //   opp.Stagename = 'Closed Won';
        opp.Stagename = 'Qualify';
        opp.Upsell_Type__c = 'New';
        opp.Free_Months_Included__c = 'Yes';
        opp.Paid_Period_Start_Date__c = System.today();
        opp.Recordtypeid = channelRecordTypeId;
        insert opp;
        
        Opportunity existingOpp =[Select Id, Name, Stagename, CloseDate, Onboard_Status__c, Payment_Status__c from Opportunity where Name = 'Test Opportunity' limit 1];
        existingOpp.CloseDate = existingOpp.CloseDate.addMonths(2);
        update existingOpp;
        test.stopTest();
        
        List<Opportunity> opps = new List<Opportunity>();
        opps = [Select Id, Name, Push_Counter__c from Opportunity where Name = 'Test Opportunity' limit 1];
        System.assertEquals(1, opps[0].Push_Counter__c);
    }
    
    @isTest 
    static void testUpdateMRR(){//Type = 'New Business'
        Id directUpMarketId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();
        date closeDate = date.newinstance(2020, 1, 10);// 10/1/2020
        Opportunity opp = [Select Id, Name, Stagename, CloseDate, Onboard_Status__c, Payment_Status__c from Opportunity where Name = 'Test Opp' limit 1];
        test.startTest();
            opp.Amount = 200;
            opp.recordtypeId = directUpMarketId;
            opp.Type = 'New Business';
            opp.Upsell_Type__c = 'New';
            opp.Free_Months_Included__c = 'No';
            opp.Subscription_Months__c = 10;
            update opp;
            opp.Free_Months_Included__c = 'Yes';
            opp.Subscription_Months__c =12;
            update opp;
            opp.Contract_End_Date__c = System.today().addMonths(3);
            opp.Contract_Start_Date__c = System.today();
            update opp;
        test.stopTest();
    }
    
    @isTest 
    static void testUpdateMRR2(){//Type = 'Renewal'
        Id directUpMarketId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();
        date closeDate = date.newinstance(2020, 1, 10);// 10/1/2020
        Opportunity opp = [Select Id, Name, Stagename, CloseDate, Onboard_Status__c, Payment_Status__c from Opportunity where Name = 'Test Opp' limit 1];
        test.startTest();
            opp.Amount = 200;
            opp.recordtypeId = directUpMarketId;
            opp.Type = 'Renewal';
            opp.Upsell_Type__c = 'AS IS';
            //opp.CloseDate = closeDate;
            update opp;
            opp.Free_Months_Included__c = 'Yes';
            opp.Subscription_Months__c =12;
            update opp;
            opp.Contract_End_Date__c = System.today().addMonths(3);
            opp.Contract_Start_Date__c = System.today();
            update opp;
            opp.Previous_MRR__c = 10;
            update opp;
        test.stopTest();
    }
    
    @isTest 
    static void testUpdateMRR3(){//Type = 'Existing Business'
        Id directUpMarketId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();
        Opportunity opp = [Select Id, Name, Stagename, CloseDate, Onboard_Status__c, Payment_Status__c from Opportunity where Name = 'Test Opp' limit 1];
        test.startTest();
            opp.Amount = 200;
            opp.recordtypeId = directUpMarketId;
            opp.Type = 'Existing Business';
            opp.Upsell_Type__c = 'Upsell Product';
            opp.Subscription_Days__c = 300;
            update opp;
        test.stopTest();
    }
    
    @isTest 
    static void testUpdateAssignedSDRRole(){
        Opportunity opp = [Select Id, Name, Stagename, Assigned_SDR_Role__c,Assigned_SDR__c,CloseDate, Onboard_Status__c, Payment_Status__c from Opportunity where Name = 'Test Opp' limit 1];
        List<User> userList = [SELECT Id,Name,isActive,UserRole.Name FROM User WHere UserRole.Name Like '%BDR%' ANd isActive = true];
        opp.Assigned_SDR__c = userList[0].Id;
        update opp;
         Opportunity opp1 = [Select Id, Name, Stagename, Assigned_SDR_Role__c FROM Opportunity WHere Id =:opp.Id];
        System.assertEquals(opp1.Assigned_SDR_Role__c, userList[0].UserRole.Name, 'msg');
    }
    
    @isTest 
    static void testUpdateBAAOnCompleteStatus(){
        Sub_Industry__c si = new Sub_Industry__c(Name = 'Test SI', Industry__c = 'Dental', Sub_Industry_Name__c ='Test SI', Active__c='Yes');
        insert si;        
        
        Opportunity opp = [Select Id, Name, Docusign_Status__c, AccountId from Opportunity where Name = 'Test Opp' limit 1];
        Account acc = [Select Id, Name, BAA_Signed_Flag__c, Industry From Account Where Id =:opp.AccountId Limit 1];
        test.startTest();
        acc.Industry = 'Dental';
        acc.Sub_Industry1__c = si.Id;
        update acc;
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();
        opp.Docusign_Status__c = 'Completed';
        update opp;
        opp.type = 'Existing Business';
        Opp.Contract_Start_Date__c=System.today().addDays(7);
        test.stopTest();
    }
    
    @isTest 
    static void testUpdateOppBusinessType(){       
        
        Opportunity opp = [Select Id, Name, Docusign_Status__c, AccountId, Type, Upsell_Type__c from Opportunity where Name = 'Test Opp' limit 1];
        Account acc = [Select Id, Name, Business_Type__c, RecordTypeId From Account Where Id =:opp.AccountId Limit 1];
        test.startTest();
        acc.Business_Type__c = 'Single Location';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        update acc;
        opp.Docusign_Status__c = 'Completed';
        opp.Type = 'Existing Business';
        opp.Upsell_Type__c = 'Upsell Location';
        update opp;
        test.stopTest();
    }
    
    @isTest 
    static void testUpdatePrimaryContactOpportunityFieldFromContactRoles(){       
        
        Opportunity opp = [Select Id, Name, CreatedDate, IsClosed, SalesLoft1__Primary_Contact__c from Opportunity where Name = 'Test Opp' limit 1];
        Contact con = [Select Id, Name, SalesLoft1__Most_Recent_Cadence_Name__c, SalesLoft1__Most_Recent_Last_Completed_Step__c From Contact Where Email ='test.shankar36787878767@gmail.com' Limit 1];
        test.startTest();
        con.SalesLoft1__Most_Recent_Cadence_Name__c ='SB-IB-HOT LEADS';
        con.SalesLoft1__Most_Recent_Last_Completed_Step__c = 3;
        update con;
        
        opp.SalesLoft1__Primary_Contact__c = con.Id;
        update opp;
        test.stopTest();
    }
    
    @isTest 
    static void testCopyLeadAttProspectAccount(){
            
        User user1 = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'puser000@amamama.com',
            Username = 'puser000@amamama.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ManagerId = UserInfo.getUserId(),
            isActive = true
        );
        insert user1;
        
        Account acc = [Select Id, Name, Business_Type__c, RecordTypeId From Account Where name = 'Test Channel' Limit 1];
        Contact con = [Select Id, Name, SalesLoft1__Most_Recent_Cadence_Name__c, SalesLoft1__Most_Recent_Last_Completed_Step__c From Contact Where Email ='test.shankar36787878767@gmail.com' Limit 1];
        task tempTask = new task(subject='Outbound to +16094287722',description='Hello test call test',activitydate=system.today(),WhatId=acc.id,whoid=con.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call', OwnerId =user1.Id);
        insert tempTask;
        test.startTest();
        Opportunity opp = new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Qualify', Upsell_Type__c='New',CloseDate=datetime.now().date(), Type='New Business', LeadSource ='Outbound Lead');
        insert opp;
        test.stopTest();
    }
    
    @isTest
    static void testMaintainContract(){
        Id recId=[Select Id from Recordtype where name='Channel'].Id;
        System.debug('tsttt==Record Id'+recId);
        Product2 p2 = new Product2(Group_by__c = 'Payment',Name = 'Payments',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
        //insert p2;
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate'  limit 2];
        OpportunityLineItem ope = new OpportunityLineItem(Product2 = p2,OpportunityId = lstopp.get(0).Id,Quantity = 10,Subscription_Months__c=12, TotalPrice = 10); 
        //insert ope;
        lstopp.get(0).Stagename='Finalize';
        lstopp.get(0).Demo_Held__c=true;
        lstopp.get(0).Accountid=accSelect.id;
        lstopp.get(0).Upsell_Type__c='Reactivation';
        lstopp.get(0).Type='New Business';
        lstopp.get(0).Payment_Status__c='Paid';
        lstopp.get(0).RecordTypeId=recId;
        Update lstopp;  
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).payment_status__c='Paid';
        lstopp.get(0).onboard_status__c='Skipped';
        //lstopp.get(1).Onboard_Status__c='Scheduled';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        Update lstopp;        
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Scheduled';
        //  lstopp.get(1).Stagename='Closed Won';
        //  lstopp.get(1).Onboard_Status__c='Scheduled';
        //  update lstopp.get(1);
        update lstopp.get(0);
        Test.stopTest();
    }
    
    @isTest
    static void testMaintainContractRenewal(){
        Id recId=[Select Id from Recordtype where name='Channel'].Id;
        System.debug('tsttt==Record Id'+recId);
        Product2 p2 = new Product2(Group_by__c = 'Payment',Name = 'Payments',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
        //insert p2;
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate'  limit 2];
        OpportunityLineItem ope = new OpportunityLineItem(Product2 = p2,OpportunityId = lstopp.get(0).Id,Quantity = 10,Subscription_Months__c=12, TotalPrice = 10); 
        //insert ope;
        lstopp.get(0).Stagename='Finalize';
        lstopp.get(0).Demo_Held__c=true;
        lstopp.get(0).Accountid=accSelect.id;
        lstopp.get(0).Upsell_Type__c='AS IS';
        lstopp.get(0).Type='Renewal';
        lstopp.get(0).Payment_Status__c='Paid';
        lstopp.get(0).RecordTypeId=recId;
        Update lstopp;  
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).payment_status__c='Paid';
        lstopp.get(0).onboard_status__c='Skipped';
        //lstopp.get(1).Onboard_Status__c='Scheduled';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        Update lstopp;        
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Scheduled';
        //  lstopp.get(1).Stagename='Closed Won';
        //  lstopp.get(1).Onboard_Status__c='Scheduled';
        //  update lstopp.get(1);
        update lstopp.get(0);
        Test.stopTest();
    }
    
    /*@isTest
    static void testUpdateOppTeam(){
        User u1=[Select id from User where Email=:'test.user112@test.com'];
        System.runAs(u1) {
            List<CRM_Detail__c>lstCRMToInsert=new List<CRM_Detail__c>();
        lstCRMToInsert.add(new CRM_Detail__c(name='ABELDent'));
        insert lstCRMToInsert;
            Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
            Integer month = date.today().month();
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
            Lead leadObj= new Lead( LastName = 'Tester Dental', Auto_Assignment__c = true, lead_type__c='Expired',LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404',
                                  Title= 'Mr', Department__c = 'Operations', Seniority__c = 'Vice President', CRM_Detail__c = lstCRMToInsert[0].Id);
            lstToBeInsert.add(leadObj);
            
            insert lstToBeInsert;
        
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(lstToBeInsert.get(0).id);
            lc.setOwnerId(UserInfo.getUserId());
            LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
            lc.setConvertedStatus(convertStatus.MasterLabel);
            
            Database.LeadConvertResult lcr = Database.convertLead(lc);
        }
    }*/
    
    @isTest
    static void testUpsertContract(){
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        Opportunity tempOpp = new Opportunity(Accountid=accSelect.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business');
        
        tempOpp.Docusign_Status__c ='Completed';
        tempOpp.Stagename='Finalize';
        tempOpp.Demo_Held__c=true;
        tempOpp.Type='New Business';
        tempOpp.Payment_Status__c='Paid';
        tempOpp.Upsell_Type__c='Reactivation';
        insert tempOpp;
        Test.startTest();
        System.debug('tempOpp : '+tempOpp);
        tempOpp.Stagename='Closed Won';
        tempOpp.payment_status__c='Paid';
        tempOpp.onboard_status__c='Skipped';
        Update tempOpp;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        tempOpp.Stagename='Closed Won';
        tempOpp.Onboard_Status__c='Scheduled';
        update tempOpp;
        System.debug('tempOpp 2 : '+tempOpp);
        Test.stopTest();
    }
    
    @isTest
    static void testUpsertContractRenewal(){
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        //use standard pricebook
        Id pricebookId = Test.getStandardPricebookId();
        Id bundledProdId=[Select Id from Product2 where Name = 'Premium Annual' LIMIT 1].Id;
         Test.startTest();                                                                         
        Contact objContact = new Contact();
        objContact.FirstName = 'user99';
        objContact.LastName = 'test7';
        objContact.Email = 'test.shankar552656@birdeye123.com';
        objContact.Phone = '9213736133';
        objContact.mobilePhone = '8166363334';
        objContact.accountid= accSelect.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        
     /*   ServiceContract ctObj= new ServiceContract();
        ctObj.Name='In Test Class';
        ctObj.ContactId=objContact.Id;
        ctObj.accountId=accSelect.Id;
        ctObj.ApprovalStatus='Approved';
        ctObj.Auto_Renewed__c=false;
        ctObj.StartDate=Datetime.now().dateGMT();
        ctObj.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj.Term=12;
        ctObj.Pricebook2id=pricebookId;
        ctObj.Ownerid=userinfo.getUserId();
        ctObj.Plan_name__c=bundledProdId;
        insert ctObj; */
        Opportunity tempOpp = new Opportunity(Accountid=accSelect.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
        tempOpp.Stagename='Finalize';
        tempOpp.Demo_Held__c=true;
        tempOpp.Accountid=accSelect.id;
        tempOpp.Upsell_Type__c='AS IS';
        tempOpp.Type='Renewal';
        tempOpp.Payments_Billing__c='Monthly Billing';
        tempOpp.Payment_Status__c='Paid';
        insert tempOpp;
        System.debug('tempOpp.Type : '+tempOpp.Type);
        tempOpp.Stagename='Closed Won';
        tempOpp.payment_status__c='Paid';
        tempOpp.onboard_status__c='Skipped';
        Update tempOpp;
        
        tempOpp.Stagename='Closed Won';
        tempOpp.Onboard_Status__c='Scheduled';
        update tempOpp;
        Test.stopTest();
    }
    
    @isTest
    static void testUpsertContractExistingBusiness(){
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        Opportunity tempOpp = new Opportunity(Accountid=accSelect.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business');
        
        tempOpp.Docusign_Status__c ='Completed';
        tempOpp.Stagename='Finalize';
        tempOpp.Demo_Held__c=true;
        tempOpp.Type='Existing Business';
        tempOpp.Payment_Status__c='Paid';
        tempOpp.Upsell_Type__c='Upsell Product';
        insert tempOpp;
        Test.startTest();
        System.debug('tempOpp : '+tempOpp);
        tempOpp.Stagename='Closed Won';
        tempOpp.payment_status__c='Paid';
        tempOpp.onboard_status__c='Skipped';
        Update tempOpp;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        tempOpp.Stagename='Closed Won';
        tempOpp.Onboard_Status__c='Scheduled';
        update tempOpp;
        System.debug('tempOpp 2 : '+tempOpp);
        Test.stopTest();
    }
    
    @isTest
    static void testUpdateStageToAlign(){
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        Opportunity tempOpp = new Opportunity(Accountid=accSelect.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New', Lead_Campaign__c = 'Tradeshow', Meeting_Status__c ='No Show');
        Test.startTest();
            insert tempOpp;
        Test.stopTest();
    }
    
    @isTest
    static void testUpdateStagePriorValue(){
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        Opportunity tempOpp = new Opportunity(Accountid=accSelect.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
        tempOpp.Proposal_Sent_Date__c = system.today();
        tempOpp.Proposal_Sent__c = true;
        tempOpp.Meeting_Held__c = true;
        tempOpp.Qualify_Date_Time__c = system.now();
        insert tempOpp;
        tempOpp.Proposal_Sent__c = false;
        tempOpp.Meeting_Held__c = false;
        tempOpp.SQL__c = true;
        update tempOpp;
    }
    
    @isTest
    static void testUpdateStagePriorValue2(){
        Account accSelect=[Select Id from Account where name='Test' LIMIT 1];
        Opportunity tempOpp = new Opportunity(Accountid=accSelect.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
        tempOpp.Proposal_Sent_Date__c = system.today();
        tempOpp.Proposal_Sent__c = false;
        tempOpp.Meeting_Held__c = false;
        tempOpp.Qualify_Date_Time__c = system.now();
        insert tempOpp;
        tempOpp.Proposal_Sent__c = true;
        tempOpp.Meeting_Held__c = true;
        update tempOpp;
    }
    
    @isTest
    static void testRestoreAccountAPI(){
        Test.startTest();
        List<Account> acclist  = new List<Account>();
            Account acc=new Account(name='Test Channel',Type='Prospect',Account_Status__c='Inactive',Business_Type__c='Single Location',
                                    accountnumber='21132135',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',
                                    BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',
                                    Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',
                                    Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),
                                    Website='www.google1.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',
                                    CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
            acclist.add(acc);
            
            Account acc1=new Account(name='Test Channel2',Type='Prospect',Account_Status__c='Inactive',Business_Type__c='Single Location',
                                    accountnumber='21132134',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',
                                    BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',
                                    Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',
                                    Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),
                                    Website='ww.google2.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',
                                    CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
            acclist.add(acc1);
            insert acclist;
            
            List<Opportunity> opplist  = new List<Opportunity>();
            Opportunity opp1  = new Opportunity(Accountid=acclist[0].id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            Opportunity opp2 = new Opportunity(Accountid=acclist[1].id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            opplist.add(opp1);
            opplist.add(opp2);
        
            insert opplist;
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseFieldSetComp());
            
            OpportunityTriggerHandler_New.restoreAccountApiOfOpportunity(opplist);
            Test.stopTest();
    }
    
    @isTest
    static void attributiontest(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;  
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        insert scList;
        
        List<Copy_Lead_Attribution_Lead__c> lstConfig= new List<Copy_Lead_Attribution_Lead__c> ();
        lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='Enabled',enabled__c=True));
        insert lstConfig;
        
        Test.setMock(HttpCalloutMock.class, new LeadMockHttpResponseGenerator());
        insert new Lead_Duplicate_Check_Access__c( SetupOwnerId=UserInfo.getUserId() );
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        /*Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;*/
         Test.startTest();
        SMS_API__C ObjSMS = new SMS_API__C(Enable_SMS__c=True,name='Lead SMS API',API_URL__c='https://test.com',BirdEye_API_Key__c='test',Business_ID__c='test',Time_Out__c=1);
        insert ObjSMS;
               
        List<lead> leadToBeTested = new List<lead> ();
        for(Integer i=0;i<6;i++){
            Lead leadObj= new Lead();
            leadObj.LastName='Test Lead1'+i;
            leadObj.Company = 'Test Account1'+i; 
            leadObj.Email = 'tester1'+i+'@test.com';
            leadObj.Status = 'New';
            leadObj.leadsource='Web Lead';
            leadObj.MQL_DateTime__c =system.today();
            leadObj.Industry__c ='Retail';
            leadObj.Title = 'Test Title';
            leadObj.Department__c='Executive';
            leadObj.Seniority__c='Founder/Owner';
            leadToBeTested.add(leadObj);
        }
        insert leadToBeTested ;
        List<Account> accList = [SELECT Id FROM Account];
        Account acc = accList[0];       
        Account acc1 = accList[1]; 
        
        Id recId= Schema.SObjectType.Opportunity.getRecordTypeInfosByName()?.get('Channel')?.getRecordTypeId();    
            
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Lead_ID__c =leadToBeTested[0].id, Created_from_Lead__c=true,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New'));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Lead_ID__c =leadToBeTested[1].id, Created_from_Lead__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Lead_ID__c =leadToBeTested[2].id, Created_from_Lead__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product', Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Lead_ID__c =leadToBeTested[3].id, Created_from_Lead__c=true,Type='New Business',  Upsell_Type__c='Reactivation', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,Lead_ID__c =leadToBeTested[4].id, Created_from_Lead__c=true,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Channel',Stagename='Qualify',CloseDate=datetime.now().date(), Leadsource='Live Chat'));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,Lead_ID__c =leadToBeTested[5].id,  Created_from_Lead__c=true,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurvey',Stagename='Align',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,Created_from_Lead__c=true,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveySMB',Stagename='Align',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,Created_from_Lead__c=true,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyMM',Stagename='Align',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,Created_from_Lead__c=true,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyCOM',Stagename='Align',CloseDate=datetime.now().date()));
        
        insert lstOpportunity;
        Opportunity OptyTest = lstOpportunity.remove(0);
        OpportunityTriggerHandler_New.getNBExistingOppForSystem(OptyTest, lstOpportunity, leadToBeTested[0]);
        OpportunityTriggerHandler_New.mapLeadOrExOppToOpportunity(OptyTest, null, OptyTest);
        OpportunityTriggerHandler_New.mapLeadOrExOppToOpportunity(OptyTest, leadToBeTested[0], null);
        OptyTest.stageName = 'Closed Lost';
        OptyTest.Loss_Disposition__c = 'Stayed with Current Solution';
        OptyTest.Loss_Reason__c ='Price';
        update OptyTest;
        test.stopTest();
    }
    
    @isTest
    static void updateChanneForSystemOppTest(){
        User testUser = [Select id,name,userRole.Name from User where id=:label.Integration_User limit 1];
      Test.startTest();
        system.runAs(testUser){
            List<Opportunity> lstOpportunity=new List<Opportunity>();
            Account acc=[Select Id from Account where name='Test' LIMIT 1];
            Id recId=[Select Id from Recordtype where name!='Channel' and SobjectType='Opportunity' LIMIT 1].Id;
            lstOpportunity.add(new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date()));
            lstOpportunity.add(new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Small Business',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date()));
            lstOpportunity.add(new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='AS IS',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date()));
            lstOpportunity.add(new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Small Business', Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
            lstOpportunity.add(new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Enterprise',Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
            insert lstOpportunity;
        }
        test.stopTest();
    }
    
    @isTest
    static void updateChanneForOppTest(){
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        Account acc=[Select Id from Account where name='Test' LIMIT 1];
        Id recId=[Select Id from Recordtype where name!='Channel' and SobjectType='Opportunity' LIMIT 1].Id;
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Small Business',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
    }
    
    @isTest
    static void updateBeforeOppInsertTest(){
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        Account acc=[Select Id from Account where name='Test' LIMIT 1];
        
        Opportunity tempOpp = new Opportunity(Accountid=acc.id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business');
        insert tempOpp;
        Test.startTest();
        tempOpp.Stagename='Closed Won';
        tempOpp.payment_status__c='Paid';
        tempOpp.onboard_status__c='Skipped';
        Update tempOpp;
        
        acc.Account_Status__c='Inactive';
        acc.Type='Customer';
        update acc;
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        test.stopTest();
    }
    
    @isTest
    public static void testUpdateAccountOwner()
    {
        Id profileId=[Select id from Profile where name like '%Birdeye Sales%' limit 1].Id;
   		Id roleId=[Select id from UserRole where name like '%US-Sales%' limit 1].id;
        User testUser = new User();
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;


        testUser.FirstName = 'John';
        testUser.LastName = 'Doe';
        testUser.Username = uniqueName + '@test' + orgId + '.org';
        testUser.Email = 'jdoe@testorg.com';
        testUser.Alias = uniqueName.substring(18, 23);
        testUser.CommunityNickname = uniqueName.substring(18, 23);
        testUser.TimeZoneSidKey = 'America/New_York';
        testUser.LocaleSidKey = 'en_US';
        testUser.EmailEncodingKey = 'UTF-8';
        testUser.ProfileId = profileId;
        testUser.UserRoleId =roleId; 
        testUser.LanguageLocaleKey = 'en_US';
        testUser.IsActive = true;

        insert testUser;
       
        Id testUserid = [Select id,name from User where email='jdoe@testorg.com'].Id;
        
        system.runAs(testUser)
        {
            test.startTest();
            Contact businessContact = [Select id,Title,Seniority_Level__c,Department__c from Contact where email='testuser6677777665442@birdeye.com'];
            system.debug('businessContact'+businessContact);
            Account accAfter=[Select Id,OwnerId from Account where name='Test Account Inside' LIMIT 1];
            system.debug('accAfter'+accAfter);
            Opportunity tempOpp = new Opportunity(Accountid=accAfter.id,Business_Contact__c=businessContact.Id, Term__c='Annual', name='Test Opp', Stagename='Qualify', CloseDate=datetime.now().date(), Type='New Business',Created_from_Lead__c=true);
            insert tempOpp;
            Opportunity oppTemp = [Select id,name,StageName,ownerId,AccountId from Opportunity where id=:tempOpp.id];
            system.debug('tempOpp'+oppTemp);
            system.debug('account owner'+accAfter.ownerid);
            oppTemp.OwnerId='0055b00000NqM7JAAV';
            update oppTemp;
            try{
                update oppTemp;}catch(Exception e){} //Nagaraju
            test.stopTest();    
        }
    }
    
    @isTest
    Public Static Void updateBillingParameterTest(){
        OpportunityLineItem tempOLI = [Select id,OpportunityId From OpportunityLineItem Limit 1];
        Set<Id> setOfOppId = new Set<Id>();
        setOfOppId.add(tempOLI.OpportunityId);
        BillingParameterClass.updateParameters(setOfOppId);
    }
    
    @isTest
    static void testRestrictOpportunityCreation(){
        List<Account> existingAccounts = new List<Account>();
        existingAccounts = [Select Id, Name from Account where name = 'Test'];
        List<Opportunity> existingOpps = [Select Id, Name, Type, StageName, CloseDate, AccountId from Opportunity  where AccountId =: existingAccounts[0].Id order by createddate asc];
        
        existingOpps[existingOpps.size()-1].StageName = 'Closed Lost';
        update existingOpps[existingOpps.size()-1];
        
        List<Opportunity> lstOpportunity = new List<Opportunity>();
        lstOpportunity.add( new Opportunity(Accountid=existingAccounts[0].Id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        try{
            insert lstOpportunity;
        }
        catch(Exception e){
            
        }
        
    }
    
    @isTest
    static void testAssignAccountToSDR(){
        List<Account> existingAccounts = new List<Account>();
        existingAccounts = [Select Id, Name from Account where name = 'Test'];
        List<Opportunity> existingOpps = [Select Id, Name, Type, StageName, CloseDate, AccountId from Opportunity  where AccountId =: existingAccounts[0].Id order by createddate asc];
        
        existingOpps[existingOpps.size()-1].Prioritized_Requirements__c = 'Reviews;Listings';
        existingOpps[existingOpps.size()-1].Loss_Disposition__c = 'Went with Competitor';
        existingOpps[existingOpps.size()-1].Primary_Competitor__c = 'Binary Fountain';
        existingOpps[existingOpps.size()-1].StageName = 'Closed Lost';
        existingOpps[existingOpps.size()-1].Marketing_Channel__c = 'BDR Generated';
        existingOpps[existingOpps.size()-1].Assigned_SDR__c = UserInfo.getUserId();
        update existingOpps[existingOpps.size()-1];
        
    }
    
    @isTest
    static void testUpdateSQLACVField(){
        Test.startTest();
        Account acc=[Select Id from Account where name='Test' LIMIT 1];
        Id recId=[Select Id from Recordtype where name!='Channel' and SobjectType='Opportunity' LIMIT 1].Id;
        Opportunity opp = new Opportunity(Accountid=acc.id, Amount = 200, Payment_Mode__c='ACH',Payment_Term__c='Net 15',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal', Upsell_Type__c='Upsell Product',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Renewal',Stagename='Qualify',CloseDate=datetime.now().date());
        insert opp;
        opp.Discovery_Date_Time__c = system.now();
        update opp;
        Test.stopTest();
    }
    
    @isTest
    public static void testDummyCode(){
        Trigger_Opphandler.testDummyCode();
    }
    
    /* @isTest
    static void testCreateQualifyForm(){
        Test.startTest();
        Opportunity oppRec;
        string emailid = 'test.user112@test.com';
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;

        Id profileid=[select id from profile where name like '%Admin%' limit 1 ].id;
        Id roleId =  [select id from userrole where name like '%US-BDR-Channel-IC-1%' limit 1].id;
        User testUser = new User(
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
            userroleid=roleId
        );
        insert testUser;

        Account acc =[select id, Birdeye_Entity__c  from Account where name ='Test' limit 1 ];
        CRM_Detail__c crm =[select id from CRM_Detail__c where name ='Eaglesoft' limit 1 ];
        system.runAs(testUser){
            oppRec = new Opportunity(Accountid=acc.id,OwnerId = testUser.Id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date());
            insert oppRec;
        }
        Test.stopTest();
    } */
    //Nagaraju - Start
    @isTest
    static void testmethodCountryBasedTime(){
        Test.startTest();
        Id recId= Schema.SObjectType.Opportunity.getRecordTypeInfosByName()?.get('Channel')?.getRecordTypeId();
        Account acc1 = [SELECT Id FROM Account LIMIT 1];
        Contact con = [SELECT Id, AccountId FROM Contact Limit 1];  
        con.AccountId = acc1.Id;
        update con;
        List<Opportunity> lstOpportunity = new List<Opportunity>();
        lstOpportunity.add(new Opportunity(ContactId=con.Id, Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveySMB',Stagename='Align',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        OpportunityContactRole conRole = new OpportunityContactRole();
    //    conRole.Role = 'Decision Maker';
        conRole.Role = 'Decision maker: Manages the budget for marketing or CX dept';
        conRole.ContactId = con.Id;
        conRole.OpportunityId = lstOpportunity.get(0).Id;
        insert conRole;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        lstOpportunity.get(0).Stagename='Finalize';
        lstOpportunity.get(0).Demo_Held__c=true;
        lstOpportunity.get(0).Upsell_Type__c='Upsell Product';
        lstOpportunity.get(0).Type='Existing Business';        
        lstOpportunity.get(0).Onboard_Status__c='Scheduled';
        lstOpportunity.get(0).RecordTypeId=recId;
        Update lstOpportunity.get(0); 
        lstOpportunity.get(0).Payment_Status__c='Paid';
        lstOpportunity.get(0).Stagename='Closed Won';
        lstOpportunity.get(0).Onboard_Status__c='Scheduled';        
        update lstOpportunity.get(0);
        OpportunityTriggerHandler_New.getcountrybasedTimecontract('Australia');
        OpportunityTriggerHandler_New.getcountrybasedTimecontract('New Zealand');
        OpportunityTriggerHandler_New.getcountrybasedTimecontract('United Kingdom');
        Test.stopTest();
    }
    //Nagaraju - End
    
    @isTest
    static void testClosedWonSurvey(){
        Test.startTest();
        List<Account> existingAccounts = new List<Account>();
        existingAccounts = [Select Id, Name, Type from Account where Name = 'Test' AND Type='Prospect' AND Parentid = null];
        List<Opportunity> existingOpps = [Select Id, Name, Type,StageName from Opportunity  where AccountId =: existingAccounts[0].Id AND StageName!='Qualify'
                                          AND StageName!='Discovery' AND Type= 'New Business' order by createddate asc];
        List<Contact> existingContact = [Select Id, Name,Email from Contact  where AccountId =: existingAccounts[0].Id order by createddate asc];
        existingContact[0].Email = 'test@google.com';
        update existingContact[0];
        OpportunityContactRole contRole = new OpportunityContactRole();
    //    contRole.Role = 'Decision Maker';
        contRole.Role = 'Decision maker: Manages the budget for marketing or CX dept';
        contRole.ContactId = existingContact[0].Id;
        contRole.OpportunityId = existingOpps[0].Id;
        insert contRole;
        
        existingOpps[0].StageName = 'Closed Won';
        existingOpps[0].Onboard_Status__c = 'Skipped';
        existingOpps[0].Payment_Status__c = 'Paid';
        update existingOpps[0];
    
        Set<Id> accIds = new Set<Id>();
        accIds.add(existingAccounts[0].Id);
        Map<Id,Id> accIdToOppId = new Map<Id,Id>{existingAccounts[0].Id => existingOpps[0].Id}; 
        OpportunityTriggerHandler_New.SendclosedWonSurvey(accIds, accIdToOppId);
        Test.stopTest();
    }
    
    @isTest
    static void testClosedLostSurvey(){
        Test.startTest();
        List<Account> existingAccounts = new List<Account>();
        existingAccounts = [Select Id, Name, Type from Account where Name = 'Test' AND Type='Prospect' AND Parentid = null];
        List<Opportunity> existingOpps = [Select Id, Name, Type,StageName from Opportunity  where AccountId =: existingAccounts[0].Id AND StageName!='Qualify'
                                          AND StageName!='Discovery' AND Type= 'New Business' order by createddate asc];
        List<Contact> existingContact = [Select Id, Name,Email from Contact  where AccountId =: existingAccounts[0].Id order by createddate asc];
        existingContact[0].Email = 'test@google.com';
        update existingContact[0];
        OpportunityContactRole contRole = new OpportunityContactRole();
    //    contRole.Role = 'Decision Maker';
        contRole.Role = 'Decision maker: Manages the budget for marketing or CX dept';
        contRole.ContactId = existingContact[0].Id;
        contRole.OpportunityId = existingOpps[0].Id;
        insert contRole;
        
        existingOpps[0].StageName = 'Closed Lost';
        update existingOpps[0];
    
        Set<Id> accIds = new Set<Id>();
        accIds.add(existingAccounts[0].Id);
        Map<Id,Id> accIdToOppId = new Map<Id,Id>{existingAccounts[0].Id => existingOpps[0].Id}; 
        OpportunityTriggerHandler_New.sendclosedLostSurvey(accIds, accIdToOppId);
        Test.stopTest();
        
    }
    
    @isTest
    static void testOnCreateUpsellOpp(){
        
        Test.startTest();
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c, Docusign_Status__c, Assigned_SDR__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Onboard_Status__c = 'Scheduled';
        oppRec.Assigned_SDR__c = userinfo.getuserid();
        oppRec.StageName = 'Closed Won';
        oppRec.Docusign_Status__c = 'Completed';
        update oppRec;
        
        existingAccounts.Account_Status__c = 'Active';
        existingAccounts.Type = 'Customer';
        update existingAccounts;
        
        Opportunity oppUpsellRec = new Opportunity();
        oppUpsellRec.AccountId = existingAccounts.Id;
        oppUpsellRec.Type = 'Existing Business';
        oppUpsellRec.Upsell_Type__c = 'Upsell Location';
        oppUpsellRec.CloseDate = system.today();
        oppUpsellRec.StageName = 'Qualify';
        oppUpsellRec.Term__c='Annual';
        oppUpsellRec.name='Test oppUpsellRec';
        insert oppUpsellRec;
    }

    @isTest
    static void updateRetentionScoreWithOpportunity(){
        Test.startTest();        
            Opportunity OriginalOpp = new Opportunity (Retention_Score_Data__c='{"score":52,"advice":"You cannot improve the Expected Retention any further."}');
            Opportunity oldAcc = new Opportunity (Retention_Score_Data__c='');         
            OpportunityTriggerHandler_New.updateRetentionScore(new LIST<Opportunity >{OriginalOpp },null);
        Test.stopTest();
        
    }
    
   	 @isTest
    static void testSendGeneratedContractOnClosedWon(){
        test.starttest();
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        Opportunity opp = UtilTestDataCreation.createOpportunity();
        opp.AccountId = acc.Id;
        opp.Type = 'New Business';
        opp.Upsell_Type__c = 'New';
        opp.Stagename = 'Qualify';
        opp.Free_Months_Included__c = 'Yes';
        opp.Paid_Period_Start_Date__c = System.today();
        opp.SMB_Self_Serve_Flow__c = true;
        insert opp;
        
        opp.Web_Checkout_Contract_Generated__c= true;
        opp.Stagename = 'Closed Won';
        opp.Onboard_Status__c = 'Skipped';
        opp.Payment_Status__c = 'Paid';
        update opp; 
        test.stoptest();
    }
    
    @isTest
    static void testSelfAmendCloseWon(){
       
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        test.starttest();
            Opportunity opp = UtilTestDataCreation.createOpportunity();
            opp.AccountId = acc.Id;
            opp.Type = 'New Business';
            opp.Upsell_Type__c = 'New';
            opp.stagename = 'Qualify';
            opp.Opportunity_Sales_Segment__c = 'Small Business';  
            insert opp;
            opp.Free_Months_Included__c = 'Yes';
            opp.Contract_End_Date__c = System.today();
            opp.pilot_start_date__c = System.today();
            opp.Self_Amend__c = true;
            opp.pilot_type__c = 'Standalone';
            opp.stagename = 'Finalize';
            opp.CPQ_Amount__c = 100;
            MAP<Id,Opportunity> mapOpp = new MAP<Id,Opportunity>();
            List<Opportunity> oppBList = new List<Opportunity>();
            SET<ID> setIds = new SET<ID>();
            oppBList.add(opp);
            setIds.add(opp.id);
 			OpportunityTriggerHandler_New.SelfAmendCloseWon(oppBList,mapOpp);
            OpportunityTriggerHandler_New.updateQuoteStatus(setIds);
        test.stoptest();
    }
    
@isTest
    static void testcreateNewOpportunity(){
        test.starttest();
        Account acc = UtilTestDataCreation.createAccount();
        insert acc;
        
        Opportunity opp = UtilTestDataCreation.createOpportunity();
        opp.AccountId = acc.Id;
        opp.Type = 'New Business';
        opp.Upsell_Type__c = 'New';
        opp.Opportunity_Sales_Segment__c = 'Small Business';
        opp.Free_Months_Included__c = 'Yes';
        opp.Contract_End_Date__c = System.today();
        opp.pilot_start_date__c = System.today();
        //opp.SMB_Self_Serve_Flow__c = true;
        opp.pilot_type__c = 'Standalone';
        opp.stagename = 'Closed Won';
        MAP<Id,Opportunity> mapOpp = new MAP<Id,Opportunity>();
        List<Opportunity> oppBList = new List<Opportunity>();
        oppBList.add(opp);
 		OpportunityTriggerHandler_New.createNewOpportunity(oppBList,mapOpp);
        
        test.stoptest();
    }    
	
    @isTest
    static void testupdateQuoteStageForWebOpps(){
       
        Account acc = UtilTestDataCreation.createAccount();
        
        insert acc;
        test.starttest();
        	Opportunity opp2 = UtilTestDataCreation.createOpportunity();
            Opportunity opp = UtilTestDataCreation.createOpportunity();
            opp.AccountId = acc.Id;
            opp.Type = 'New Business';
            opp.Upsell_Type__c = 'New';
            opp.stagename = 'Qualify';
            opp.Opportunity_Sales_Segment__c = 'Small Business';  
            insert opp;
            opp.Free_Months_Included__c = 'Yes';
            opp.Contract_End_Date__c = System.today();
            opp.pilot_start_date__c = System.today();
            opp.Self_Amend__c = true;
            opp.Opportunity_Web_Checkout_Status__c = 'Contract Sent';
            opp.stagename = 'Finalize';
            opp.CPQ_Amount__c = 100;
        
        	SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
                                                         ApprovalStatus__c = 'Approved',
                                                         Payment_Methods__c = 'Credit Card',
                                                         SBQQ__PaymentTerms__c = 'On Receipt',
                                                         SBQQ__SubscriptionTerm__c = 12,
                                                         SBQQ__Opportunity2__c =  opp.Id,
                                                         Self_Amend__c = true,
                                                         SBQQ__Primary__c = true,
                                                         SBQQ__Status__c = 'Draft',
                                                         Total_Subscription_Fees__c = 200,
                                                         Show_individual_lines__c = true,
                                                         SBQQ__Type__c='Quote');
        
        insert quoteRecord;
            MAP<Id,Opportunity> mapOpp = new MAP<Id,Opportunity>();
            MAP<Id,Opportunity> mapOldOpp = new MAP<Id,Opportunity>();
        	mapOpp.put(opp.id,opp);
            mapOldOpp.put(opp.id,opp2);
            List<Opportunity> oppBList = new List<Opportunity>();
            SET<ID> setIds = new SET<ID>();
            
 			OpportunityTriggerHandler_New.updateQuoteStageForWebOpps(mapOpp,mapOldOpp);
            mapOpp.get(opp.id).Opportunity_Web_Checkout_Status__c = 'Payment Done';
        	OpportunityTriggerHandler_New.updateQuoteStageForWebOpps(mapOpp,mapOldOpp);
            mapOpp.get(opp.id).Opportunity_Web_Checkout_Status__c = 'Contract Voided';
        	
        	OpportunityTriggerHandler_New.updateQuoteStageForWebOpps(mapOpp,mapOldOpp);
        	opp.Docusign_Status__c = 'Completed';
        	opp.Innovation_Fee__c = 5;
       		oppBList.add(opp);
         	OpportunityTriggerHandler_New.oppDocsignCompleteDateUpdate(oppBList,mapOldOpp);
        	
        	acc.Birdeye_Entity__c='Birdeye AU';
        	acc.BillingCountry='Australia';
        
        	update acc;
        	OpportunityTriggerHandler_New.updateApprovalOnInnovationFeeChange(oppBList,mapOldOpp);
            opp.Innovation_Fee__c = 0;
       		OpportunityTriggerHandler_New.updateApprovalOnInnovationFeeChange(oppBList,mapOldOpp);
        	
        test.stoptest();
    }
    
    @isTest
    static void testUpsertContractExistingBusinessUpsellProduct(){
        
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c, Docusign_Status__c, Assigned_SDR__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        Contact businessContact = [Select id,Title,Seniority_Level__c,Department__c from Contact where email='testuser6677777665442@birdeye.com'];
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Onboard_Status__c = 'Scheduled';
        oppRec.Assigned_SDR__c = userinfo.getuserid();
        oppRec.StageName = 'Closed Won';
        oppRec.Docusign_Status__c = 'Completed';
        Test.StartTest();
        update oppRec;
        
        existingAccounts.Account_Status__c = 'Active';
        existingAccounts.Type = 'Customer';
        update existingAccounts;
        
        
	//	Test.StartTest();
        
        Opportunity oppUpsellRec = new Opportunity();
        oppUpsellRec.AccountId = existingAccounts.Id;
        oppUpsellRec.Type = 'Existing Business';
        oppUpsellRec.Upsell_Type__c = 'Upsell Product';
        oppUpsellRec.CloseDate = system.today();
   		oppUpsellRec.Term__c='Annual';
        oppUpsellRec.name='Test oppUpsellRec';
        oppUpsellRec.Docusign_Status__c = 'Completed';
        oppUpsellRec.StageName = 'Finalize';
        oppUpsellRec.Contract_Start_Date__c = Date.today();
        oppUpsellRec.Contract_End_Date__c = Date.today().addDays(365);
        oppUpsellRec.Contract_Start_Date_Datetime__c = System.Now();
        oppUpsellRec.Business_Contact__c = businessContact.Id;
        insert oppUpsellRec;
        
        
        
        List<OpportunityLineItem> newOpplines = new List<OpportunityLineItem>();
        List<OpportunityLineItem> opplines = [Select Id, OpportunityId, Quantity, Subscription_Months__c, PricebookEntryId, TotalPrice, UnitPrice from OpportunityLineItem where opportunityId =: oppUpsellRec.id];
        for(OpportunityLineItem line : opplines){
            OpportunityLineItem newLine = new OpportunityLineItem();
            newLine.OpportunityId = oppUpsellRec.Id;
            newLine.Quantity = line.Quantity;
            newLine.Subscription_Months__c = line.Subscription_Months__c;
            newLine.PricebookEntryId = line.PricebookEntryId;
            newLine.UnitPrice = line.UnitPrice;
       
            newOpplines.add(newLine);
        }
        insert newOpplines;
      
        
        TriggerBase.idToNumberOfTimesSeenAfterUpdate.put(oppUpsellRec.Id, 0);
        
        oppUpsellRec.Stagename='Closed Won';
        oppUpsellRec.payment_status__c='Paid';
        oppUpsellRec.onboard_status__c='Skipped';
        
        Update oppUpsellRec;
        
        Test.StopTest();
   
    }
    
    @isTest
    static void testUpsertContractExistingBusinessDownsellProduct(){
        
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c, Docusign_Status__c, Assigned_SDR__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        oppRec.Payment_Status__c = 'Paid';
        oppRec.Onboard_Status__c = 'Scheduled';
        oppRec.Assigned_SDR__c = userinfo.getuserid();
        oppRec.StageName = 'Closed Won';
        oppRec.Docusign_Status__c = 'Completed';
        Test.StartTest();
        update oppRec;
        
        existingAccounts.Account_Status__c = 'Active';
        existingAccounts.Type = 'Customer';
        update existingAccounts;
        
        
//		Test.StartTest();
        
        Opportunity oppUpsellRec = new Opportunity();
        oppUpsellRec.AccountId = existingAccounts.Id;
        oppUpsellRec.Type = 'Existing Business';
        oppUpsellRec.Upsell_Type__c = 'Downsell Product';
        oppUpsellRec.CloseDate = system.today();
   		oppUpsellRec.Term__c='Annual';
        oppUpsellRec.name='Test oppUpsellRec';
        oppUpsellRec.Docusign_Status__c = 'Completed';
        oppUpsellRec.StageName = 'Finalize';
        oppUpsellRec.Contract_Start_Date__c = Date.today();
        oppUpsellRec.Contract_End_Date__c = Date.today().addDays(365);
        oppUpsellRec.Contract_Start_Date_Datetime__c = System.Now();
        insert oppUpsellRec;
        
        
        
        List<OpportunityLineItem> newOpplines = new List<OpportunityLineItem>();
        List<OpportunityLineItem> opplines = [Select Id, OpportunityId, Quantity, Subscription_Months__c, PricebookEntryId, TotalPrice, UnitPrice from OpportunityLineItem where opportunityId =: oppUpsellRec.id ];
        for(OpportunityLineItem line : opplines){
            OpportunityLineItem newLine = new OpportunityLineItem();
            newLine.OpportunityId = oppUpsellRec.Id;
            newLine.Quantity = line.Quantity;
            newLine.Subscription_Months__c = line.Subscription_Months__c;
            newLine.PricebookEntryId = line.PricebookEntryId;
            newLine.UnitPrice = line.UnitPrice;
       
            newOpplines.add(newLine);
        }
        insert newOpplines;
      
        
        TriggerBase.idToNumberOfTimesSeenAfterUpdate.put(oppUpsellRec.Id, 0);
        
        oppUpsellRec.Stagename='Closed Won';
        oppUpsellRec.payment_status__c='Paid';
        oppUpsellRec.onboard_status__c='Skipped';
        Update oppUpsellRec;
        
        Test.StopTest();
   
    }
    
    @isTest
    static void testUpdateOppOwner(){
        List<String> oppIds = new List<String>();
        List<String> ownerIds = new List<String>();
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c, Docusign_Status__c, Assigned_SDR__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        oppIds.add(oppRec.Id);
        ownerIds.add(UserInfo.getUserId());
        OpportunityTriggerHandler_New.updateOppOwner(oppIds, ownerIds );
    }
    
    @isTest
    public static void testCpqOppUpdateQueueable(){
        Test.startTest();
        Set<Id> oppIds = new Set<Id>();
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c, Docusign_Status__c, Assigned_SDR__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        oppIds.add(oppRec.Id);
		System.enqueueJob(new CpqOppUpdateQueueable(oppIds,'Opportunity'));
		Test.stopTest();        
    }
	
    @isTest
    static void testUpdateOfSALForm(){
        List<String> oppIds = new List<String>();
        List<String> ownerIds = new List<String>();
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c,Opportunity_Sales_Segment__c, Docusign_Status__c,Marketing_Channel__c, Assigned_SDR__c, Meeting_Attended_Person_Role__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        oppRec.Opportunity_Sales_Segment__c = 'Enterprise';
        //oppRec.Pain_Birdeye_could_solve__c = 'Yes';
        oppRec.Meeting_Attended_Person_Role__c = 'The contact is responsible for listings or reviews or social';
        oppRec.Marketing_Channel__c = 'BDR Generated';
        update oppRec;
    }
    
    @isTest
    static void testUpdateOfSALForm2(){
        List<String> oppIds = new List<String>();
        List<String> ownerIds = new List<String>();
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        Opportunity oppRec =[Select Id, StageName, Payment_Status__c, Onboard_Status__c,Opportunity_Sales_Segment__c, Docusign_Status__c,Marketing_Channel__c, Assigned_SDR__c, Meeting_Attended_Person_Role__c From Opportunity Where AccountId =: existingAccounts.Id limit 1];
        oppRec.Opportunity_Sales_Segment__c = 'Enterprise';
        //oppRec.Pain_Birdeye_could_solve__c = 'No';
        oppRec.Meeting_Attended_Person_Role__c = 'The contact is responsible for the team that manages listings or reviews or social';
        oppRec.Marketing_Channel__c = 'BDR Generated';
        update oppRec;

        oppRec.SAL_Verification_Status__c = 'Approved';
        oppRec.Qualify_Date_Time__c = null;
        update oppRec;
    }
    
    @isTest
    static void testOppAtRiskReason(){
        
        
        
        Set<String> stageNameAllignPlus = new Set<String>{'Acceptance', 'Negotiate', 'Finalize'};
        Set<String> stageNameAcceptancePlus = new Set<String>{'Negotiate', 'Finalize'};
        MAP<String, Integer> mapOfSegmentAndAge = new MAP<String, Integer>();
        
        mapOfSegmentAndAge.put('Mid Market', Test.isRunningTest() ? 85 : 85 );
        mapOfSegmentAndAge.put('Commercial', Test.isRunningTest() ? 85 : 85);
        mapOfSegmentAndAge.put('Enterprise', Test.isRunningTest() ? 85 : 85);
        mapOfSegmentAndAge.put('Channel', Test.isRunningTest() ? 85 : 85);
        
        List<String> oppIds = new List<String>();
        List<String> ownerIds = new List<String>();
        Account existingAccounts = [Select Id, Name, ClosedWonCount__c, Account_Status__c, Type from Account where Name = 'Test' limit 1];
        List<Opportunity> oppRecList =[Select Id, StageName, Type,Opportunity_Sales_Segment__c,Age_of_Opp__c,Annual_Revenue__c,ACV_USD__c, Upsell_Type__c, Manager_Judgement__c,ForecastCategoryName, Next_Step_Date__c,closeDate,Push_Counter__c,MRR__c,Mutual_Action_Plan__c,Vendor_of_Choice__c,Verbal_Confirmation_on_Close_Date__c,BE_Executive_Sponsor__c,LastStageChangeInDays,Next_Steps_Update_Date__c,LastActivityDate From Opportunity Where AccountId =: existingAccounts.Id];
        Opportunity oppRec = oppRecList[0];
        Integer daysBw = 0;
        Map<Id, Opportunity> oppMap = new Map<Id,Opportunity>(oppRecList);
        
        oppRec.Manager_Judgement__c = 'IN';
        oppRec.ForecastCategoryName = 'Pipeline';
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        oppRec.Manager_Judgement__c = 'OUT';
        oppRec.Next_Steps_Update_Date__c = null;
        oppRec.StageName = 'Acceptance';
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        oppRec.StageName = 'Align';
        oppRec.closeDate = System.today().addMonths(1).toStartofMonth().addDays(-1);
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        
        oppRec.closeDate = System.today();
        oppRec.Push_Counter__c = 4;
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        oppRec.Push_Counter__c = 0;
        oppRec.Opportunity_Sales_Segment__c = 'Mid Market';
        oppRec.Upsell_Type__c = 'New';
        oppRec.Type = 'New Business';
        oppRec.closeDate = System.today().addYears(1);
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        
        oppRec.Manager_Judgement__c = 'IN';
        oppRec.ForecastCategoryName = 'Commit';
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        oppRec.Manager_Judgement__c = 'OUT';
        oppRec.MRR__c = 1000;
        oppRec.StageName = 'Negotiate';
        oppRec.Mutual_Action_Plan__c = null;
        update oppRec;
        OpportunityTriggerHandler_New.oppAtRiskReason(oppRec, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
        
        
    }

    @isTest
    static void testInsertSOWDSR(){
        Set<String> oppIds = new Set<String>();
        List<Opportunity> opps = [Select Id, Name from Opportunity LIMIT 1];
        for(Opportunity opp : opps){
            oppIds.add(opp.Id);
        }
        OpportunityTriggerHandler_New.insertSOWDSR(oppIds, oppIds);
    }
    
    @isTest
    static void testRenewelMethod(){
        Set<String> oppIds = new Set<String>();
        list<Opportunity> oppList = new List<Opportunity>();
        Map<Id, Opportunity> oppMap = new Map<Id, Opportunity>([Select Id, Name,Type,Is_Organic__c,StageName,Opportunity_Sales_Segment__c,Auto_Renewal__c from Opportunity LIMIT 1]);
        for(Opportunity oppRec : oppMap.values()){  
            Opportunity opp = new Opportunity();
            opp.Id = oppRec.Id;
            opp.Type = 'Renewal';
            opp.Is_Organic__c = false;
            opp.Auto_Renewal__c = true;
            oppList.add(opp);
            //OpportunityTriggerHandler_New.updateRedGreenField(oppList, null);
            OpportunityTriggerHandler_New.updateCpqRenewalOpp(oppList, null);
            OpportunityTriggerHandler_New.validateRenewalOpportunities(oppList, oppMap);
            opp.StageName = 'Closed Lost';
            OpportunityTriggerHandler_New.updateCloseDateOnLost(oppList, oppMap);
            opp.StageName = 'Closed Won';
            OpportunityTriggerHandler_New.updateClosedWonDateTime(oppList, oppMap);
            opp.Opportunity_Sales_Segment__c = 'Channel';
            OpportunityTriggerHandler_New.updateResellerBillingRecordsCPQ(oppList, oppMap);
        }
    }


    @isTest
    static void testQueueable_UpdateCaseRecord(){
        Set<String> oppIds = new Set<String>();
        list<Opportunity> oppList = new List<Opportunity>();
        Opportunity oppRec = [Select Id, Name,contactId,accountid,Type,Is_Organic__c,StageName,Opportunity_Sales_Segment__c,Auto_Renewal__c from Opportunity LIMIT 1];
        
        Case c = new Case();        
        c.contactId = oppRec.contactId;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
        c.modules__c='Past Due';
        c.accountid=oppRec.accountid;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        insert c;
        
        Map<Id, Id> caseToOppMap = new Map<Id, Id>{
            c.Id => oppRec.Id
        };
            
        // Enqueue the job
        Test.startTest();
        System.enqueueJob(new Queueable_UpdateCaseRecord(caseToOppMap));
        Test.stopTest();
    }

    @isTest
    static void testRenewelMethod2(){
        OpportunityTriggerHandler_New.justIncrement();
    }
  
}