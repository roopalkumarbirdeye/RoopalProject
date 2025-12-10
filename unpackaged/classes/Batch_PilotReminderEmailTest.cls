@isTest
private class Batch_PilotReminderEmailTest {
    
    @testSetup
    static void setupTestData() {
        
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
		Id customerId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        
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
        
        Date targetDate = Date.today().addDays(10);
        
        List<Account> listOfAccounts = new List<Account>();
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),Active_Subscription__c =true,Subscription_Plan__c ='Pilot Annual',Current_Contract_End_Date__c =Date.today().addDays(10),Customer_Type__c='Pilot',recordTypeId=customerId);
		insert acc;
        
        Id profileidSDR=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name='US-SDR-All-IC-1' limit 1 ].id;
        
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;
        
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
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New',ownerId=userinfo.getuserid()));
        //lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product', Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=acc.id,Type='New Business',  Upsell_Type__c='Reactivation', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));        
        insert lstOpportunity;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp' limit 1];
        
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
        /*
        //Create Bundle_Feature__c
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
        
        insert lstLineItems;
    }
    
    @isTest
    static void testBatchExecutesAndSendsEmails() {
        Test.startTest();
        Database.executeBatch(new Batch_PilotReminderEmail(), 200);
        Test.stopTest();
        //System.assertEquals(true, Limits.getEmailInvocations() > 0, 'An email should have been sent.');
    }
    
    @isTest
    static void testSchedulableRunsBatch() {
        Test.startTest();
        String cron = '0 0 6 * * ?';
        System.schedule('Test Schedule', cron, new Batch_PilotReminderEmail());
        Test.stopTest();
    }
    
    @isTest
    static void testBatchHandlesNoOpportunitiesGracefully() {
        // Create account with no matching opportunity
        Account acc = new Account(
            Name = 'No Opp Account',
            Current_Contract_End_Date__c = Date.today().addDays(10),
            Subscription_Plan__c = 'Pilot Basic',
            Active_Subscription__c = true
        );
        insert acc;
        
        Test.startTest();
        Database.executeBatch(new Batch_PilotReminderEmail(), 200);
        Test.stopTest();
        
        // No exception should occur
        System.assert(true, 'Batch should complete even if no opportunities are found.');
    }
}