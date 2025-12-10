/*****************************************************************************************
* Class         : RestSmbInfoTest
* Purpose       : Test class for RestSmbInfo
* Created       : January 15, 2024    Sushant Singh 
*****************************************************************************************/

@isTest
public class RestSmbInfoTest {
    
    //Test setup method
    
    @testsetup
    Public static Void testsetup()
    {
        
        List<API_Config__c> lstAPIConfig=new List<API_Config__c>();
        lstAPIConfig.add(new API_Config__c(Name='SmbLinkExpirationAlertAPI',API_URL__c='https://qabizappsapi.birdeye.com/operations/ringcentral/send/link-expiration-alert?opportunity=',Enabled__c=true));
        lstAPIConfig.add(new API_Config__c(Name='SmbReminderAPI',API_URL__c='https://qabizappsapi.birdeye.com/operations/ringcentral/send/webcheckout-alert?opportunity=',Enabled__c=true));
        insert lstAPIConfig;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<BillingCountry__c> lstBillingCountry =new List<BillingCountry__c>();
        lstBillingCountry.add(new BillingCountry__c(Name='UNITED STATES',CountryCode__c='US'));
        lstBillingCountry.add(new BillingCountry__c(Name='New York',StateCode__c='NY'));
        insert lstBillingCountry;

        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        List<Account>lstAccountToInsert=new List<Account>();
        lstAccountToInsert.add( new Account(name='Test SMBWebFlow Account',BillingStreet='Mesa',BillingCity='Mesa',BillingState='Arizona',BillingCountry='United States',BillingPostalCode='80026',segment__c='Small Business',Industry='Beauty',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),website='www.googlez.com'));
        insert lstAccountToInsert;
        
        List<Contact> lstContacts=new List<Contact>();
        lstContacts.add( new Contact(Department__c='Executive',Seniority_Level__c='Founder/Owner',accountid= lstAccountToInsert.get(0).id,title='Implementation POC',User_Title__c='Implementation POC',campaign_name__c='Chatbot AI',FirstName = 'user',LastName = 'test',Email = 'test.shankar@birdeye.com',Phone = '9111111122',mobilePhone = '9122111122'));
        insert lstContacts;
        
        Id recordSMB=[Select Id from Recordtype where name='Direct - Small Business' and SobjectType='Opportunity' LIMIT 1].id;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add( new Opportunity(Accountid=lstAccountToInsert.get(0).id,recordtypeid=recordSMB,Type='New Business',Term__c='12',name='Test SmbWebFlow Opp',Stagename='Align',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date(),Billing_Frequency__c='Annual',Business_Contact__c=lstContacts.get(0).id));
        lstOpportunity.add( new Opportunity(Accountid=lstAccountToInsert.get(0).id,recordtypeid=recordSMB,Type='New Business',Term__c='12',name='Test SmbWebFlow Opp2',Stagename='Align',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date(),Billing_Frequency__c='Annual',Business_Contact__c=lstContacts.get(0).id));
        lstOpportunity.add( new Opportunity(Accountid=lstAccountToInsert.get(0).id,recordtypeid=recordSMB,Type='New Business',Term__c='12',name='Test SmbWebFlow Opp3',Stagename='Align',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date(),Billing_Frequency__c='Annual',Business_Contact__c=lstContacts.get(0).id, Pilot_Type__c = 'Free Trial'));
        lstOpportunity.add( new Opportunity(Accountid=lstAccountToInsert.get(0).id,recordtypeid=recordSMB,Type='New Business',Term__c='12',name='Test SmbWebFlow Opp4',Stagename='Align',Billed_Locations__c = 2, Opportunity_Sales_Segment__c = 'Channel', Levels_of_approval_Needed__c = 'No Approval Required',CloseDate=datetime.now().date(),Billing_Frequency__c='Annual',Business_Contact__c=lstContacts.get(0).id, Pilot_Type__c = 'Free Trial'));
        insert lstOpportunity;

        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_monthly',ProductType__c='Bundle',Billing_Frequency__c='Monthly',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'GSR',ProductType__c='Domain',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',productcode='ProfServ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Mass Texting',productcode='mass_texting',ProductType__c='Domain',isActive = true));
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
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Standard',productcode='reg_fee_standard',ProductType__c='Feature',isActive = true));
        
        
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Standard',ProductCode = 'TX-REG-STD ',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Low Volume',ProductCode = 'TX-REG-LV ',ProductType__c='Feature',isActive = true));
        
        Insert lstProds;
        
        Id bundledProdId1=lstProds.get(0).Id;
        Id bundledProdId2=lstProds.get(0).Id;
        
        //Create Bundle_Feature__c
        /*
        List<Bundle_Feature__c> lstBunFeatures=new List<Bundle_Feature__c>();
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(2).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(2).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(3).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(4).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(5).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(6).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(7).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(8).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(9).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(10).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(11).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(12).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId1,Feature_Product__c=lstProds.get(13).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(14).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(15).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(16).id,Included__c=true,Is_Addon_Editable__c=false));
        insert lstBunFeatures;
        */
        //Create pricebook entry
        List<PricebookEntry>pbEntry=new List<PricebookEntry>();
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(1).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(2).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(3).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(4).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(5).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(6).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(7).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(8).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(9).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(10).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(11).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(12).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(13).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(14).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(15).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(16).Id,UnitPrice = 20.00,IsActive = true));
        
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(17).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(18).Id,UnitPrice = 20.00,IsActive = true));
        insert pbEntry;

        //create  opportunity line item. 
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice, IsDLCTaken__c = true));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(2).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(2).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice, IsDLCTaken__c = true));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(17).UnitPrice, IsDLCTaken__c = true));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(18).UnitPrice, IsDLCTaken__c = true));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(17).UnitPrice, IsDLCTaken__c = true));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(18).UnitPrice, IsDLCTaken__c = true));
        insert lstLineItems;
    }

    private static RestRequest PrepareApi(String OppTyId,String httpMethod){
        RestRequest request  = new RestRequest();
        request.requestURI = '/services/apexrest/SmbNewPaymentInfo/'+OppTyId;
        system.debug('uri - '+request .requestURI);
        request.httpMethod = httpMethod;
        return request; 
    }
    
    @isTest
    public static void testDoGet()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c from Opportunity where Name ='Test SmbWebFlow Opp' limit 1];
        RestRequest req = PrepareApi(opp1.id,'GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        RestSmbInfo.Response response = RestSmbInfo.doGet();
        test.stopTest();
    }
    
    @isTest
    public static void testDoGet2()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c from Opportunity where Name ='Test SmbWebFlow Opp2' limit 1];
        RestRequest req = PrepareApi(opp1.id,'GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        RestSmbInfo.Response response = RestSmbInfo.doGet();
        test.stopTest();
    }
    
    @isTest
    public static void testDoGet3()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c from Opportunity where Name ='Test SmbWebFlow Opp3' limit 1];
        RestRequest req = PrepareApi(opp1.id,'GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        RestSmbInfo.Response response = RestSmbInfo.doGet();
        test.stopTest();
    }
    
    @isTest
    public static void testDoGet4()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c from Opportunity where Name ='Test SmbWebFlow Opp4' limit 1];
        RestRequest req = PrepareApi(opp1.id,'GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        RestSmbInfo.Response response = RestSmbInfo.doGet();
        test.stopTest();
    }
    
    @isTest
    public static void testSendReminderCalloutsContractSent()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c,Opportunity_Web_Checkout_Status__c from Opportunity where Name ='Test SmbWebFlow Opp' limit 1];
        opp1.Opportunity_Web_Checkout_Status__c='Contract Sent';
        update opp1;
        
        RestSmbInfo.OpportunityDetails details = new RestSmbInfo.OpportunityDetails();
        details.oppId = opp1.Id;
        details.timeDifferenceMinutes = 24;
        List<RestSmbInfo.OpportunityDetails> detailList = new List<RestSmbInfo.OpportunityDetails>();
        detailList.add(details);
        RestSmbInfo.sendReminderCallouts(detailList);
        test.stopTest();
    }
    
    @isTest
    public static void testSendReminderCalloutsTCAccepted()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c,Opportunity_Web_Checkout_Status__c,Business_Contact__c from Opportunity where Name ='Test SmbWebFlow Opp' limit 1];
        opp1.Opportunity_Web_Checkout_Status__c='TC Accepted';
        update opp1;
        
        RestSmbInfo.OpportunityDetails details = new RestSmbInfo.OpportunityDetails();
        details.oppId = opp1.Id;
        details.timeDifferenceMinutes = 24;
        List<RestSmbInfo.OpportunityDetails> detailList = new List<RestSmbInfo.OpportunityDetails>();
        detailList.add(details);
        RestSmbInfo.sendReminderCallouts(detailList);
        test.stopTest();
    }
    
    @isTest
    public static void testSendReminderCalloutsPaymentDone()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c,Opportunity_Web_Checkout_Status__c from Opportunity where Name ='Test SmbWebFlow Opp' limit 1];
        opp1.Opportunity_Web_Checkout_Status__c='Payment Done';
        update opp1;
        
        RestSmbInfo.OpportunityDetails details = new RestSmbInfo.OpportunityDetails();
        details.oppId = opp1.Id;
        details.timeDifferenceMinutes = 72;
        List<RestSmbInfo.OpportunityDetails> detailList = new List<RestSmbInfo.OpportunityDetails>();
        detailList.add(details);
        RestSmbInfo.sendReminderCallouts(detailList);
        test.stopTest();
    }
    
    @isTest
    public static void testSendReminderCalloutsContractExpire()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c,Opportunity_Web_Checkout_Status__c from Opportunity where Name ='Test SmbWebFlow Opp' limit 1];
        opp1.Opportunity_Web_Checkout_Status__c='Payment Done';
        update opp1;
        RestSmbInfo.OpportunityDetails details = new RestSmbInfo.OpportunityDetails();
        details.oppId = opp1.Id;
        details.timeDifferenceMinutes = 360;
        Test.setMock(HttpCalloutMock.class, new BillFlowUtilityMock());
        List<RestSmbInfo.OpportunityDetails> detailList = new List<RestSmbInfo.OpportunityDetails>();
        detailList.add(details);
        RestSmbInfo.sendReminderCallouts(detailList);
        test.stopTest();
    }
    
    @isTest
    public static void testSendReminderCalloutsPaymentDone24()
    {
        test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c,Opportunity_Web_Checkout_Status__c from Opportunity where Name ='Test SmbWebFlow Opp' limit 1];
        opp1.Opportunity_Web_Checkout_Status__c='Payment Done';
        update opp1;
        RestSmbInfo.OpportunityDetails details = new RestSmbInfo.OpportunityDetails();
        details.oppId = opp1.Id;
        details.timeDifferenceMinutes = 24;
        Test.setMock(HttpCalloutMock.class, new BillFlowUtilityMock());
        List<RestSmbInfo.OpportunityDetails> detailList = new List<RestSmbInfo.OpportunityDetails>();
        detailList.add(details);
        RestSmbInfo.sendReminderCallouts(detailList);
        test.stopTest();
    }

     static testmethod void testIncrement() {
        RestSmbInfo.justIncrement();
    }
}