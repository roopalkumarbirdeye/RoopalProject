@isTest
public class CPQ_ImplementationDetailsControllerTest {

    @isTest
    public static void testGetCPQWrapper(){
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_US_User', FieldValue__c='00536000008H3FLAA0'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_UK_User', FieldValue__c='0055b00000RqKjRAAV'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_AU_User', FieldValue__c='0055b00000Rpa8oAAB'));
        insert msList;
        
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
        
        /*API_Config__c ap=new API_Config__c(name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        insert ap;*/
        
        List<API_Config__c> lstAPIConfig=new List<API_Config__c>();
        lstAPIConfig.add(new API_Config__c(Name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10));       
        lstAPIConfig.add(new API_Config__c(Name='ContractPageLink',API_URL__c='https://qabizappsapi.birdeye.com/operations/billing/send/contractPageLink?oppId=',Enabled__c=true));       
        lstAPIConfig.add(new API_Config__c(Name='VoidContract',API_URL__c='https://qabizappsapi.birdeye.com/operations/sfdc/webflow/voidcontract/',Enabled__c=true));
        insert lstAPIConfig;
        
        Master_Config__c ms=new Master_Config__c();
        ms.name='FreemiumCaseOwner';
        ms.FieldValue__c=userinfo.getUserId();
        insert ms;
        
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
        
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        insert lstCRMDetails;
        List<Account> lstAccount =new List<Account>();
        lstAccount.add( new Account(name='Test',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567890',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),MRR__c=600,CPQ_Implementation_Details_Stored__c=true));
        lstAccount.add(new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567891',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),MRR__c=600,CPQ_Implementation_Details_Stored__c=true));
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
        
        lstOpportunity.add( new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200,Opportunity_Sales_Segment__c='Small Business'));
        lstOpportunity.add(new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Location',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        lstOpportunity.add(new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Multiple',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Plan Upgrade',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        //Channel Opp
        lstOpportunity.add( new Opportunity(RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Plan Upgrade 2',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        lstOpportunity.add( new Opportunity(RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct2',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        
        insert lstOpportunity;
        
        SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
                                                         ApprovalStatus__c = 'Approved',
                                                         Payment_Methods__c = 'Credit Card',
                                                         SBQQ__PaymentTerms__c = 'On Receipt',
                                                         SBQQ__SubscriptionTerm__c = 12,
                                                         SBQQ__Opportunity2__c =  lstOpportunity[0].Id,
                                                         Self_Amend__c = true);
        
        insert quoteRecord;
        
        SBQQ__Quote__c insertedQuote = [Select id,SBQQ__Opportunity2__c from SBQQ__Quote__c where id=:quoteRecord.Id];   
        
        String wrapper = CPQ_ImplementationDetailsController.getCPQWrapper(insertedQuote.Id);
        CPQ_ImplementationDetailsController.saveData(wrapper);
        CPQ_ImplementationDetailsController.getCRMDetail();
        CPQ_ImplementationDetailsController.getWinLossReasonFieldValue();
        CPQ_ImplementationDetailsController.getPicklistOptions('Opportunity', 'StageName');
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi(202));
        CPQ_ImplementationDetailsController.sendSbFlowInfo(insertedQuote.SBQQ__Opportunity2__c);
        Test.stopTest();   
    }
    
    @isTest
    public static void testvoidCpqWebCheckoutContract()
    {
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_US_User', FieldValue__c='00536000008H3FLAA0'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_UK_User', FieldValue__c='0055b00000RqKjRAAV'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_AU_User', FieldValue__c='0055b00000Rpa8oAAB'));
        insert msList;
        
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
        
        /*API_Config__c ap=new API_Config__c(name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        insert ap;*/
        
        List<API_Config__c> lstAPIConfig=new List<API_Config__c>();
        lstAPIConfig.add(new API_Config__c(Name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10));       
        lstAPIConfig.add(new API_Config__c(Name='ContractPageLink',API_URL__c='https://qabizappsapi.birdeye.com/operations/billing/send/contractPageLink?oppId=',Enabled__c=true));       
        lstAPIConfig.add(new API_Config__c(Name='VoidContract',API_URL__c='https://qabizappsapi.birdeye.com/operations/sfdc/webflow/voidcontract/',Enabled__c=true));
        insert lstAPIConfig;
        
        Master_Config__c ms=new Master_Config__c();
        ms.name='FreemiumCaseOwner';
        ms.FieldValue__c=userinfo.getUserId();
        insert ms;
        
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
        
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        insert lstCRMDetails;
        List<Account> lstAccount =new List<Account>();
        lstAccount.add( new Account(name='Test',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567890',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),MRR__c=600,CPQ_Implementation_Details_Stored__c=true));
        lstAccount.add(new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567891',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),MRR__c=600,CPQ_Implementation_Details_Stored__c=true));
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
        
        lstOpportunity.add( new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200,Opportunity_Sales_Segment__c='Small Business'));
        lstOpportunity.add(new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Location',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        lstOpportunity.add(new Opportunity(Accountid=lstAccount.get(0).id,IsConvertMultilocation__c=true,Type='Existing Business',Upsell_Type__c='Upsell Multiple',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Plan Upgrade',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        //Channel Opp
        lstOpportunity.add( new Opportunity(RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Plan Upgrade 2',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        lstOpportunity.add( new Opportunity(RecordTypeId=recTypeId,Accountid=lstAccount.get(1).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct2',Stagename='Qualify',CloseDate=datetime.now().date(),Mrr__c=200));
        
        insert lstOpportunity;
        
        SBQQ__Quote__c quoteRecord = new SBQQ__Quote__c (SBQQ__StartDate__c = system.today(),
                                                         Billing_Frequency__c = 'Annual',
                                                         ApprovalStatus__c = 'Approved',
                                                         Payment_Methods__c = 'Credit Card',
                                                         SBQQ__PaymentTerms__c = 'On Receipt',
                                                         SBQQ__SubscriptionTerm__c = 12,
                                                         SBQQ__Opportunity2__c =  lstOpportunity[0].Id,
                                                         Self_Amend__c = true);
        
        insert quoteRecord;
        
        SBQQ__Quote__c insertedQuote = [Select id,SBQQ__Opportunity2__c from SBQQ__Quote__c where id=:quoteRecord.Id];
        List<Opportunity> lstOpty=[Select id,AccountId,name, Billed_Locations__c from Opportunity where id=:insertedQuote.SBQQ__Opportunity2__c LIMIT 1];
		lstOpty[0].Docusign_Status__c = 'Sent';
		update lstOpty;
		SBQQ__Quote__c quote = new SBQQ__Quote__c(SBQQ__Opportunity2__c=lstOpty[0].Id );
        insert quote;
        Test.startTest();
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        CPQ_ImplementationDetailsController.voidContract(lstOpty[0].Id);
        Test.stopTest();
    }
    
}