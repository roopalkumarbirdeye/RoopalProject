@isTest
private class LocationLevelBillingControllerTest {
    
      
    @testsetup
    public static Void testsetup()
    {
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        LIST<API_Config__c> apiConfig = new LIST<API_Config__c>();
        API_Config__c ap1=new API_Config__c(name='countryandphonecode',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
	    API_Config__c ap2=new API_Config__c(name='fetchalllocationsfromdashboard',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        API_Config__c ap3=new API_Config__c(name='enterprisechildlocation',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);

        apiConfig.add(ap1);
        apiConfig.add(ap2);
        apiConfig.add(ap3);
        insert apiConfig;
        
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
    }
    
    static testMethod void getLocationData(){
        
        Test.startTest();        
            List<Opportunity> lstOpty=[Select id,AccountId,Location_Level_Billing_Data__c,name from Opportunity LIMIT 1];
            //String locationData = '[{"name":"Test","countryCode":"","zip":"201014","phoneNumberOnly":"","phone":"","alias":"","isCorporateVal":false,"isCorporate":0,"phoneLabel":"","isdCode":"","message":""}]';
			//lstOpty[0].Location_Level_Billing_Data__c = locationData;
            //update lstOpty;
            List<Account> lstAccount=[Select id,Name from Account LIMIT 1];
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi(200,'LocationData'));
            string optyId=lstOpty[0].Id;
            LocationLevelBillingController.getLocationData(optyId, 2);
        	LocationLevelBillingController.isValidForChangeData(optyId);
            LocationLevelBillingController.getLocationCountryCode();
        
        Test.StopTest(); 
        
    }
    
    static testMethod void getLocationData2(){
        
        Test.startTest();        
            List<Opportunity> lstOpty=[Select id,AccountId,name from Opportunity LIMIT 1];
            List<Account> lstAccount=[Select id,Name from Account LIMIT 1];
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
            string optyId=lstOpty[0].Id;
            LocationLevelBillingController.getLocationData(optyId, 2);
        	LocationLevelBillingController.isValidForChangeData(optyId);
            LocationLevelBillingController.getLocationCountryCode();
        
        Test.StopTest(); 
        
    }
    
    static testMethod void addNewLocation(){
        
        Test.startTest();        
            List<Opportunity> lstOpty=[Select id,AccountId,name from Opportunity LIMIT 1];
            List<Account> lstAccount=[Select id,Name,AccountNumber from Account LIMIT 1];
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());

        	String locationData = '[{"name":"Test","countryCode":"","zip":"201014","phoneNumberOnly":"","phone":"","alias":"","isCorporateVal":false,"isCorporate":0,"phoneLabel":"","isdCode":"","message":""}]';
            LocationLevelBillingController.addNewLocation('123456789', locationData);
            LocationLevelBillingController.selectLocationData(lstOpty[0].Id, locationData,'Location Level Billing-Same Billing');
        
        Test.StopTest(); 
        
    }
    

}