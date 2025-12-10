@isTest
private class FieldSetComponentControllerTest {

    
    /*
    @Name:Om Shankar/Faisal Khan
    @Change:New
    @Created Date:- 26 Feb 2020
    @Description :Test class for FieldSetComponentController
    */
    @testsetup
    public static Void testsetup()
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
        
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Is_Supported__c=true,Integration_Type__c='3rd Patry - Sikka,BirdEye - SFTP',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        lstCRMDetails.add(new CRM_Detail__c(Name='QuickBooks Online',Is_Supported__c=true,Integration_Type__c='BirdEye - SFTP',Version__c='Online'));
        lstCRMDetails.add(new CRM_Detail__c(Name='Xero',Is_Supported__c=true,Integration_Type__c='BirdEye - SFTP,v1.0'));
        lstCRMDetails.add(new CRM_Detail__c(Name='Square',Is_Supported__c=true,Integration_Type__c='BirdEye - SFTP',version__c='v1,v2,v3'));
        lstCRMDetails.add(new CRM_Detail__c(Name='Acuity Scheduling',Is_Supported__c=true,version__c='v1,v2,v3'));
        lstCRMDetails.add(new CRM_Detail__c(Name='Square',Is_Supported__c=true,Integration_Type__c='BirdEye - SFTP,3rd Patry - Sikka',version__c='v1'));

        insert lstCRMDetails;
        
             
        List<API_Config__c> lstAPIConfig=new List<API_Config__c>();
        lstAPIConfig.add(new API_Config__c(Name='SignupAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/signup',Enabled__c=true,Time_Out__c=8,Type__c='SignupAPI'));
        lstAPIConfig.add(new API_Config__c(Name='ValidateAddressAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/recurly/validateaddress',Enabled__c=true,Time_Out__c=8,Type__c='ValidateAddressAPI'));
        lstAPIConfig.add(new API_Config__c(Name='ValidateNumberAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/validatenumber?',Enabled__c=true,Time_Out__c=8,Type__c='ValidateNumber'));
        lstAPIConfig.add(new API_Config__c(Name='MultiLocationAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/convertToEnterprise/',Enabled__c=true,Time_Out__c=8,Type__c='MultiLocationAPI'));
        lstAPIConfig.add(new API_Config__c(Name='RestoreAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/restore/',Enabled__c=true,Time_Out__c=8,Type__c='RestoreAPI'));
        lstAPIConfig.add(new API_Config__c(Name='ContractPageLink',API_URL__c='https://qabizappsapi.birdeye.com/operations/billing/send/contractPageLink?oppId=',Enabled__c=true));
        lstAPIConfig.add(new API_Config__c(Name='VoidContract',API_URL__c='https://qabizappsapi.birdeye.com/operations/sfdc/webflow/voidcontract/',Enabled__c=true));
        insert lstAPIConfig;
         
        List<Account> accounts = new List<Account>();
        
        Account acc = new Account(name='Test',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),website='www.googlex.com');
        Account acc1 = new Account(name='Test channel',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),website='www.googley.com');
        Account acc2 = new Account(name='Test SMBWebFlow Account',Birdeye_Entity__c = 'Birdeye US',BillingStreet='Mesa',BillingCity='Mesa',BillingState='Arizona',BillingCountry='United States',BillingPostalCode='80026',segment__c='Small Business',Industry='Beauty',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),website='www.googlez.com');
        accounts.add(acc);
        accounts.add(acc1);
        accounts.add(acc2);
        
        Insert accounts;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111111122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;*/
        Id recordSMB=[Select Id from Recordtype where name!='Channel' and SobjectType='Opportunity' LIMIT 1].id;
        Id recordChannel=[Select Id from Recordtype where name='Channel' and SobjectType='Opportunity' LIMIT 1].id;
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,recordtypeid=recordSMB,Contract_Approval_Status__c='Approved',Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,recordtypeid=recordSMB,Type='New Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,recordtypeid=recordSMB,Type='Existing Business',Term__c='Annual',name='Test Existing MMENT',Stagename='Qualify',CloseDate=datetime.now().date()));
		lstOpportunity.add( new Opportunity(Accountid=acc1.id,recordtypeid=recordChannel,Type='New Business',Term__c='Annual',name='Test channel opp',Stagename='Qualify',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc1.id,recordtypeid=recordChannel,Type='New Business',Term__c='Annual',name='Test channel opp',Stagename='Qualify',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc2.id,recordtypeid=recordSMB,Type='New Business',Term__c='Annual',name='Test SmbWebFlow Opp',Stagename='Align',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date(),Docusign_Status__c='Sent'));
        insert lstOpportunity;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 

        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        oppObj.Stagename='Negotiate';
        Update oppObj;
        
        
        Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        Id customPricebookId = [Select id from Pricebook2 where id=:customPB.Id].Id;
        
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Dominate',ProductCode = 'PLAN-DOM ',ProductType__c='Bundle',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews Core',ProductCode = 'SW-REV-LITE ',ProductType__c='Feature',isActive = true));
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
    
    static testMethod void getFieldSetMemberTest(){
        
        Test.startTest();
        FieldSetComponentController.getFieldSetMember('Opportunity','Channel_Closed_Lost');
        Opportunity opp;
        FieldSetComponentController.doUpsertObjects(opp);
        FieldSetComponentController.RestResponseWrapper res = new FieldSetComponentController.RestResponseWrapper();
        FieldSetComponentController.CommonWrapper com = new FieldSetComponentController.CommonWrapper();
        List<Opportunity> lstOpty=[Select id,name from Opportunity LIMIT 1];
        FieldSetComponentController.getDocuSignStatus(lstOpty.get(0).id);
        Test.StopTest(); 
    } 
    
    
    static testMethod void test2(){
        
        Test.startTest();
       
        FieldSetComponentController.getCRMDetail();
        List<Opportunity> lstOpty=[Select id,name from Opportunity LIMIT 1];
        FieldSetComponentController.checkEditAccess(lstOpty.get(0).id);
        FieldSetComponentController.checkAccountNumber(lstOpty.get(0).id);
        FieldSetComponentController.getOpportunityDetails(lstOpty.get(0).id,'sendDocument');
        FieldSetComponentController.getOppDetailsBeforePayment(lstOpty.get(0).id);

        List<Account> lstAccount=[Select id,Name,ABN_NZBN_VAT_Number__c,No_Texting_Registration__c from Account LIMIT 1];
        List<CRM_Detail__c> lstCRM=[Select id,Name from CRM_Detail__c Where Name = 'Square' LIMIT 1];
        // public static void saveImplementationDetails(String clientName, String intType, String selectedVersion, String selectedRecord, String oppId,string implementationPlan,Integer expectedCheckin /*,string contractType */){
        FieldSetComponentController.saveImplementationDetails('Square',lstCRM.get(0).Id,'BirdEye - API','v1',userinfo.getuserid(),'google.com',lstOpty.get(0).id,'Standard',10,'test','test','test','test',lstAccount[0]);
        FieldSetComponentController.validateBeforeSending(lstOpty.get(0).id);
        lstOpty[0].type='Existing Business';
        update lstOpty[0];
        FieldSetComponentController.checkRecutlySubAddOnsBeforePayment(lstOpty.get(0).id);
        FieldSetComponentController.submitForApprovalNew(lstOpty.get(0).id);
        List<Opportunity> lstOpty1=[Select id,name from Opportunity where Name='Test Existing MMENT' LIMIT 1];
        FieldSetComponentController.submitForApprovalNew(lstOpty1.get(0).id);

        Test.StopTest(); 
    } 
    
    static testMethod void test3(){
        
        Test.startTest();
        
        List<Opportunity> lstOpty=[Select id,AccountId,name from Opportunity LIMIT 1];
        List<Account> lstAccount=[Select id,Name from Account LIMIT 1];
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
         FieldSetComponentController.convertToMultilocation('12345678',lstOpty.get(0).id);
         FieldSetComponentController.checkContractStatus(lstOpty.get(0).id);
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
         string optyId=lstOpty[0].Id;
          FieldSetComponentController.submitForApprovalNew(optyId);
         
         
       /*List<Opportunity> lstOpty1=[Select id,AccountId,name from Opportunity WHERE upsell_type__c='Re-Contract' LIMIT 1];
          system.debug('Approval process'+lstOpty1);
          FieldSetComponentController.submitForApprovalNew(lstOpty1.get(0).id);*/
         
          List<Opportunity> lstOpty2=[Select id,AccountId,name from Opportunity WHERE RecordType.Name!='Channel' LIMIT 1];
          system.debug('Approval process'+lstOpty2);
          FieldSetComponentController.submitForApprovalNew(lstOpty2.get(0).id);
          
          
          
        //FieldSetComponentController.saveImplementationDetails('AbelDent','Sikka Implementation','v1.0',Userinfo.getUserId(),lstOpty[0].Id);

        Test.StopTest(); 
    }
   @isTest
    static void testRestoreAccountApi(){
       
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseFieldSetComp());
        Test.startTest();
        FieldSetComponentController.RestoreAccountApi('21132135');
        Test.StopTest(); 
    } 
    
    @isTest
    static void testReOpenOpportunity(){
    	List<Opportunity> lstOpty=[Select id,AccountId,name from Opportunity LIMIT 1];
        FieldSetComponentController.reOpenOpportunity(lstOpty[0].Id, 'Align', Date.today());
    }
    
    @isTest
    static void testgetPicklistOptions(){
    	Test.startTest();
        	FieldSetComponentController.getPicklistOptions('Opportunity', 'StageName');
        Test.StopTest(); 
        
    }
    
  /*  @isTest 
    static void testManualContractForDocuSign(){
        List<Opportunity> lstOpty=[Select id,AccountId,name from Opportunity LIMIT 1];
        FieldSetComponentController.manualContractForDocuSign(lstOpty[0].Id);
        
    } */
    
    @isTest 
    static void testUpdateApprovalsOnPartnerClientChange(){
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where Type = 'New Business' AND Opportunity_Sales_Segment__c = 'Channel' AND Account.Birdeye_Entity__c='Birdeye US'
                                   AND Billed_Locations__c > 0 LIMIT 1]; 
   
        FieldSetComponentController.updateApprovalsOnPartnerClientChange(lstOpty[0].Id, 1);
        lstOpty[0].Levels_of_approval_Needed__c = '-COO';
        lstOpty[0].Approval_Type__c = 'Prevent Partner deals with less than 70% locations requires:COO';
        update lstOpty[0];
        
        FieldSetComponentController.updateApprovalsOnPartnerClientChange(lstOpty[0].Id, null);
        
        lstOpty[0].Billed_Locations__c = 0;
        update lstOpty[0];
        try{
            FieldSetComponentController.updateApprovalsOnPartnerClientChange(lstOpty[0].Id, 1);
        }
        catch(exception e){
            
        }
    }
    
    @isTest
    public static void testSendSbFlowInfo()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        system.debug('lstOpty'+lstOpty);
        
        Test.setMock(HttpCalloutMock.class, new BillFlowUtilityMock(202));
        Integer responseCode = FieldSetComponentController.sendSbFlowInfo(lstOpty[0].Id);
        Opportunity updatedOpp = [SELECT Id, Docusign_Status__c, Opportunity_Web_Checkout_Status__c, SMB_WebFlow_Date_Time__c, SMB_Self_Serve_Flow__c FROM Opportunity WHERE Id = :lstOpty[0].Id];
        
        Test.startTest();
        FieldSetComponentController.voidContract(updatedOpp.Id);
        //FieldSetComponentController.updatetheOppRecord(updatedOpp.Id, 'New');
        Test.stopTest();
        
    }
    
    @isTest
    public static void testSubmitForSALVPApproval()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Test.startTest();
        	FieldSetComponentController.submitForSALVPApproval(lstOpty[0].Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testSALOpportunityData()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Test.startTest();
        	FieldSetComponentController.SALOpportunityData(lstOpty[0].Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testGetValidUserForApproval()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Test.startTest();
        	FieldSetComponentController.getValidUserForApproval(lstOpty[0].Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testsendForDemoSQLApprovalValidation()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Test.startTest();
        	FieldSetComponentController.sendForDemoSQLApprovalValidation(lstOpty[0].Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testsendForDemoSQLApproval()
    {
        //List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Account acc = new Account(name='test11',Birdeye_Entity__c = 'Birdeye US', accountnumber='511321332',segment__c='Enterprise', Total_Past_Due__c =500, Parentid = null ,Type='Customer',MRR__c =1000.00);
        insert acc;
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111114122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        Date db = date.today().addDays(-80);
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Discovery',CloseDate=db, Type='New Business',Opportunity_Sales_Segment__c='Channel'));
        insert lstOpportunity;
        lstOpportunity[0].Opportunity_Sales_Segment__c='Channel';
        update lstOpportunity;
        Test.startTest();
        	FieldSetComponentController.sendForDemoSQLApproval(lstOpportunity[0].Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testsendSQLApprovalRejectApprove()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Test.startTest();
        FieldSetComponentController.sendSQLApprovalRejectApprove(new SET<ID>{lstOpty[0].Id});
        Test.stopTest();
    }
    
    
	@isTest
    public static void testUpdatetheOppRecord()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
        Test.startTest();
        //FieldSetComponentController.updatetheOppRecord(lstOpty[0].Id,'New');
        Test.stopTest();
    }
	
	@isTest
    public static void testvoidCpqWebCheckoutContract()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
		lstOpty[0].Docusign_Status__c = 'Sent';
		update lstOpty;
		SBQQ__Quote__c quote = new SBQQ__Quote__c(SBQQ__Opportunity2__c=lstOpty[0].Id );
        insert quote;
        Test.startTest();
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        FieldSetComponentController.voidCpqWebCheckoutContract(quote.Id);
        Test.stopTest();
    }
	
	@isTest
    public static void testsendSbFlowInfoCpq()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
		lstOpty[0].Docusign_Status__c = 'Sent';
		update lstOpty;
		SBQQ__Quote__c quote = new SBQQ__Quote__c(SBQQ__Opportunity2__c=lstOpty[0].Id );
        insert quote;
        Test.startTest();
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi(202));
        FieldSetComponentController.sendSbFlowInfoCpq(quote.Id);
        Test.stopTest();
    }
	
	@isTest
    public static void testsendProposalforcpq()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
		lstOpty[0].Docusign_Status__c = 'Sent';
		update lstOpty;
		SBQQ__Quote__c quote = new SBQQ__Quote__c(SBQQ__Opportunity2__c=lstOpty[0].Id );
        insert quote;
        Test.startTest();

        FieldSetComponentController.sendProposalforcpq(quote.Id);
        Test.stopTest();
    }
	@isTest
    public static void testgetTemplateId()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,RecordTypeId,name,Type,Upsell_Type__c, Billed_Locations__c,Account.BillingCountry,Account.Industry,Account.Segment__c from Opportunity where name='Test SmbWebFlow Opp' LIMIT 1];
		lstOpty[0].SMB_Self_Serve_Flow__c = true;
		lstOpty[0].Pilot_Type__c = 'Free Trail';
        lstOpty[0].Account.Industry = 'Healthcare';
        
		//update lstOpty;

        Test.startTest();
			FieldSetComponentController.getTemplateId(lstOpty[0],'generateProposal');
        Test.stopTest();
    }
    
    @isTest
    public static void testSyncOppAndQuote()
    {
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c,SBQQ__PrimaryQuote__c,Payment_Status__c,stagename from Opportunity where name='Test Opp Contarct' LIMIT 1];
        
		SBQQ__Quote__c quote = new SBQQ__Quote__c(SBQQ__Opportunity2__c=lstOpty[0].Id );
        insert quote;
        
        lstOpty[0].SBQQ__PrimaryQuote__c = quote.Id;
        lstOpty[0].Payment_Status__c = '';
        lstOpty[0].stagename = 'Finalize';
		update lstOpty;
        
        Test.startTest();
			FieldSetComponentController.syncOppAndQuote(lstOpty[0].Id);
        	FieldSetComponentController.getOppDetailsBeforePayment(lstOpty[0].Id);
        
        Test.stopTest();
    }
	
	
}