/*
    @Description :Test class for CPQ_invokeBillingSetupCPQAmend
	Created       : August 2, 2024    Pawan Thapa
*/
@isTest
Public Class CPQ_invokeBillingSetupCPQAmendTest
{
    
    //Test setup method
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
        
        lstOpportunity.add( new Opportunity(Self_Amend__c = true, Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Self_Amend__c = true, Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Location',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Self_Amend__c = true, Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Multiple',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Plan Upgrade',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Self_Amend__c = true, RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        system.debug('Channel Opportunity 1---->'+lstOpportunity.get(1));
        system.debug('Channel Opportunity 2---->'+lstOpportunity.get(2));
        Opportunity op=[Select id,Name,RecordType.name from Opportunity where RecordType.name ='Channel' LIMIT 1];
        system.debug('Channel Opportunity---->'+lstOpportunity.get(3));
        
        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductCode = 'Reviews AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Core Product',ProductCode = 'Core_Product',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Messenger',ProductCode = 'Messenger',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Interactions',ProductCode = 'Interactions',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Mass Texting',ProductCode = 'mass_texting',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'GSR',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Chatbot AI',ProductCode = 'Chatbot AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Ticketing',ProductCode = 'Ticketing',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Benchmarking',ProductCode = 'Benchmarking',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Insights',ProductCode = 'Insights',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Surveys AI',ProductCode = 'Surveys AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',ProductCode = 'ProfServ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Webchat & Messenger',ProductCode = 'Webchat & Messenger',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Managed services for review',ProductCode = 'MS_For_Reviews',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Managed services for Google',ProductCode = 'MS_For_Google',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Managed services for chats',ProductCode = 'MS_For_Chats',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Professional services - Custom analytics',ProductCode = 'PS_Custom_analytics',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Webchat_Messenger',ProductCode = 'Webchat_Messenger',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Managed services for reviews',ProductCode = 'Managed_services_for_reviews',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Social AI',ProductCode = 'Social AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Birdeye Pages',ProductCode = 'Birdeye_Pages',ProductType__c='Feature',isActive = true));
        
        lstProds.add(new Product2(Name = 'Referrals',ProductCode = 'Referrals',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Standard Integrations',ProductCode = 'Basic_Integrations',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Premium Integrations',ProductCode = 'Premium_Integrations',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Enterprise Integrations',ProductCode = 'Enterprise_Integrations',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'payments',ProductCode = 'payments',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Birdeye Prime',ProductCode = 'birdeye_prime',ProductType__c='Feature',isActive = true));
       //test recently created payment products
        lstProds.add(new Product2(Name = 'Card Not Present - Credit Cards (AMEX)',ProductCode = 'Payments_T2P_CDCard_AMEX',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Card Not Present - Credit Cards (Non-AMEX)',ProductCode = 'Payments_T2P_CDCard_M_V_D',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Card Not Present - Debit Cards',ProductCode = 'Payments_T2P_DBCard',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Card Present - Credit Cards (AMEX)',ProductCode = 'Card_Reader_Amex',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Card Present - Credit Cards (Non-AMEX)',ProductCode = 'Card_Reader_Credit_Card_M_V_D',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Card Present - Debit Cards',ProductCode = 'Card_Reader_Debit_Cards',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'ACH Payments',ProductCode = 'ACH',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Payments - Card Readers',ProductCode = 'Payments_Card_Readers',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Payments - Field Readers',ProductCode = 'Payments_Mobile_Card_Readers',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Payments Chargeback fees (each occurrence)',ProductCode = 'Chargeback_fees',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
        lstProds.add(new Product2(Name = 'Payments Integrations',ProductCode = 'Payments_Integrations',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Healthcare Listings',ProductCode = 'healthcare_listings',ProductType__c='Feature',isActive = true));
        
   		lstProds.add(new Product2(Name = 'Appointments',ProductCode = 'appointmentbookgoogle',ProductType__c='Feature',isActive = true));
		lstProds.add(new Product2(Name = 'Appointments Pro',ProductCode = 'appointments',ProductType__c='Feature',isActive = true));
        
        lstProds.add(new Product2(Name = 'Reviews Core AI',ProductCode = 'reviewslite',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings Core AI',ProductCode = 'listingslite',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings Healthcare',ProductCode = 'Healthcare_listings',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Listings Hospitality',ProductCode = 'Food_listings',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Messaging AI',ProductCode = 'Messaging AI',ProductType__c='Feature',isActive = true));
        
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct'  limit 1];
        oppObj.Stagename='Negotiate';
        oppObj.Plan_name__c=bundledProdId;
        Update oppObj;
        /*
        List<Payment_Tier__c> lstPmtTiers=new List<Payment_Tier__c>();
        lstPmtTiers.add(new Payment_Tier__c( Opportunity__c=oppObj.Id,Min_Amount__c=1,Max_Amount__c=99999,Service_Fee__c=1,Transaction_Fee__c=0.1) );
        insert lstPmtTiers;*/
        List<Opportunity> oppList = [Select id, stagename,Upsell_Type__c, Type from Opportunity];
        system.debug('oppList***'+oppList);
        Opportunity oppObj1 =[Select id, stagename,Upsell_Type__c from Opportunity WHERE Upsell_Type__c='Upsell Location' limit 1];
        oppObj1.Stagename='Negotiate';
        Update oppObj1;
        
        Opportunity oppObj2 =[Select id, stagename,Upsell_Type__c from Opportunity WHERE Upsell_Type__c='Upsell Multiple' limit 1];
        oppObj2.Stagename='Negotiate';
        Update oppObj2 ; 

        Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;
        Master_Config__c config = new Master_Config__c();
        config.Name = 'CustomPriceBook';
        config.FieldValue__c = customPB.Id;
        insert config;
    //    Id pricebookId = [Select id from Pricebook2 where id=:customPB.Id].Id;
        Id pricebookId = Test.getStandardPricebookId();
    

        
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
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(39).id,Included__c=true,Is_Addon_Editable__c=false));
        //Payment
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(29).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(30).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(31).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(32).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(33).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(34).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(35).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(36).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(37).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(38).id,Included__c=true,Is_Addon_Editable__c=false));
              
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(41).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(42).id,Included__c=true,Is_Addon_Editable__c=false));
        
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(43).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(44).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(45).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(46).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(47).id,Included__c=true,Is_Addon_Editable__c=false));
        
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
        
        insert lstResellers;
        
        
    }
    
    @isTest
    static void BillingCalloutTest(){
         
        list<Opportunity> lstopp =[Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Name='Test Opp Contarct'  limit 1];
        lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Skipped';
        lstopp.get(0).Payment_Status__c = 'Paid';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        Update lstopp;
        Test.stopTest();    
    }
    
    /*@isTest
    static void BillingCalloutTest2(){
        
        list<Opportunity> lstopp=new list<Opportunity> ([Select stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE stageName='Negotiate' AND Upsell_Type__c='Upsell Location'  limit 1]);
        
    	lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Skipped';
        lstopp.get(0).Payment_Status__c = 'Paid';
        lstopp.get(0).Self_Amend__c = true;
        Test.startTest();
        update lstopp;
        Test.stopTest();
        
    }*/
   
    @isTest
    static void ResellerBillingTest(){
        Test.startTest();
        list<Opportunity> lstopp =[Select Id, stagename,Payment_Status__c,Onboard_Status__c from Opportunity  WHERE RecordType.Name='Channel'   limit 1];
    	lstopp.get(0).Stagename='Closed Won';
        lstopp.get(0).Onboard_Status__c='Skipped';
        lstopp.get(0).Payment_Status__c = 'Paid';
   
        Update lstopp;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
        
        Test.stopTest();
    
    }
  
}