@isTest
private class CreateQuoteFromOpportunityControllerTest {
    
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
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add( new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
    }
    
    testMethod static void testMethod1() {
        Opportunity opp = [Select Id From Opportunity Limit 1];
        Test.startTest();
        	CreateQuoteFromOpportunityController con = new CreateQuoteFromOpportunityController(new ApexPages.StandardController(opp));
            PageReference pageRef = Page.CreateQuoteFromOpportunity;
            Test.setCurrentPage(pageRef);
            pageRef.getParameters().put('id',opp.id);
        	con.createQuoteAndRedirect();
        Test.stopTest();
    }

}