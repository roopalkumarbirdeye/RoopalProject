@isTest
public class chooseContactForPaymenttest {
    //Test setup method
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
        List<Customer_Onboard__c> lstcOnboard=new List<Customer_Onboard__c>();
        lstcOnboard.add(new Customer_Onboard__c(name='Channel',Create_OB_Case__c=true,Duration__c=1,Onboard_Manager_Group__c='Onboard Manager Channel',Onboard_Reps_Group__c='Onboard Members Channel',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Small Business',Create_OB_Case__c=true,Duration__c=1,Onboard_Manager_Group__c='Onboard Manager Small Business',Onboard_Reps_Group__c='Onboard Members Small Business',isOnboard_Required__c=true));
        insert lstcOnboard;
        List<BillingCountry__c> lstBillingCountry =new List<BillingCountry__c>();
        lstBillingCountry.add(new BillingCountry__c(Name='UNITED STATES',CountryCode__c='US'));
        lstBillingCountry.add(new BillingCountry__c(Name='New York',StateCode__c='NY'));
        insert lstBillingCountry;
        
        List<CRM_Detail__c>lstCRMToInsert=new List<CRM_Detail__c>();
        lstCRMToInsert.add(new CRM_Detail__c(name='ABELDent'));
        lstCRMToInsert.add(new CRM_Detail__c(name='other'));
        insert lstCRMToInsert;
        
        List<Account>lstAccountToInsert=new List<Account>();
        lstAccountToInsert.add( new Account(name='Test Account 1',accountnumber='1234567890',CRM_Detail__c = lstCRMToInsert.get(0).Id,Website='www.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 2',CRM_Detail__c = lstCRMToInsert.get(0).Id,Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 3',CRM_Detail__c = lstCRMToInsert.get(0).Id,Website='www.google1.com',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 4',CRM_Detail__c = lstCRMToInsert.get(0).Id,Website='www.google2.com',Other_CRM__c='other',Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add(  new Account(name='Test Account 5',CRM_Detail__c = lstCRMToInsert.get(0).Id,Website='www.google3.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add(  new Account(name='Test Account 6',CRM_Detail__c = lstCRMToInsert.get(0).Id,Website='www.google4.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 7',CRM_Detail__c = lstCRMToInsert.get(0).Id,Website='www.google5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 8',Website='www.google5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add(  new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567801',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration'));
        insert lstAccountToInsert;
        system.debug('Size of inserted accounts'+lstAccountToInsert.size());
        
        List<Contact> lstContacts=new List<Contact>();
        lstContacts.add( new Contact(accountid= lstAccountToInsert.get(0).id,title='Implementation POC',User_Title__c='Implementation POC',campaign_name__c='Chatbot AI',FirstName = 'user',LastName = 'test',Email = 'test.shankar@birdeye.com',Phone = '9111111122',mobilePhone = '9122111122',Department__c='Executive',Seniority_Level__c='Founder/Owner'));
        lstContacts.add( new Contact(accountid= lstAccountToInsert.get(0).id,title='Implementation POC',User_Title__c='Billing POC',campaign_name__c='Chatbot AI',FirstName = 'user',LastName = 'test',Email = 'test.khan@birdeye.com',Phone = '9177777777',mobilePhone = '9126789122',Department__c='Executive',Seniority_Level__c='Founder/Owner'));
        lstContacts.add( new Contact(accountid= lstAccountToInsert.get(8).id,title='Implementation POC',User_Title__c='Billing POC',campaign_name__c='webchat1',FirstName = 'user1',LastName = 'test1',Email = 'test.om@birdeye.com',Phone = '9177777888',mobilePhone = '9126789333',Department__c='Executive',Seniority_Level__c='Founder/Owner'));
        insert lstContacts;
        system.debug('Size of inserted Contacts'+lstContacts.size());
        
        Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(0).id,Free_Months_Included__c='Yes',Business_Contact__c=lstContacts.get(0).Id,Payment_Mode__c='Credit Card',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(0).id,Business_Contact__c=lstContacts.get(0).Id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Contract',Stagename='Finalize',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(0).id,Business_Contact__c=lstContacts.get(0).Id,Billing_Frequency__c='Annual',Type='Existing Business',upsell_type__c='Re-Contract',Subscription_Months__c=2,Payment_Mode__c='Manual Invoice',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(1).id,Business_Contact__c=lstContacts.get(0).Id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name40',Stagename='Finalize',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(2).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name1',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(3).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name2',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(4).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name3',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(5).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name4',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(6).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name5',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(7).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name6',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add( new Opportunity(Business_Contact__c=lstContacts.get(2).Id,RecordTypeId=recTypeId,Accountid=lstAccountToInsert.get(8).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        List<Opportunity> oppList=new List<Opportunity>();
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc;
        for(Opportunity obj:lstOpportunity){
            obj.Stagename='Finalize';
            obj.Upsell_Type__c = 'New';
            oppList.add(obj);
        }
        update oppList; 
        Id pricebookId = Test.getStandardPricebookId();

        Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;
        Id customPricebookId = [Select id from Pricebook2 where id=:customPB.Id].Id;

        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_monthly',ProductType__c='Bundle',Billing_Frequency__c='Monthly',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'GSR',ProductType__c='Domain',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',productcode='ProfServ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Mass Texting',productcode='mass_texting',ProductType__c='Domain',isActive = true));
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
        Insert lstProds;
        Id bundledProdId1=lstProds.get(0).Id;
        Id bundledProdId2=lstProds.get(0).Id;
        system.debug('bundledProdId%%%%%'+bundledProdId1+'---'+bundledProdId2);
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
        insert pbEntry;
        
        List<PricebookEntry>pbEntry2=new List<PricebookEntry>();
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(1).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(2).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(3).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(4).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(5).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(6).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(7).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(8).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(9).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(10).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(11).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(12).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(13).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(14).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(15).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry2.add(new PricebookEntry(Pricebook2Id = customPricebookId,Product2Id = lstProds.get(16).Id,UnitPrice = 20.00,IsActive = true));
        insert pbEntry2;

        List<Opportunity> oppList2=new List<Opportunity>();
		for(Opportunity obj:lstOpportunity){
            obj.Stagename='Finalize';
			obj.Pricebook2Id= customPricebookId;
            oppList2.add(obj);
        }
        update oppList2;


        //create  opportunity line item. 
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        
        /*
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(3).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(4).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(4).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(5).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(5).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(6).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(6).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(7).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(7).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(8).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(8).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
*/
        //for reseller opportunity
        /*lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));*/
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(14).Id,TotalPrice = 10 * pbEntry.get(14).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(15).Id,TotalPrice = 10 * pbEntry.get(15).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry2.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice));
        
        
        insert lstLineItems;
    }
    //Testmethod
    Public Static testmethod  Void choosecontact()
    {
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,accountid from Opportunity where   Name ='Test Opp Contract' limit 1];
        // RestRequest req = PrepareApi(opp1.id,'true','false','GET');
        Contact Con1 =[select id from Contact where email ='test.khan@birdeye.com' limit 1];
        Contact conrec=   new Contact(accountid= opp1.accountid,title='Implementation POC',User_Title__c='Implementation POC',campaign_name__c='Chatbot AI',FirstName = 'user2',LastName = 'test2',Email = 'test.dalal@birdeye.com',Phone = '9119111122',mobilePhone = '9922111122',Department__c='Executive',Seniority_Level__c='Founder/Owner');
        Account Acc =[Select id, name, phone from account where name ='Test Account 1'];
        Acc.Desired_Outcome__c ='34';
        Acc.Number_of_New_Customers_Month__c=1;
        Acc.Website='www.google.com';
        Acc.CRM_Version__c='None';
        Acc.Integration_Type__c='BirdEye - API';
        update Acc;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new chooseContactForPaymentmock()); 
        chooseContactForPaymentHandler.Paymentlinkmethod(opp1.id,con1.id );
        chooseContactForPaymentHandler.fetchcontacts(opp1.id);
        chooseContactForPaymentHandler.getaccountid(opp1.id);
        chooseContactForPaymentHandler.createContact(conrec);
        chooseContactForPaymentHandler.sendpaymentResponse objectName  = new chooseContactForPaymentHandler.sendpaymentResponse();

objectName.status ='Sucess';
ObjectName.errorMessage ='Payment Link Sent';     
         Test.stopTest();
        
    }
    Public Static testmethod  Void choosecontact2(){
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,accountid from Opportunity where   Name ='Test Opp Contract' limit 1];
        // RestRequest req = PrepareApi(opp1.id,'true','false','GET');
        Contact Con1 =[select id from Contact where email ='test.khan@birdeye.com' limit 1];
         chooseContactForPaymentHandler.Paymentlinkmethod(opp1.id,con1.id );
        chooseContactForPaymentHandler.getDepartmentFieldValue();
        chooseContactForPaymentHandler.getSeniorityFieldValue();
    }
  
}