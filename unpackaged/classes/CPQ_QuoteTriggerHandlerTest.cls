@isTest
public class CPQ_QuoteTriggerHandlerTest {
    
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
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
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
        Id smbId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();
        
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
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),Birdeye_Entity__c='Birdeye US',CurrencyIsoCode='USD');
        listOfAccounts.add(acc);
        
        Account acc1=new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567801',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(), CRM_Detail__c = lstCRMDetails.get(1).Id, Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
        listOfAccounts.add(acc1);
        
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
        
        Account accObj = new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account Inside', Onboard_Implemented_O__c=System.today().addDays(-5),OwnerId='0053600000GRPSMAA5');
        accObj.RecordTypeId = prospectId;
        listOfAccounts.add(accObj);
        
        insert listOfAccounts;
        
        /*Id profileidSDR=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
Id roleIdSDR =  [select id from userrole where name='US-SDR-All-IC-1' limit 1 ].id;
createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR);*/
        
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
        
        Contact objContact1 = new Contact();
        objContact1.FirstName = 'user3';
        objContact1.LastName = 'test3';
        objContact1.Email = 'test.shankar36767@gmail.com';
        objContact1.Phone = '9111118722';
        objContact1.mobilePhone = '9122141178';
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
        objCon.Email = 'testuser667@birdeye.com';
        objCon.Phone = '8527671051';
        objCon.accountid=acc1.id;
        objCon.user_title__c='Implementation POC';
        objCon.Title = 'Test Title';
        objCon.Department__c = 'Sales';
        objCon.Seniority_Level__c  = 'Manager';
        
        insert objCon;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='CPQ Opp 1',Stagename='Discovery',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New',recordTYpeId=smbId));
        //lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product', Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=acc.id,Type='New Business',  Upsell_Type__c='Reactivation', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Channel',Stagename='Qualify',CloseDate=datetime.now().date(), Leadsource='Live Chat'));
        //lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurvey',Stagename='Align',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveySMB',Stagename='Align',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyMM',Stagename='Align',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyCOM',Stagename='Align',CloseDate=datetime.now().date()));
        
        insert lstOpportunity;
        
        
        /*List<DatedConversionRate> datedRecList = new List<DatedConversionRate>();
        datedRecList.add(new DatedConversionRate(IsoCode='USD',StartDate=system.today(),ConversionRate=1.00));
        insert datedRecList;*/
        
        Reseller_Billing__c rcb=new Reseller_Billing__c();
        //rcb.opportunity__c=lstOpportunity.get(4).Id;
        rcb.Active__c = true;
        rcb.account__c=acc1.Id;
        insert rcb;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        //Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        Opportunity oppObj =[Select id from Opportunity Limit 1];
        oppObj.Stagename='Negotiate';
        Update oppObj;
        
        
        Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;
        Master_Config__c config = new Master_Config__c();
        config.Name = 'CustomPriceBook';
        config.FieldValue__c = customPB.Id;
        insert config;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        Id customPricebookId = [Select id from Pricebook2 where id=:customPB.Id].Id;
        
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Dominate',ProductCode = 'PLAN-DOM ',ProductType__c='Bundle',isActive = true,Family='Software',Quantity_Type__c='Location'));
        lstProds.add(new Product2(Name = 'Reviews Core AI',ProductCode = 'SW-REV-LITE ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductCode = 'SW-REV ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Messaging AI',ProductCode = 'SW-MSG ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings Core AI',ProductCode = 'SW-LST-LITE ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'SW-LST ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings Healthcare',ProductCode = 'SW-LST-HLTH ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings Hospitality',ProductCode = 'SW-LST-HSPT ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Social AI',ProductCode = 'SW-SCL ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Appointments',ProductCode = 'SW-APT ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Appointments Pro',ProductCode = 'SW-APTPRO ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Chatbot AI',ProductCode = 'SW-WBC ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Referrals',ProductCode = 'SW-REF ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Surveys AI',ProductCode = 'SW-SRV-LCTN ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Surveys AI',ProductCode = 'SW-SRV-RESP ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Ticketing',ProductCode = 'SW-TKT ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Insights',ProductCode = 'SW-INS ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Benchmarking',ProductCode = 'SW-BNC ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Mass Texts',ProductCode = 'SW-MAS-TEXT ',ProductType__c='Domain',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'SW-GGL-SLRT ',ProductType__c='Domain',isActive = true));
        lstProds.add(new Product2(Name = 'Payments',ProductCode = 'PY-PAY ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'BECS Direct',ProductCode = 'PY-BECS ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Buy Now Pay Later',ProductCode = 'PY-BUY-NWPY-LATR ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Payments Integrations',ProductCode = 'PY-INT ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Charge Back Fees',ProductCode = 'PY-CHR-BACK-FEES ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Card Reader',ProductCode = 'PY-CRD-REDR ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Field Reader',ProductCode = 'PY-FLD-REDR ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'QR Code',ProductCode = 'PY-QR ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Managed Services for Reviews',ProductCode = 'SS-MNG-SERV-REVW ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Managed Services for Chats',ProductCode = 'SS-MNG-SERV-WBCHT ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Managed Services for Social',ProductCode = 'SS-MNG-SERV-SOCL ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Birdeye Pages',ProductCode = 'SS-MNG-SERV-PGES ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Premium Support',ProductCode = 'SS-PRM-SPRT ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',ProductCode = 'SS-PRF-SERV ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Standard Integrations',ProductCode = 'SW-BSC-INTG ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Premium Integrations',ProductCode = 'SW-PRM-INTG ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Enterprise Integrations',ProductCode = 'SW-ENT-INTG ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'One-Time Professional Services',ProductCode = 'OTS-PRF-SERV ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Setup Fee',ProductCode = 'OTS-SET-UP ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Standard',ProductCode = 'TX-REG-STD ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Low Volume',ProductCode = 'TX-REG-LV ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Toll Free Number',ProductCode = 'TX-REG-TFN ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Texting Fee - Standard',ProductCode = 'TX-LEASE-STD ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Texting Fee - Low Volume',ProductCode = 'TX-LEASE-LV ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Texting Fee - Toll Free Number',ProductCode = 'TX-LEASE-TFN ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Flex ',ProductCode = 'PLAN-FLX',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Growth ',ProductCode = 'PLAN-GRW',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Reseller Cobranded',ProductCode = 'PLAN-RES-CO-BRND ',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Reseller Whitelabel',ProductCode = 'PLAN-RES-WHT-LBL ',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Starter',ProductCode = 'PLAN-STR ',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Payments - Credit Cards',ProductCode = 'PY-CRT-CARD-P ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Payments - Debit Cards',ProductCode = 'PY-DBT-CARD-P ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Payments - ACH',ProductCode = 'PY-ACH ',ProductType__c='',isActive = true));
        lstProds.add(new Product2(Name = 'Enterprise',ProductCode = 'PLAN-ENT ',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Managed Services - Cube Online',ProductCode = 'SS-MNG-SERV-CUBE ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Reserve Fund',ProductCode = 'ReserveFund ',ProductType__c='',isActive = true));
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        
        
        //Create Bundle_Feature__c
        List<SBQQ__ProductOption__c> lstBunFeatures=new List<SBQQ__ProductOption__c>();
        //Dominate
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(8).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(11).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Flex
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Growth
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(8).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //starter
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Enterprise
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(53).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Reseller Cobranded
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(47).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Reseller Whitelabel
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(48).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        insert lstBunFeatures;
        
        //Create Standad Pricebook Entry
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
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(14).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(15).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(16).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(17).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(18).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(19).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(20).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(21).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(22).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(23).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(24).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(25).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(26).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(27).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(28).Id,UnitPrice = 150.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(29).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(30).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(32).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(33).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(34).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(35).Id,UnitPrice = 150.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(36).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(37).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(38).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(39).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(41).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(42).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(43).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(44).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(45).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(46).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(47).Id,UnitPrice = 50.00,IsActive = true));
        insert pbEntry;
        
        //Create Standad Pricebook Entry
        List<PricebookEntry> pbEntry2=new List<PricebookEntry>();
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(1).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(2).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(3).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(4).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(5).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(6).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(7).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(8).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(9).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(10).Id,UnitPrice = 100.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(11).Id,UnitPrice = 100.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(12).Id,UnitPrice = 100.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(13).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(14).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(15).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(16).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(17).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(18).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(19).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(20).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(21).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(22).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(23).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(24).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(25).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(26).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(27).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(28).Id,UnitPrice = 150.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(29).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(30).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(32).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(33).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(34).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(35).Id,UnitPrice = 150.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(36).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(37).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(38).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(39).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(41).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(42).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(43).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(44).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(45).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(46).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(47).Id,UnitPrice = 50.00,IsActive = true));
        insert pbEntry2;
        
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
    
    /*@isTest
    public static void testUpdateQuoteEndDate(){
        
        test.startTest();
        Account accRecord = [SELECT Id FROM Account LIMIT 1];
        Opportunity opp = [Select id,Name,SBQQ__AmendedContract__c from Opportunity where name='CPQ Opp 1'];
        Contact  businessCon = [Select id from Contact where email='test.shankar5666@birdeye.com'];
        
        opp.Payment_Status__c='Paid';
        opp.Onboard_Status__c='Skipped';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        opp.StageName='Closed Won';
        opp.Business_Contact__c=businessCon.Id;
        update opp;
        
        SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
                                                         ApprovalStatus__c = 'Approved',
                                                         Payment_Methods__c = 'Credit Card',
                                                         SBQQ__PaymentTerms__c = 'On Receipt',
                                                         SBQQ__SubscriptionTerm__c = 12,
                                                         SBQQ__Opportunity2__c =  opp.Id,
                                                         SBQQ__Account__c = accRecord.Id,
                                                         Self_Amend__c = true,
                                                          Auto_Renewal__c = true,
                                                         SBQQ__Type__c='Quote');
        
        
        insert quoteRecord;
        

        
        
        
        SBQQ__Quote__c insertedQuote = [Select id,SBQQ__Opportunity2__c,SBQQ__Type__c,SBQQ__Account__c from SBQQ__Quote__c where id=:quoteRecord.Id];
        
        
        Contract newMaster = new Contract(SBQQ__Quote__c=insertedQuote.Id,startdate=system.today(),/*endDate=system.today().addMonths(12),*//*AccountId=insertedQuote.SBQQ__Account__c, Auto_Renewal__c = false);*/
        //insert newMaster;
        
        //Contract masterContract = [Select id, Auto_Renewal__c from Contract where id=:newMaster.Id];
        /*System.debug('AutoRenewal'+masterContract.Auto_Renewal__c);
        

        
        Opportunity oppRecord = [SELECT Id,SBQQ__AmendedContract__r.Auto_Renewal__c, SBQQ__AmendedContract__c FROM Opportunity WHERE Id = :opp.Id ];
        System.debug('oppAutoRenewal'+oppRecord.SBQQ__AmendedContract__r.Auto_Renewal__c);
               oppRecord.SBQQ__AmendedContract__c  = masterContract.Id;
                UPDATE oppRecord;
        Opportunity oppRecord1 = [SELECT Id,SBQQ__AmendedContract__r.Auto_Renewal__c, SBQQ__AmendedContract__c FROM Opportunity WHERE Id = :opp.Id ];
        System.debug('oppAutoRenewal'+oppRecord1.SBQQ__AmendedContract__r.Auto_Renewal__c);
        
        
        SBQQ__Quote__c amendedQuote = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                          Billing_Frequency__c = 'Quarterly',
                                                          ApprovalStatus__c = 'Approved',
                                                          Payment_Methods__c = 'Credit Card',
                                                          SBQQ__PaymentTerms__c = 'On Receipt',
                                                          SBQQ__SubscriptionTerm__c = 12,
                                                          SBQQ__Type__c='Amendment',
                                                          Auto_Renewal__c = true,
                                                          Amendment_Start_Date__c='Immediately',
                                                          SBQQ__Primary__c = true,
                                                          SBQQ__MasterContract__c=masterContract.Id,
                                                          SBQQ__Account__c = accRecord.Id);
        
        amendedQuote.Channel_deal_type__c = null;
        amendedQuote.SBQQ__Opportunity2__r = oppRecord1;
        amendedQuote.SBQQ__Opportunity2__r.SBQQ__AmendedContract__r = masterContract;
        System.debug('aaaaa'+masterContract.Auto_Renewal__c);
        insert amendedQuote;
        System.debug('Id---'+amendedQuote.ID);
        
        
        
        Id productId = [Select id from Product2 Limit 1].Id;
        SBQQ__QuoteLine__c sql = new SBQQ__QuoteLine__c(SBQQ__Quote__c = amendedQuote.Id, SBQQ__Product__c = productId, Conga_Table_Number__c = 2, SBQQ__StartDate__c = system.today(),SBQQ__NetPrice__c =100.00);
        insert sql;
        
        amendedQuote.Pilot__c = 'Free Trial';
        amendedQuote.SBQQ__BillingFrequency__c = 'Quarterly';
        amendedQuote.Amendment_Start_Date__c = 'Next Billing Date';
        amendedQuote.SBQQ__PaymentTerms__c = 'On Receipt';
        update amendedQuote;
        test.stopTest();
    }*/
    
    @isTest
public static void testUpdateQuoteEndDate(){
    
    // It's best practice to create all required test data within the test method
    // to ensure the test is self-contained and doesn't rely on existing org data.
    Account accRecord = new Account(Name='Test Account');
    insert accRecord;

    Contact businessCon = new Contact(LastName='Shankar', Email='test.shankar!561111166@birdeye.com', AccountId=accRecord.Id);
    insert businessCon;

    Opportunity opp = new Opportunity(
        Name='CPQ Opp 1',
        AccountId=accRecord.Id,
        StageName='Prospecting',
        CloseDate=System.today().addMonths(1)
    );
    insert opp;

    Product2 prod = new Product2(Name = 'Test Product', IsActive = true);
    insert prod;
    
    test.startTest();
    
    // Update Opportunity to Closed Won to trigger downstream logic
    opp.Payment_Status__c='Paid';
    opp.Onboard_Status__c='Skipped';
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
    opp.StageName='Closed Won';
    opp.Business_Contact__c=businessCon.Id;
    update opp;
    
    // Create the initial Quote
    SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (
        SBQQ__StartDate__c = System.today(),
        Billing_Frequency__c = 'Annual',
        ApprovalStatus__c = 'Approved',
        Payment_Methods__c = 'Credit Card',
        SBQQ__PaymentTerms__c = 'On Receipt',
        SBQQ__SubscriptionTerm__c = 12,
        SBQQ__Opportunity2__c = opp.Id,
        SBQQ__Account__c = accRecord.Id,
        Self_Amend__c = true,
        SBQQ__Type__c = 'Quote',
        // --- THIS IS THE FIX ---
        // Initialize Auto_Renewal__c on the original quote to prevent null propagation
        Auto_Renewal__c = false 
    );
    insert quoteRecord;
    
    // Create the master Contract from the initial Quote
    Contract newMaster = new Contract(
        SBQQ__Quote__c = quoteRecord.Id,
        StartDate = system.today(),
        AccountId = quoteRecord.SBQQ__Account__c, 
        Auto_Renewal__c = false // This value will likely be used for the contract itself
    );
    insert newMaster;
    
    // Associate the new contract with the opportunity as the amended contract
    Opportunity oppRecord = [SELECT Id FROM Opportunity WHERE Id = :opp.Id ];
    oppRecord.SBQQ__AmendedContract__c = newMaster.Id;
    update oppRecord;
    
    // Create the Amendment Quote
    SBQQ__Quote__c amendedQuote = new SBQQ__Quote__c (
        SBQQ__StartDate__c = System.today(),
        Billing_Frequency__c = 'Annual',
        ApprovalStatus__c = 'Approved',
        Payment_Methods__c = 'Credit Card',
        SBQQ__PaymentTerms__c = 'On Receipt',
        SBQQ__SubscriptionTerm__c = 12,
        SBQQ__Type__c = 'Amendment',
        Auto_Renewal__c = true, // This value may be overridden by your flow
        Amendment_Start_Date__c = 'Immediately',
        SBQQ__Primary__c = true,
        SBQQ__MasterContract__c = newMaster.Id,
        SBQQ__Account__c = accRecord.Id,
        SBQQ__Opportunity2__c = oppRecord.Id
    );
    
    // This insert should now succeed because the flow can find a valid boolean value
    // on the original quote if it needs to.
    insert amendedQuote;
    
    // Add Quote Line to the Amendment
    SBQQ__QuoteLine__c sql = new SBQQ__QuoteLine__c(
        SBQQ__Quote__c = amendedQuote.Id, 
        SBQQ__Product__c = prod.Id, 
        Conga_Table_Number__c = 2, 
        SBQQ__StartDate__c = system.today(),
        SBQQ__NetPrice__c = 100.00
    );
    insert sql;
    
    accRecord.Next_Invoice_On__c = System.today();
    update accRecord;
    
    
    // Perform final updates on the amendment quote
    amendedQuote.Pilot__c = 'Free Trial';
//    amendedQuote.SBQQ__BillingFrequency__c = 'Quarterly';
    amendedQuote.Billing_Frequency__c = 'Quarterly';
    amendedQuote.Amendment_Start_Date__c = 'Next Billing Date';
    amendedQuote.SBQQ__PaymentTerms__c = 'On Receipt';
    update amendedQuote;
    
    test.stopTest();
}

    
    @isTest
    public static void testUpdateData1(){
    //    test.startTest();
        Opportunity opp = [Select id,Name from Opportunity where name='CPQ Opp 1'];
        Contact  businessCon = [Select id from Contact where email='test.shankar5666@birdeye.com'];
        opp.Business_Contact__c=businessCon.Id;
		
        update opp;
        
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
        test.startTest();
        insert quoteRecord;
        
        Id productId = [Select id from Product2 Limit 1].Id;
        SBQQ__QuoteLine__c sql = new SBQQ__QuoteLine__c(SBQQ__Quote__c = quoteRecord.Id, SBQQ__Product__c = productId, Conga_Table_Number__c = 2, SBQQ__StartDate__c = system.today(), SBQQ__Number__c = 10, SBQQ__Bundle__c = true);
        insert sql;
        test.stopTest();
            quoteRecord.SBQQ__Status__c = 'Proposal Presented';
            quoteRecord.Pilot__c = 'Free Trial';
            quoteRecord.Free_Months__c = 2;
            //quoteRecord.Show_individual_lines__c = false;
            quoteRecord.Total_Subscription_Fees__c = 300;
            update quoteRecord;
        //test.stopTest();
        
    }
    
    @isTest
    public static void testUpdateData2(){
        test.startTest();
        Opportunity opp = [Select id,Name from Opportunity where name='CPQ Opp 1'];
        Contact  businessCon = [Select id from Contact where email='test.shankar5666@birdeye.com'];
        opp.Business_Contact__c=businessCon.Id;
        update opp;
        
        SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
                                                         ApprovalStatus__c = 'Approved',
                                                         Payment_Methods__c = 'Credit Card',
                                                         SBQQ__PaymentTerms__c = 'On Receipt',
                                                         SBQQ__SubscriptionTerm__c = 12,
                                                         SBQQ__Opportunity2__c =  opp.Id,
                                                         Self_Amend__c = true,
                                                         SBQQ__Primary__c = true,
                                                         SBQQ__Status__c = 'Proposal Presented',
                                                         Total_Subscription_Fees__c = 200,
                                                         Show_individual_lines__c = true,
                                                         SBQQ__Type__c='Quote');
        
        insert quoteRecord;
        
        Id productId = [Select id from Product2 Limit 1].Id;
        SBQQ__QuoteLine__c sql = new SBQQ__QuoteLine__c(SBQQ__Quote__c = quoteRecord.Id, SBQQ__Product__c = productId, Conga_Table_Number__c = 1, SBQQ__StartDate__c = system.today(), SBQQ__Number__c = 10, SBQQ__Bundle__c = true);
        insert sql;
        
        	quoteRecord.SBQQ__Status__c = 'Contract Sent';
        	quoteRecord.Self_Amend__c = false;
            update quoteRecord;
        test.stopTest();
        
    }
    
    @isTest
    public static void testUpdateData3(){
        test.startTest();
        Opportunity opp = [Select id,Name from Opportunity where name='CPQ Opp 1'];
        Contact  businessCon = [Select id from Contact where email='test.shankar5666@birdeye.com'];
        opp.Business_Contact__c=businessCon.Id;
        update opp;
        
        SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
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
        
        
        
            Id productId = [Select id from Product2 where family='Software' Limit 1].Id;
            Id productId2 = [Select id from Product2 where ProductCode='OTS-PRF-SERV' Limit 1].Id;
            List<SBQQ__QuoteLine__c> sqlList = new List<SBQQ__QuoteLine__c>();  
            SBQQ__QuoteLine__c sql = new SBQQ__QuoteLine__c(SBQQ__Quote__c = quoteRecord.Id, SBQQ__Product__c = productId, Conga_Table_Number__c = 1, SBQQ__StartDate__c = system.today(), SBQQ__Number__c = 10, SBQQ__Bundle__c = true, Blended_rate__c = 200, SBQQ__Quantity__c = 2, SBQQ__NetPrice__c = 200);
            SBQQ__QuoteLine__c sql2 = new SBQQ__QuoteLine__c(SBQQ__Quote__c = quoteRecord.Id, SBQQ__Product__c = productId2, Conga_Table_Number__c = 1, SBQQ__StartDate__c = system.today(), SBQQ__Number__c = 10, SBQQ__Bundle__c = true, Blended_rate__c = 200, SBQQ__Quantity__c = 2, SBQQ__NetPrice__c = 200);   
            sqlList.add(sql);
            insert sqlList;
            CPQ_QuoteTriggerHandler.justIncrement();
        test.stopTest();
    }
    
    @isTest
    public static void testdeleteOpptyLineItems(){
        test.startTest();
        Opportunity opp = [Select id,Name from Opportunity where name='CPQ Opp 1'];        
        SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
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
        Map<Id, SBQQ__Quote__c> oldQuotes = new Map<Id, SBQQ__Quote__c>();
        oldQuotes.put(quoteRecord.Id, quoteRecord);
        Id productId = [Select id from Product2 where family='Software' Limit 1].Id;
        PricebookEntry pbEntry = [Select id from PricebookEntry where Product2Id =:productId limit 1];
        //test.startTest();
        OpportunityLineItem oli = new OpportunityLineItem(OpportunityId = opp.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.Id, TotalPrice = 100);
        insert oli;
        delete quoteRecord;
        test.stopTest();
        List<OpportunityLineItem> remainingOlis = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :opp.Id];
        //System.assertEquals(0, remainingOlis.size(), 'OLIs should be deleted by the trigger when primary quote is deleted');
        
    }
}