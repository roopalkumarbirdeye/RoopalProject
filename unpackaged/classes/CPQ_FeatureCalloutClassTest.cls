@isTest
public class CPQ_FeatureCalloutClassTest {
    
    @testsetup
    Public static Void testsetup()
    {
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(name='RestoreAPI',API_URL__c='http://demo13.birdeye.com:8080/resources/v1/business/restore/{account-number}?skipClosedCheck=true',BirdEye_API_Key__c='',Type__c='RestoreAPI'));
        lstApiConfig.add(new API_Config__c(name='BillingSetup',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7xyzzzzzzswerrrr',Type__c='billingSetup'));
        lstApiConfig.add(new API_Config__c(name='UpdateFeature',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7xyzzzzzzswerrrr',Type__c='UpdateFeature'));
        lstApiConfig.add(new API_Config__c(name='Getproductfeatures',API_URL__c='http://demo13.birdeye.com:8080/resources/v1/business/{businessNum}/getproductfeatures?api_key={apiKey}',BirdEye_API_Key__c='uu7xyzzzzzzswerrrr',Type__c='Getproductfeatures'));
        lstApiConfig.add(new API_Config__c(name='PricingTierApi',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/<businessNumber>/pricingtier?api_key=<apiKey>',BirdEye_API_Key__c='uu7xyzzzzzzswerrrr',Type__c='PricingTierApi'));
        insert lstApiConfig;
        
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        insert lstCRMDetails;
        List<Account> lstAccount =new List<Account>();
        lstAccount.add( new Account(name='Test',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567890',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccount.add(  new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567891',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        Insert lstAccount;
        
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111111122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= lstAccount.get(0).id;
        objContact.user_title__c='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Is_POC_Available__c=true;
        objContact.title='Implementation POC';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        
        Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        
        lstOpportunity.add( new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Location',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Multiple',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Plan Upgrade',Stagename='Qualify',CloseDate=datetime.now().date()));
        //Channel Opp
        lstOpportunity.add( new Opportunity(RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Plan Upgrade 2',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct2',Stagename='Qualify',CloseDate=datetime.now().date()));
        
        insert lstOpportunity;
        Opportunity op=[Select id,Name,RecordType.name from Opportunity where RecordType.name ='Channel' and Name ='Test Opp Contarct2' LIMIT 1];
        Opportunity op2=[Select id,Name,RecordType.name from Opportunity where RecordType.name ='Channel' and Name ='Test Plan Upgrade 2' LIMIT 1];
        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Dominate',ProductCode = 'PLAN-DOM ',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews Core',ProductCode = 'SW-REV-LITE ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews Core AI',ProductCode = 'SW-REVCOREAI ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductCode = 'SW-REVAI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews',ProductCode = 'SW-REV',ProductType__c='Feature',isActive = true));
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
        lstProds.add(new Product2(Name = 'Competitors AI',ProductCode = 'SW-BNCAI',ProductType__c='Feature',isActive = true));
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
        lstProds.add(new Product2(Name = 'Yelp Reviews',ProductCode = 'SW-REV-YELP',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Yelp Listings',ProductCode = 'SW-LST-YELP',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Yelp Bundle',ProductCode = 'SW-YELP-BUN',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Search AI',ProductCode = 'SW-SRCH-AI',ProductType__c='Feature',isActive = true));
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        oppObj.Stagename='Negotiate';
        oppObj.Plan_name__c=bundledProdId;
        Update oppObj;
        /*
        List<Payment_Tier__c> lstPmtTiers=new List<Payment_Tier__c>();
        lstPmtTiers.add(new Payment_Tier__c( Opportunity__c=oppObj.Id,Min_Amount__c=1,Max_Amount__c=99999,Service_Fee__c=1,Transaction_Fee__c=0.1) );
        insert lstPmtTiers;*/
        List<Opportunity> oppList = [Select id, stagename,Upsell_Type__c, Type from Opportunity];
        Opportunity oppObj1 =[Select id, stagename,Upsell_Type__c from Opportunity WHERE Upsell_Type__c='Upsell Location' limit 1];
        oppObj1.Stagename='Negotiate';
        Update oppObj1;
        
        Opportunity oppObj2 =[Select id, stagename,Upsell_Type__c from Opportunity WHERE Upsell_Type__c='Upsell Multiple' limit 1];
        oppObj2.Stagename='Negotiate';
        Update oppObj2 ; 
        //Id pricebookId = [SELECT Id FROM Pricebook2 where name ='Direct Customers' Limit 1].Id;
        Id pricebookId = Test.getStandardPricebookId();
        
        Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;
        Master_Config__c config = new Master_Config__c();
        config.Name = 'CustomPriceBook';
        config.FieldValue__c = customPB.Id;
        insert config;
    //    Id pricebookId = [Select id from Pricebook2 where id=:customPB.Id].Id;
        
        //Create Bundle_Feature__c
        List<SBQQ__ProductOption__c> lstBunFeatures=new List<SBQQ__ProductOption__c>();
        //Dominate
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(8).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(11).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(59).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(60).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(61).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(0).Id,SBQQ__OptionalSKU__c = lstProds.get(62).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Flex
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(59).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(60).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(61).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(45).Id,SBQQ__OptionalSKU__c = lstProds.get(62).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Growth
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(8).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(59).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(60).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(61).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(46).Id,SBQQ__OptionalSKU__c = lstProds.get(62).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));

        //starter
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(59).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(60).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(61).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(49).Id,SBQQ__OptionalSKU__c = lstProds.get(62).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Enterprise
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(53).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(59).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(60).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(61).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(62).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        
        //Reseller Cobranded
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(47).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(47).Id,SBQQ__OptionalSKU__c = lstProds.get(59).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(47).Id,SBQQ__OptionalSKU__c = lstProds.get(60).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(47).Id,SBQQ__OptionalSKU__c = lstProds.get(61).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(47).Id,SBQQ__OptionalSKU__c = lstProds.get(62).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Reseller Whitelabel
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(48).Id,SBQQ__OptionalSKU__c = lstProds.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(48).Id,SBQQ__OptionalSKU__c = lstProds.get(59).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(48).Id,SBQQ__OptionalSKU__c = lstProds.get(60).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(48).Id,SBQQ__OptionalSKU__c = lstProds.get(61).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=lstProds.get(48).Id,SBQQ__OptionalSKU__c = lstProds.get(62).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        insert lstBunFeatures;
        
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
        //payment`   ./v;gyh.uplhjngolbg;r,,l ;'p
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
        //pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(40).Id,UnitPrice = 50.00,IsActive = true));
        //pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(35).Id,UnitPrice = 150.00,IsActive = true));
        
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(41).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(42).Id,UnitPrice = 50.00,IsActive = true));
        
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(43).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(44).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(45).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(46).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(47).Id,UnitPrice = 50.00,IsActive = true));
        
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(59).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(60).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(61).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(62).Id,UnitPrice = 50.00,IsActive = true));
        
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
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(14).Id,TotalPrice = 10 * pbEntry.get(14).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(15).Id,TotalPrice = 10 * pbEntry.get(15).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(17).Id,TotalPrice = 10 * pbEntry.get(17).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(18).Id,TotalPrice = 10 * pbEntry.get(18).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(19).Id,TotalPrice = 10 * pbEntry.get(19).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(20).Id,TotalPrice = 10 * pbEntry.get(20).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(21).Id,TotalPrice = 10 * pbEntry.get(21).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(22).Id,TotalPrice = 10 * pbEntry.get(22).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(23).Id,TotalPrice = 10 * pbEntry.get(23).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(24).Id,TotalPrice = 10 * pbEntry.get(24).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(25).Id,TotalPrice = 10 * pbEntry.get(25).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(26).Id,TotalPrice = 10 * pbEntry.get(26).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(27).Id,TotalPrice = 10 * pbEntry.get(27).UnitPrice));
        //add payment products as line items
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(29).Id,TotalPrice = 10 * pbEntry.get(23).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(30).Id,TotalPrice = 10 * pbEntry.get(24).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(31).Id,TotalPrice = 10 * pbEntry.get(25).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(32).Id,TotalPrice = 10 * pbEntry.get(26).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(33).Id,TotalPrice = 10 * pbEntry.get(27).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(34).Id,TotalPrice = 10 * pbEntry.get(23).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(35).Id,TotalPrice = 10 * pbEntry.get(24).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(36).Id,TotalPrice = 10 * pbEntry.get(25).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=3,Transaction_Fee_Sell_Price_Max__c=10));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(37).Id,TotalPrice = 10 * pbEntry.get(26).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(39).Id,TotalPrice = 10 * pbEntry.get(39).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(40).Id,TotalPrice = 10 * pbEntry.get(40).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(41).Id,TotalPrice = 10 * pbEntry.get(41).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(42).Id,TotalPrice = 10 * pbEntry.get(42).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(43).Id,TotalPrice = 10 * pbEntry.get(43).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(44).Id,TotalPrice = 10 * pbEntry.get(44).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(45).Id,TotalPrice = 10 * pbEntry.get(45).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        
        //lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(38).Id,TotalPrice = 10 * pbEntry.get(27).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        //lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(39).Id,TotalPrice = 10 * pbEntry.get(27).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        //lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 1,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(39).Id,TotalPrice = 10 * pbEntry.get(40).UnitPrice,Service_Fee_Sell_Price__c=2.49,Transaction_Fee_Sell_Price__c=0.30));
        //add payment products as line items
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        //for type channel opportunity
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(14).Id,TotalPrice = 10 * pbEntry.get(14).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(28).Id,TotalPrice = 10 * pbEntry.get(28).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(29).Id,TotalPrice = 10 * pbEntry.get(29).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(30).Id,TotalPrice = 10 * pbEntry.get(30).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(31).Id,TotalPrice = 10 * pbEntry.get(31).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(32).Id,TotalPrice = 10 * pbEntry.get(32).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(33).Id,TotalPrice = 10 * pbEntry.get(33).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(34).Id,TotalPrice = 10 * pbEntry.get(34).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(35).Id,TotalPrice = 10 * pbEntry.get(35).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(36).Id,TotalPrice = 10 * pbEntry.get(36).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(37).Id,TotalPrice = 10 * pbEntry.get(37).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(38).Id,TotalPrice = 10 * pbEntry.get(38).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(37).Id,TotalPrice = 10 * pbEntry.get(37).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op2.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(38).Id,TotalPrice = 10 * pbEntry.get(38).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(45).Id,TotalPrice = 10 * pbEntry.get(37).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(46).Id,TotalPrice = 10 * pbEntry.get(38).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(47).Id,TotalPrice = 10 * pbEntry.get(37).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(48).Id,TotalPrice = 10 * pbEntry.get(38).UnitPrice));
        //lstLineItems.add(new OpportunityLineItem(OpportunityId = op.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(38).Id,TotalPrice = 10 * pbEntry.get(38).UnitPrice));
        insert lstLineItems;
        
        id accIdd=lstAccount.get(1).id;
        List<Reseller_Billing__c> lstResellers = new List<Reseller_Billing__c>();
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(0).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=1,End_Qty__c=9,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(1).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=1,End_Qty__c=9,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(2).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10,End_Qty__c=49,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(3).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=50,End_Qty__c=90,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(4).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=100,End_Qty__c=499,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(5).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=500,End_Qty__c=999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(6).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=1000,End_Qty__c=1999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(7).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=2000,End_Qty__c=4999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(8).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=5000,End_Qty__c=9900,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(9).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(10).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(11).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(12).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(13).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=500,End_Qty__c=999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(14).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=1000,End_Qty__c=1999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(15).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=2000,End_Qty__c=4999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(16).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=5000,End_Qty__c=9900,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(17).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(18).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(19).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(20).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(21).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(22).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(23).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=500,End_Qty__c=999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(24).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=1000,End_Qty__c=1999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(25).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=2000,End_Qty__c=4999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(26).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=5000,End_Qty__c=9900,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(27).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(28).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(29).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(30).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(41).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(42).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(43).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(44).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(45).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(46).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(47).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        
        
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(46).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op2.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(47).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op2.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(59).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(60).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(61).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        lstResellers.add(new Reseller_Billing__c(Product__c = lstProds.get(62).Id,Account__c=accIdd,List_Price__c=100,Opportunity__c=op.Id,Price__c=100,Min_Qty__c=10,Start_Qty__c=10000,End_Qty__c=999999,Type__c='Tier'));
        insert lstResellers;
    }
    
    public static  testmethod void FeatureCalloutTest(){
        
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Name='Test Opp Contarct'  limit 1];
        lstopp.get(0).Payment_Status__c='Paid';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();        
        Update lstopp;
        //lstopp=new list<Opportunity> ([Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Upsell_Type__c='Upsell Location'  limit 1]);        System.debug('lstopp---->'+lstopp);
        //lstopp.get(0).Payment_Status__c='Paid';
        //update lstopp;
        
        Account acc = [Select id,Name,AccountNumber from Account where name='Test'];
        Opportunity oppRecord = new Opportunity(Accountid=acc.id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Location',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date());
        insert oppRecord;
        
        Opportunity insertedOpp = [Select id,Name,AccountId, Account.AccountNumber,Type,Upsell_Type__c from Opportunity where id=:oppRecord.Id];
        Set<Id> opptyId = new Set<Id>();
        opptyId.add(insertedOpp.Id);
        CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(opptyId);
        Test.stopTest();
    }
    
    public static  testmethod void FeatureCalloutTest3(){
        
        list<Opportunity> lstopp =[Select Id,stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE Name='Test Opp Contarct2'  limit 1];
        lstopp.get(0).Payment_Status__c='Paid';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();        
        Update lstopp;
        
        Set<Id> opptyId = new Set<Id>();
        opptyId.add(lstopp.get(0).Id);
        CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(opptyId);
        Test.stopTest();
    }
    
    public static  testmethod void BillingCalloutTest(){
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Name='Test Opp Contarct'  limit 1];
        lstopp.get(0).Onboard_Status__c='Scheduled';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        Update lstopp;
        //lstopp=new list<Opportunity> ([Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Upsell_Type__c='Upsell Location'  limit 1]);
        //lstopp.get(0).Onboard_Status__c='Scheduled';
        //update lstopp;
        Test.stopTest();
    }
    
    public static  testmethod void PlanUpgradeFeatureTest(){
        Test.startTest();
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Upsell_Type__c='Upsell Multiple'  limit 1];
        lstopp.get(0).Payment_Status__c='Paid';
        Update lstopp;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
        
        
        Test.stopTest();
    }
    
    public static  testmethod void PlanUpgradeTest(){
        
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Upsell_Type__c='Upsell Multiple'  limit 1];
        lstopp.get(0).Onboard_Status__c='Scheduled';
        Test.startTest();
        Update lstopp;
        Test.stopTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
    }
    
    public static  testmethod void PlanUpgradeTest2(){
        
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE name ='Test Plan Upgrade 2' limit 1];
        lstopp.get(0).stageName='Negotiate';
        lstopp.get(0).Onboard_Status__c='Scheduled';
        Test.startTest();
        Update lstopp;
        Test.stopTest();
        Set<Id> oppIdSet = new Set<Id>();
        oppIdSet.add(lstopp.get(0).Id);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
        
        CPQ_BillingSetupCalloutClass.invokeBillingSetupCPQ(oppIdSet);
        CPQ_BillingSetupCalloutClass.invokePilotActivation(oppIdSet);
        CPQ_BillingSetupCalloutClass.invokePilotDeactivation(oppIdSet);
        
    }
    
    public static testmethod void ExceptionTest(){
        Test.startTest();
        CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(null);
        Test.stopTest();
    }
    
    /*public static  testmethod void activatePlanTest(){
         
        list<Opportunity> lstopp =[Select Id,Type,stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Upsell_Type__c='Upsell Location'  limit 1];
        set<id> optyId=new set<Id>();
        optyId.add(lstopp.get(0).Id);
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
        Test.startTest();
        CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(optyId);
        Test.stopTest();
    
    }*/
    
    public static  testmethod void FeatureCalloutTest2(){
        Account acc = [Select id,Name,AccountNumber from Account where name='Test'];
        list<Opportunity> lstopp =[Select Id, Name from Opportunity  WHERE stageName='Negotiate' AND Name='Test Opp Contarct'  limit 1];
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        
        Test.startTest();
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        Id pricebookId = Test.getStandardPricebookId();

        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        /*
        List<Bundle_Feature__c> lstBunFeatures=new List<Bundle_Feature__c>();
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(1).id,Included__c=true,Is_Addon_Editable__c=false));
        insert lstBunFeatures;
        */
        List<PricebookEntry>pbEntry=new List<PricebookEntry>();
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        insert pbEntry;
        
     /*   ServiceContract ctObj= new ServiceContract();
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
        insert ctObj;
        
        ContractLineItem cli=new ContractLineItem();
        cli.Description='Creating the Contract Line items';
        cli.ServiceContractid=ctObj.id;
        cli.Opportunity__c=lstopp.get(0).Id;
        cli.PricebookEntryId=pbEntry.get(0).id;
        cli.UnitPrice=200;
        cli.Quantity=2;
        insert cli; */
        
        Opportunity oppRecord = new Opportunity(Accountid=acc.id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Product Swap',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date(), Existing_Plan_In_Product_Swap__c='Appointments;Referrals;Social;');
        insert oppRecord;
        
        Opportunity insertedOpp = [Select id,Name,AccountId, Account.AccountNumber,Type,Upsell_Type__c from Opportunity where id=:oppRecord.Id];
        Set<Id> opptyId = new Set<Id>();
        opptyId.add(insertedOpp.Id);

        
        CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(opptyId);
        
        Test.stopTest();
    
    }
    
    @isTest
    public static  void testreturnPriceValue(){
        CPQ_FeatureRequestBody.returnPriceValue(20,20);
    }
    
    @isTest
    public static  void testCalculateUnitPrice(){
        CPQ_FeatureRequestBody.calculateUnitPrice(20,20,'New Business');
    }

     static testmethod void testIncrement() {
        CPQ_FeatureRequestBody.justIncrement();
		UpsellSelectProdDetailHelper.justIncrement();
    }

}