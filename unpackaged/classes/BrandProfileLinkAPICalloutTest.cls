@isTest
Public class BrandProfileLinkAPICalloutTest {
    
    @testsetup
    Public static Void testsetup(){
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(name='BrandProfileLinkAPICallout',API_URL__c='https://preprod-leadgen.birdeye.com/leadgen/sfdcWebhook/setup/business'));
        insert lstApiConfig;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        insert scList;
        API_Config__c ap=new API_Config__c(name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        insert ap;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        SIList.add(SI1);
        insert SIList;
        
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        
        List<Account> accList1 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList1[0].Name='TestAccount1';
        accList1[0].industry='Legal';
        accList1[0].Sub_Industry1__c=SIList.get(0).id;      
        insert accList1;
    }
    
    @isTest static void testBrandProfileLinkAPICalloutMethod1(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
        Id userId = UserInfo.getUserId();
        Account accRec = [SELECT Id FROM Account Limit 1];
        
        List<BrandProfileLinkAPICallout.AccountDetailsRequest> lpscr = new List<BrandProfileLinkAPICallout.AccountDetailsRequest>();
        BrandProfileLinkAPICallout.AccountDetailsRequest pscr = new BrandProfileLinkAPICallout.AccountDetailsRequest();
        pscr.userId = userId;
        pscr.AccId = accRec.Id;
        lpscr.add(pscr);
        BrandProfileLinkAPICallout.sendBrandProfileLinkAPI(lpscr);
        
        Test.stopTest();
    }
}