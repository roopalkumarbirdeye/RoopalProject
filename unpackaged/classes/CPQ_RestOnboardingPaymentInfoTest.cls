/*****************************************************************************************
* Class         : CPQ_RestOnboardingPaymentInfoTest
* Purpose       : Test class for CPQ_RestOnboardingPaymentInfo
* Created       : August 1, 2024    Pawan Thapa
 
*****************************************************************************************/

@isTest
Public Class CPQ_RestOnboardingPaymentInfoTest
{
    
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
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members SMB Healthcare Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Manager_Group__c='Onboard Manager SMB Healthcare Queue',Onboard_Reps_Group__c='Onboard Members SMB Healthcare Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Mem SMB Non-Healthcare Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Mem SMB Non-Healthcare Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members Mid Market Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Mem SMB Non-Healthcare Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members Channel Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members Channel Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members ANZ Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members ANZ Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members ANZ Upmarket Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members ANZ Upmarket Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members ANZ Channel Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members ANZ Channel Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members UK',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members UK',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members UK Upmarket Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members UK Upmarket Queue',isOnboard_Required__c=true));
        lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members ANZ Live Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members ANZ Live Queue',isOnboard_Required__c=true));
		lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members UK Live Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members UK Live Queue',isOnboard_Required__c=true));
		lstcOnboard.add(new Customer_Onboard__c(name='Onboard Members US Live Queue',Create_OB_Case__c=true,Duration__c=1,Onboard_Reps_Group__c='Onboard Members US Live Queue',isOnboard_Required__c=true));

        insert lstcOnboard;
        
            
        List<Assignment_Group_Name__c> assignmentGroupNames = new List<Assignment_Group_Name__c>();
        Assignment_Group_Name__c agName1 = new Assignment_Group_Name__c();
        agName1.Name = 'Onboard Members ANZ Upmarket Queue';
        agName1.Type__c = 'Cases';
        
        Assignment_Group_Name__c agName2 = new Assignment_Group_Name__c();
        agName2.Name = 'Onboard Members ANZ Live Queue';
        agName2.Type__c = 'Cases';
        
        assignmentGroupNames.add(agName1);
        assignmentGroupNames.add(agName2);
        insert assignmentGroupNames;
        
        
       	List<Assignment_Group_Queues__c> assignmentGroupQueue = new List<Assignment_Group_Queues__c>();
        Assignment_Group_Queues__c agQueue1 = new Assignment_Group_Queues__c();
        agQueue1.Name = 'Onboard Members ANZ Upmarket Queue';
        agQueue1.Active__c = 'True';
        agQueue1.QueueId__c = '00G5b000003p1UOEAY';
        agQueue1.Assignment_Group_Name__c = assignmentGroupNames[0].Id;
        
        Assignment_Group_Queues__c agQueue2 = new Assignment_Group_Queues__c();
        agQueue2.Name = 'Onboard Members ANZ Live Queue';
        agQueue2.Active__c = 'True';
        agQueue2.QueueId__c = '00GO9000000pt7JMAQ';
        agQueue2.Assignment_Group_Name__c = assignmentGroupNames[1].Id;
        
        assignmentGroupQueue.add(agQueue1);
        assignmentGroupQueue.add(agQueue2);
        insert assignmentGroupQueue;
        
        
        List<Assignment_Groups__c> assignmentGroup = new List<Assignment_Groups__c>();
        Assignment_Groups__c aGroup1 = new Assignment_Groups__c();
        aGroup1.Group_Name__c = assignmentGroupNames[0].Id;
        aGroup1.Active__c = 'True';
        aGroup1.User__c = UserInfo.getUserId();
        
        Assignment_Groups__c aGroup2 = new Assignment_Groups__c();
        aGroup2.Group_Name__c = assignmentGroupNames[1].Id;
        aGroup2.Active__c = 'True';
        aGroup2.User__c = UserInfo.getUserId();
        
        assignmentGroup.add(aGroup1);
        assignmentGroup.add(aGroup2);
        insert assignmentGroup;
        
        List<BillingCountry__c> lstBillingCountry =new List<BillingCountry__c>();
        lstBillingCountry.add(new BillingCountry__c(Name='UNITED STATES',CountryCode__c='US'));
        lstBillingCountry.add(new BillingCountry__c(Name='New York',StateCode__c='NY'));
        insert lstBillingCountry;
        
        List<CRM_Detail__c>lstCRMToInsert=new List<CRM_Detail__c>();
        lstCRMToInsert.add(new CRM_Detail__c(name='ABELDent'));
        lstCRMToInsert.add(new CRM_Detail__c(name='other'));
        insert lstCRMToInsert;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        List<Account>lstAccountToInsert=new List<Account>();
        lstAccountToInsert.add( new Account(name='Test Account 1',accountnumber='1234567890', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='www.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 2', CRM_Detail__c = lstCRMToInsert.get(0).Id, Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 3', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='www.google1.com',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 4', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='www.google2.com',Other_CRM__c='other',Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add(  new Account(name='Test Account 5', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='www.google3.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add(  new Account(name='Test Account 6', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='www.google4.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 7', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='www.google5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add( new Account(name='Test Account 8',Website='www.google5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid()));
        lstAccountToInsert.add(  new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567801',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration'));
        
        lstAccountToInsert.add(  new Account(name='Test Channel2',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567801',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above'));
        insert lstAccountToInsert;
        system.debug('Size of inserted accounts'+lstAccountToInsert.size());
        
        List<Contact> lstContacts=new List<Contact>();
        lstContacts.add( new Contact(Department__c='Executive',Seniority_Level__c='Founder/Owner',accountid= lstAccountToInsert.get(0).id,title='Implementation POC',User_Title__c='Implementation POC',campaign_name__c='Chatbot AI',FirstName = 'user',LastName = 'test',Email = 'test.shankar@birdeye.com',Phone = '9111111122',mobilePhone = '9122111122'));
        lstContacts.add( new Contact(Department__c='Executive',Seniority_Level__c='Founder/Owner',accountid= lstAccountToInsert.get(0).id,title='Implementation POC',User_Title__c='Billing POC',campaign_name__c='Chatbot AI',FirstName = 'user',LastName = 'test',Email = 'test.khan@birdeye.com',Phone = '9177777777',mobilePhone = '9126789122'));
        lstContacts.add( new Contact(Department__c='Executive',Seniority_Level__c='Founder/Owner',accountid= lstAccountToInsert.get(8).id,title='Implementation POC',User_Title__c='Billing POC',campaign_name__c='webchat1',FirstName = 'user1',LastName = 'test1',Email = 'test.om@birdeye.com',Phone = '9177777888',mobilePhone = '9126789333'));
        insert lstContacts;
        system.debug('Size of inserted Contacts'+lstContacts.size());
        
        Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(0).id,Free_Months_Included__c='Yes',Business_Contact__c=lstContacts.get(0).Id,Payment_Mode__c='Credit Card',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(0).id,Business_Contact__c=lstContacts.get(0).Id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', upsell_type__c='New',Term__c='Annual',name='Test Opp Contract',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(0).id,Business_Contact__c=lstContacts.get(0).Id,Billing_Frequency__c='Annual',Type='Existing Business',upsell_type__c='Re-Contract',Subscription_Months__c=2,Payment_Mode__c='Manual Invoice',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(1).id,Business_Contact__c=lstContacts.get(0).Id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name40',Stagename='Finalize',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(2).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name1',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(3).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name2',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(4).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name3',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(5).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name4',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(6).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name5',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(7).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name6',Stagename='Qualify',CloseDate=datetime.now().date()));
        //lstOpportunity.add( new Opportunity(Business_Contact__c=lstContacts.get(2).Id,RecordTypeId=recTypeId,Accountid=lstAccountToInsert.get(8).id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', upsell_type__c='New',Term__c='Annual',name='Test Opp Channel',Stagename='Qualify',CloseDate=datetime.now().date()));
        
        lstOpportunity.add(new Opportunity(Accountid=lstAccountToInsert.get(9).id,Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Upsell Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp Name7',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        List<Opportunity> oppList=new List<Opportunity>();
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc;
		
		//Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_monthly',ProductType__c='Bundle',Billing_Frequency__c='Monthly',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductType__c='Feature',isActive = true, ProductCode = 'Reviews AI'));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'SW-GGL-SLRT',ProductType__c='Domain',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',productcode='SS-PRF-SERV',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Mass Texting',productcode='SW-MAS-TEXT',ProductType__c='Domain',isActive = true));
         //test recently created payment products
            lstProds.add(new Product2(Name = 'Card Not Present - Credit Cards (AMEX)',ProductCode = 'Payments_T2P_CDCard_AMEX',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'Card Not Present - Credit Cards (Non-AMEX)',ProductCode = 'Payments_T2P_CDCard_M_V_D',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'Card Not Present - Debit Cards',ProductCode = 'Payments_T2P_DBCard',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'Card Present - Credit Cards (AMEX)',ProductCode = 'Card_Reader_Amex',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'Card Present - Credit Cards (Non-AMEX)',ProductCode = 'Card_Reader_Credit_Card_M_V_D',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'Card Present - Debit Cards',ProductCode = 'Card_Reader_Debit_Cards',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'ACH Payments',ProductCode = 'ACH',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            lstProds.add(new Product2(Name = 'Payments - Card Readers',ProductCode = 'PY-CRD-REDR',ProductType__c='Feature',isActive = true));
            lstProds.add(new Product2(Name = 'Payments - Field Readers',ProductCode = 'Payments_Mobile_Card_Readers',ProductType__c='Feature',isActive = true));
            lstProds.add(new Product2(Name = 'Payments Chargeback fees (each occurrence)',ProductCode = 'Chargeback_fees',ProductType__c='Feature',isActive = true, Group_by__c='Payment'));
            //lstProds.add(new Product2(Name = 'Payments Integrations',ProductCode = 'Payments_Integrations',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Carrier Registration Fee - Standard',productcode='reg_fee_standard',ProductType__c='Feature',isActive = true, Group_by__c = '10DLC'));
        
        //17- 18
        lstProds.add(new Product2(Name = 'One-Time Professional Services',productcode='OTS-PRF-SERV',ProductType__c='Services',isActive = true));
       	lstProds.add(new Product2(Name = 'Carrier Texting Fee - Standard',productcode='TX-LEASE-STD',ProductType__c='Feature',isActive = true, Group_by__c = '10DLC'));
        
        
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

        //16-17
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(17).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId2,Feature_Product__c=lstProds.get(18).id,Included__c=true,Is_Addon_Editable__c=false));
        
        insert lstBunFeatures;
		*/
		Id customPricebookId = Test.getStandardPricebookId();
		Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;
        Master_Config__c config = new Master_Config__c();
        config.Name = 'CustomPriceBook';
        config.FieldValue__c = customPB.Id;
        insert config;
        Id pricebookId = [Select id from Pricebook2 where id=:customPB.Id].Id;
		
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
        insert pbEntry2;
		
		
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
        //pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(17).Id,UnitPrice = 20.00,IsActive = true));
        
        //17-18
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(17).Id,UnitPrice = 20.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(18).Id,UnitPrice = 20.00,IsActive = true));
        
        insert pbEntry;
		
		for(Opportunity obj:lstOpportunity){
            obj.Stagename='Finalize';
			obj.Pricebook2Id= pricebookId;
            oppList.add(obj);
        }
        update oppList;


        //create  opportunity line item. 
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice, IsDLCTaken__c = true));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        
         lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        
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
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice, IsDLCTaken__c = true));
        
         lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(14).Id,TotalPrice = 10 * pbEntry.get(14).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(15).Id,TotalPrice = 10 * pbEntry.get(15).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(16).Id,TotalPrice = 10 * pbEntry.get(16).UnitPrice, IsDLCTaken__c = true));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(8).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        //lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(10).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        
        //DLC Prods
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(17).Id,TotalPrice = 10 * pbEntry.get(17).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(9).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(18).Id,TotalPrice = 10 * pbEntry.get(18).UnitPrice));
        
        insert lstLineItems;
        
        
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=lstAccountToInsert.get(0).id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        recObj.recurly_v2__Status__c = 'Active';
        insert recObj;      
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=lstAccountToInsert.get(0).id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=recObj.id);
        insert rInv;
        
        recurly_v2__Recurly_Subscription__c rSub = new recurly_v2__Recurly_Subscription__c(recurly_v2__SubscriptionID__c='1234',recurly_v2__Account__c=lstAccountToInsert.get(0).id,recurly_v2__Recurly_Account__c=recObj.id,recurly_v2__Expired_At__c=date.today());
        insert rSub;
        
        
    }
    
    //Testmethod
    Public Static testmethod  Void getPaymentMethod()
    {
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract' limit 1];
        RestRequest req = PrepareApi(opp1.id,'true','false','GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
        opp1.Billing_Frequency__c='Annual';
        opp1.Payment_Mode__c='Manual Invoice';
        opp1.Free_Months_Included__c='Yes';
        update opp1;
        req = new RestRequest();
        res = new RestResponse();
        req = PrepareApi(opp1.id,'true','false','GET');
        
        RestContext.response = res;
        RestContext.request  = req;
        
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        
        req = new RestRequest();
        res = new RestResponse();
        req = PrepareApi('09vccjdbccbcacb','true','false','GET');
        
        RestContext.response = res;
        RestContext.request  = req;
        
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        
        Opportunity opp2 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c from Opportunity where  RecordType.Name='Channel' limit 1];
        system.debug('-Reseller----->'+opp2);
        req = new RestRequest();
        res = new RestResponse();
        req = PrepareApi(opp2.Id,'true','false','GET');            
        
        RestContext.response = res;
        RestContext.request  = req;
        //Test.startTest();
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        Test.stopTest();
    } 
     Public Static testmethod  Void getOnboardMethod()
    {
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract'  limit 1];
        Account accObj=[Select id,customer_segment__c,Segment__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Small Business';
        accObj.Segment__c = 'Small Business';
        update accObj;
        Test.startTest();
        
        RestRequest req = PrepareApi(opp1.id,'false','true','GET');
        
        RestResponse res = new RestResponse(); 
        
        RestContext.response = res;
        RestContext.request  = req;
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
        
        req = PrepareApi('opp1','false','true','GET');
        
        res = new RestResponse(); 
        
        RestContext.response = res;
        RestContext.request  = req;
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        Test.stopTest();
    }
     Public Static testmethod  Void getOnboardMethod3()
    {
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where  stagename='Finalize' AND  Name ='Test Opp Name1'  limit 1];
        Account accObj=[Select id,customer_segment__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Small Business';
        accObj.Segment__c = 'Small Business';
        update accObj;
        Test.startTest();
        
        RestRequest req = PrepareApi(opp1.id,'false','true','GET');
        
        RestResponse res = new RestResponse(); 
        
        RestContext.response = res;
        RestContext.request  = req;
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
        
        req = PrepareApi('opp1','false','true','GET');
        
        res = new RestResponse(); 
        
        RestContext.response = res;
        RestContext.request  = req;
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        Test.stopTest();
    }
    Public Static testmethod  Void getOnboardMethod2()
    {
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp Name40'  limit 1];
        Account accObj=[Select id,customer_segment__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Small Business';
        update accObj;
        Test.startTest();
        
        RestRequest req = PrepareApi(opp1.id,'false','true','GET');
        
        RestResponse res = new RestResponse(); 
        
        RestContext.response = res;
        RestContext.request  = req;
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
        
        req = PrepareApi('opp1','false','true','GET');
        
        res = new RestResponse(); 
        
        RestContext.response = res;
        RestContext.request  = req;
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        Test.stopTest();
    }
    Public Static testmethod  Void ValaidationsRulesTest()
    {
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            opps.add(oppObj);
        }
        update opps;
        
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        }
        Test.stopTest();
    }
    
    Public Static testmethod  Void PostPayment()
    {
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>();                
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.email='test@test.com';
        contactsWrap.phone='9212345678';
        contactsWrap.mobile='9212345678';
        contactsWrap.title='Payment POC';
        lstcontactsWrap.add(contactsWrap);
        
        
        CPQ_RestOnboardingPaymentInfo.RequestWrapper request = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        
        request.isPostPaymentInfo=true;
        request.isPostOnboadingInfo=false;
        request.opportunityId=opp1.Id;
        request.contacts=lstcontactsWrap;
        request.paymentStatus='Paid';
        request.onboardUserId='';
        //request.onboardStatus='';
        request.onboardDate=null;
        request.isSkippedOnboard=false;
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response = CPQ_RestOnboardingPaymentInfo.doPost();
        Test.stopTest();
    }
    Public Static testmethod  Void PostOnboarding()
    {
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' AND  Name ='Test Opp Contract' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>();                
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.email='test@test.com';
        contactsWrap.phone='Test';
        contactsWrap.mobile='Test';
        contactsWrap.title='Implementation POC';
        lstcontactsWrap.add(contactsWrap);
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap1 = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap1.firstName='Test';
        contactsWrap1.lastname='shankar';
        contactsWrap1.email='test.shankar@birdeye.com';
        contactsWrap1.phone='9212345677';
        contactsWrap1.mobile='9212345677';
        contactsWrap1.title='Billing POC';
        lstcontactsWrap.add(contactsWrap1);
        CPQ_RestOnboardingPaymentInfo.RequestWrapper request = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        
        request.isPostPaymentInfo=false;
        request.isPostOnboadingInfo=true;
        request.opportunityId=opp1.Id;
        request.contacts=lstcontactsWrap;
        request.paymentStatus='';
        request.onboardUserId=UserInfo.getuserid();
        //request.onboardStatus='';
        request.onboardDate=system.today();
        request.isSkippedOnboard=false;
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response = CPQ_RestOnboardingPaymentInfo.doPost();
        Test.stopTest();
    }
    Public Static testmethod  Void PostOnboardingException()
    {
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' AND  Name ='Test Opp Contract' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>();                
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.email='test@test.com';
        contactsWrap.phone='Test';
        contactsWrap.mobile='Test';
        contactsWrap.title='Implementation POC';
        lstcontactsWrap.add(contactsWrap);
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap1 = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap1.firstName='Test';
        contactsWrap1.lastname='shankar';
        contactsWrap1.email='test.shankar@birdeye.com';
        contactsWrap1.phone='9212345677';
        contactsWrap1.mobile='9212345677';
        contactsWrap1.title='Billing POC';
        lstcontactsWrap.add(contactsWrap1);
        CPQ_RestOnboardingPaymentInfo.RequestWrapper request = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        
        request.isPostPaymentInfo=false;
        request.isPostOnboadingInfo=true;
        request.opportunityId=opp1.Id;
        request.contacts=lstcontactsWrap;
        request.paymentStatus='';
        request.onboardUserId=UserInfo.getuserid();
        //request.onboardStatus='';
        //request.onboardDate=null;
        request.isSkippedOnboard=false;
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response = CPQ_RestOnboardingPaymentInfo.doPost();
        jsonMsg=JSON.serialize(''); 
        req = new RestRequest();
        res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response1 = CPQ_RestOnboardingPaymentInfo.doPost();
        CPQ_RestOnboardingPaymentInfo.UpdatePostData(null); 
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(null); 
        Test.stopTest();
    }
    
    public static testmethod void UpdatePostDataTest(){
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' AND  Name ='Test Opp Contract' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>(); 
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap1 = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap1.firstName='Test';
        contactsWrap1.lastname='shankar';
        contactsWrap1.email='test.shankar@birdeye.com';
        contactsWrap1.phone='9212345677';
        contactsWrap1.mobile='9212345677';
        contactsWrap1.title='Implementation POC';
        lstcontactsWrap.add(contactsWrap1);
        
        CPQ_RestOnboardingPaymentInfo.RequestWrapper rw = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        rw.isPostPaymentInfo=false;
        rw.isPostOnboadingInfo=true;
        rw.opportunityId=opp1.Id;
        rw.contacts=lstcontactsWrap;
        rw.paymentStatus='';
        rw.onboardUserId=UserInfo.getuserid();
        rw.isSkippedOnboard=false;
        CPQ_RestOnboardingPaymentInfo.UpdatePostData(rw);
        
        rw.isPostPaymentInfo=true;
        rw.isPostOnboadingInfo=false;
        CPQ_RestOnboardingPaymentInfo.UpdatePostData(rw);
        
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.phone='9212345678';
        contactsWrap.mobile='9212345678';
        contactsWrap.title='Implementation POC';
        lstcontactsWrap.add(contactsWrap);
        
        opp1.Type='Existing Business';
        opp1.Upsell_Type__c='Add Location';
        update opp1;
        rw.isSkippedOnboard=true;        
        rw.contacts=lstcontactsWrap;
        CPQ_RestOnboardingPaymentInfo.UpdatePostData(rw);
        Test.stopTest();        
    }
    
    Public Static testmethod  Void PostSkipOnboarding()
    {
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>();                
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        
        
        CPQ_RestOnboardingPaymentInfo.RequestWrapper request = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        
        request.isPostPaymentInfo=false;
        request.isPostOnboadingInfo=false;
        request.opportunityId=opp1.Id;
        request.contacts=lstcontactsWrap;
        request.paymentStatus='';
        request.onboardUserId='';
        //request.onboardStatus='';
        request.onboardDate=null;
        request.isSkippedOnboard=true;
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response = CPQ_RestOnboardingPaymentInfo.doPost();
        Test.stopTest();
        
    } 
    Public Static testmethod  Void validationPaymentOnboarding(){
        Test.startTest();
        List<account> acclst=[Select id,Website,name,Integration_Type__c,Desired_Outcome__c,Industry,(Select id,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunities ) from Account where name='Test Account 1' Limit 1 ];
        acclst.get(0).Website=null;
        update acclst;
        for(Opportunity oppObj :acclst.get(0).Opportunities){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        }
        Opportunity opp1 =[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract' limit 1];
        opp1.stagename='Qualify';
        update opp1;
        //Test.startTest();
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(opp1.Id);
       // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(opp1.Id);

        Test.stopTest();
    }
    private static RestRequest PrepareApi(String OppTyId,String isPayment,String isOnboading,String httpMethod){
        RestRequest request  = new RestRequest();
        request.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        request.addParameter('Id',OppTyId);
        request.addParameter('isPayment',isPayment);
        request.addParameter('isOnboading',isOnboading);
        system.debug(request .requestURI);
        request.httpMethod = httpMethod;
        return request;
    }
     @isTest static void PostPaymentTrue(){
        Test.startTest();
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>();                
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.email='test@test.com';
        contactsWrap.phone='9212345678';
        contactsWrap.mobile='9212345678';
        contactsWrap.title='Payment POC';
        lstcontactsWrap.add(contactsWrap);
        
        
        CPQ_RestOnboardingPaymentInfo.RequestWrapper request = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        
        request.isPostPaymentInfo=false;
        request.isPostOnboadingInfo=true;
        request.opportunityId=opp1.Id;
        request.contacts=lstcontactsWrap;
        request.paymentStatus='Paid';
        request.onboardUserId='';
        //request.onboardStatus='';
        request.onboardDate=null;
        request.isSkippedOnboard=false;
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response = CPQ_RestOnboardingPaymentInfo.doPost();
        Test.stopTest();
    }
	    Public Static testmethod  Void ValaidationsRulesTest1()
    {
        Test.startTest();
		Id pricebookId = Test.getStandardPricebookId();
		Id pricebookId2 = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Account acc = new Account(name='Test Account 8',Website='www.goog.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
    Public Static testmethod  Void ValaidationsRulesTest2()
    {
        Test.startTest();
        Id pricebookId2 = Test.getStandardPricebookId();
        Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
        Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
        insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
        insert priObj2;
		
        PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
        insert priObj;
        Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
        Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
        Account acc = new Account(CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.google9.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
        Opportunity oppObj = new Opportunity(RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
        insert oppObj;
        OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
        insert oppli;
        
       // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest3()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.googlio5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
         //   CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest4()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.goe5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest5()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.poogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(Payment_Mode__c='Manual Invoice',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest51()
    {
        Test.startTest(); 
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.aoogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
         Opportunity oppObj = new Opportunity(upsell_type__c='Add Location',Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Reactivation',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 
		 oppObj.Pricebook2Id = pricebookId;
		 update oppObj;
		 
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest52()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj; 
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.boogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest53()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj; 
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Industry='Dental',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.coogle5.com',Other_CRM__c='other',Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest54()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.doogle5.com',Other_CRM__c='other',Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest55()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj; 
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Industry='Legal',Integration_Type__c='Manual Check-in',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.eoogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest56()
    {
        Test.startTest();
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.foogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc;
         Opportunity oppObj = new Opportunity(Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest57()
    {
        Test.startTest(); 
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.joogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
         Opportunity oppObj = new Opportunity(Free_Months_Included__c ='Yes',Payment_Mode__c='ACH',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Reactivation',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 
		 oppObj.Pricebook2Id = pricebookId;
		 update oppObj;
		 
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest58()
    {
        Test.startTest(); 
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.koogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
         Opportunity oppObj = new Opportunity(Payment_Term__c='On Receipt',upsell_type__c='Add Location',Free_Months_Included__c ='Yes',Payment_Mode__c='Manual Invoice',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		  
		 oppObj.Pricebook2Id = pricebookId;
		 update oppObj;
		 
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli;
		 
      //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
	Public Static testmethod  Void ValaidationsRulesTest59()
    {
        Test.startTest();   
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.loogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
         Opportunity oppObj = new Opportunity(Payment_Term__c='On Receipt',Free_Months_Included__c ='Yes',Payment_Mode__c='Manual Invoice',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
		 insert oppObj;
		 
		 oppObj.Pricebook2Id = pricebookId;
		 update oppObj;
		 
		 OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
		 insert oppli; 
		 
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
    
    @isTest
    static void testDoGetNoOpp()
    {
        Opportunity opp1 =[Select Id,stagename,Billing_Frequency__c,Payment_Mode__c,ACV_USD__c,Opportunity_Sales_Segment__c from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract' limit 1];
        RestRequest req = PrepareApi(null,'true','false','GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
    }
    
    @isTest
    static void testdoPostNoOpp()
    {
        Test.startTest();
    //    Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' limit 1];
        List<CPQ_RestOnboardingPaymentInfo.ContactWrapper> lstcontactsWrap = new List<CPQ_RestOnboardingPaymentInfo.ContactWrapper>();                
        CPQ_RestOnboardingPaymentInfo.ContactWrapper contactsWrap = new CPQ_RestOnboardingPaymentInfo.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.email='test@test.com';
        contactsWrap.phone='9212345678';
        contactsWrap.mobile='9212345678';
        contactsWrap.title='Payment POC';
        lstcontactsWrap.add(contactsWrap);
        
        
        CPQ_RestOnboardingPaymentInfo.RequestWrapper request = new CPQ_RestOnboardingPaymentInfo.RequestWrapper();
        
        request.isPostPaymentInfo=true;
        request.isPostOnboadingInfo=false;
        request.opportunityId=null;
        request.contacts=lstcontactsWrap;
        request.paymentStatus='Paid';
        request.onboardUserId='';
        //request.onboardStatus='';
        request.onboardDate=null;
        request.isSkippedOnboard=false;
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/OnboadingPaymentInfo';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        CPQ_RestOnboardingPaymentInfo.ResponsePost response = CPQ_RestOnboardingPaymentInfo.doPost();
        Test.stopTest();
    }
    
 /*   @isTest
    static void testFetchOnboardingInformation()
    {
      
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, Account.Google_Invite__c,Account.Facebook_Invite__c,Account.Twitter_Invite__c,Account.LinkedIn_Invite__c,Account.Instagram_Invite__c,Account.customer_segment__c,Business_Contact__r.AccountId,Account.CRM_Detail__c,Account.CRM_Detail__r.Name,Account.Name,Upsell_Type__c,Onboard_Status__c,Account.Phone,Account.Onboard_Rep__c,Account.Onboard_Scheduled_For__c,Account.Onboard_Status__c,Communicated_Information_Client__c,Account.Integration_Type__c,Account.Business_Type__c,Payment_Status__c,Business_Locations_new__c,Subscription_Months__c,Setup_Fees__c,Annual_Revenue__c,Billing_Frequency__c,Amount,Account_Segment__c,Contract_Start_Date__c,Contract_Start_Date_Datetime__c,Account.Actual_Locations__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingPostalCode,Account.BillingCountry,Contract_Signed_Date_Time__c,Business_Contact__r.FirstName,Business_Contact__r.LastName,Business_Contact__r.email,Business_Contact__r.Phone,(SELECT Id,Domain__c,Hours__c,TotalPrice,Quantity,UnitPrice,Product2.Name,Product2.ProductType__c,Product2.ProductCode,ProductCode FROM OPPORTUNITYLINEITEMS ),Account.accountNumber,Account.Account_Status__c,Account.Billing_Type__c,Account.Industry,Owner.Name,Owner.Email,LeadSource,RecordType.Name,Accountid,Account.Parentid,Account.Parent_account_number__c,IsWon,Type,Account.Segment__c,StageName,Account.Desired_Outcome__c,Account.Website,Account.Number_of_New_Customers_Month__c,Account.Implementation_Plan__c,Account.Other_CRM__c,Opportunity_Sales_Segment__c,ACV_USD__c FROM Opportunity WHERE  IsWon=false AND StageName='Finalize' ];
        
        for(Integer i = 0 ; i<lstOppty.size();i++ ){
            System.debug('Id'+lstOppty[i].Id);
            System.debug('Name'+lstOppty[i].Name);
            System.debug('Account.CRM_Detail__c'+lstOppty[i].Account.CRM_Detail__c);
            System.debug('RecordType.Name'+lstOppty[i].RecordType.Name);
            System.debug('Account.Integration_Type__c'+lstOppty[i].Account.Integration_Type__c);
            System.debug('Account.Industry'+lstOppty[i].Account.Industry);
            System.debug('Account.Desired_Outcome__c'+lstOppty[i].Account.Desired_Outcome__c);
            System.debug('Account.Website'+lstOppty[i].Account.Website);
            System.debug('Account.Number_of_New_Customers_Month__c'+lstOppty[i].Account.Number_of_New_Customers_Month__c);
            System.debug('Account.Integration_Type__c'+lstOppty[i].Account.Integration_Type__c);
        }
    }
    */
    @isTest
    static void testFetchOnboardingInformationNoCRM(){
      
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name FROM Opportunity WHERE IsWon=false AND StageName='Finalize'  AND Name = 'Test Opp Name6' LIMIT 1];
        
     
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
    }
    
    @isTest
    static void testFetchOnboardingInformationNoCustomerSegment(){
      
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name FROM Opportunity WHERE IsWon=false AND StageName='Finalize'  AND Name = 'Test Opp Name7' LIMIT 1];
        
     
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
    }  
    
    @isTest
    static void testFetchOnboardingInformationNoIntegration(){
        List<CRM_Detail__c> details = [Select Id from CRM_Detail__c LIMIT 1];
        
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, AccountId FROM Opportunity WHERE IsWon=false AND StageName='Finalize' AND Name = 'Test Opp Name6' LIMIT 1];
        
        List<Account> accs = [Select Id ,name, Integration_Type__c from Account where Id=:lstOppty[0].AccountId LIMIT 1];
        accs[0].Integration_Type__c = null;
        accs[0].CRM_Detail__c = details[0].Id;
        update accs;
        
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
    }
    
    @isTest
    static void testFetchOnboardingInformationNoIndustry(){
        List<CRM_Detail__c> details = [Select Id from CRM_Detail__c LIMIT 1];
        
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, AccountId FROM Opportunity WHERE IsWon=false AND StageName='Finalize' AND Name = 'Test Opp Name6' LIMIT 1];
        
        List<Account> accs = [Select Id ,name, Integration_Type__c from Account where Id=:lstOppty[0].AccountId LIMIT 1];
        accs[0].Integration_Type__c = 'BirdEye - Native Integration';
        accs[0].CRM_Detail__c = details[0].Id;
        accs[0].Industry = null;
        accs[0].Number_of_New_Customers_Month__c = null;
        accs[0].Desired_Outcome__c = 'test';
        update accs;
        
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
    }
    
    @isTest
    static void testFetchOnboardingInformationNoDesiredOutcome(){
        List<CRM_Detail__c> details = [Select Id from CRM_Detail__c LIMIT 1];
        
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, AccountId FROM Opportunity WHERE IsWon=false AND StageName='Finalize' AND Name = 'Test Opp Name6' LIMIT 1];
        
        List<Account> accs = [Select Id ,name, Integration_Type__c from Account where Id=:lstOppty[0].AccountId LIMIT 1];
        accs[0].Integration_Type__c = 'BirdEye - Native Integration';
        accs[0].CRM_Detail__c = details[0].Id;
        accs[0].Industry = 'Legal';
        accs[0].Desired_Outcome__c = null;
        update accs;
        
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
    }
    
    @isTest
    static void testFetchOnboardingInformationDental(){
        List<CRM_Detail__c> details = [Select Id from CRM_Detail__c LIMIT 1];
        
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, AccountId FROM Opportunity WHERE IsWon=false AND StageName='Finalize' AND Name = 'Test Opp Name6' LIMIT 1];
        
        List<Account> accs = [Select Id ,name, Integration_Type__c from Account where Id=:lstOppty[0].AccountId LIMIT 1];
        accs[0].Integration_Type__c = 'BirdEye - Native Integration';
        accs[0].CRM_Detail__c = details[0].Id;
        accs[0].Industry = 'Dental';
        accs[0].Number_of_New_Customers_Month__c = null;
        accs[0].Desired_Outcome__c = 'test';
        update accs;
        
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
        
    }
    
    @isTest
    static void testFetchOnboardingInformationNoPlan(){
        List<CRM_Detail__c> details = [Select Id from CRM_Detail__c LIMIT 1];
        
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, AccountId FROM Opportunity WHERE IsWon=false AND StageName='Finalize' AND Name = 'Test Opp Name6' LIMIT 1];
        
        List<Account> accs = [Select Id ,name, Integration_Type__c from Account where Id=:lstOppty[0].AccountId LIMIT 1];
        accs[0].Integration_Type__c = 'Manual Check-in';
        accs[0].CRM_Detail__c = details[0].Id;
        accs[0].Industry = 'Legal';
     //   accs[0].Number_of_New_Customers_Month__c = null;
        accs[0].Implementation_Plan__c = null;
        accs[0].Desired_Outcome__c = 'test';
        update accs;
        
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
        
    }
    
    
    @isTest
    static void testGetOnboardMethodACV(){
        Test.startTest();
        Opportunity opp1 =[Select Id,accountid,stagename,Conversion_Rate__c,MRR__c from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract'  limit 1];
        opp1.MRR__c = 1000;
        opp1.Conversion_Rate__c = 1;
        update opp1;
        
        Account accObj=[Select id,customer_segment__c, Birdeye_Entity__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Channel';
        accObj.Segment__c = 'Channel';
        accObj.Birdeye_Entity__c ='Birdeye UK';
        update accObj;
        //Test.startTest();
        
        RestRequest req = PrepareApi(opp1.id,'false','true','GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
        req = PrepareApi('opp1','false','true','GET');
        res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        Test.stopTest();
    }
    
    @isTest
    static void testGetOnboardMethodChannel(){
        Test.startTest();
        Opportunity opp1 =[Select Id,accountid,stagename,Conversion_Rate__c,MRR__c, Opportunity_Sales_Segment__c from Opportunity where stagename='Finalize' AND Name ='Test Opp Contract'  limit 1];
        opp1.MRR__c = 1000;
        opp1.Conversion_Rate__c = 1;
        opp1.Opportunity_Sales_Segment__c = 'Channel';
        update opp1;
        
        Account accObj=[Select id,customer_segment__c, Birdeye_Entity__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Mid Market';
        accObj.Segment__c = 'Mid Market';
        accObj.Birdeye_Entity__c ='Birdeye UK';
        update accObj;
       // Test.startTest();
        
        RestRequest req = PrepareApi(opp1.id,'false','true','GET');
        RestResponse res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        CPQ_RestOnboardingPaymentInfo.Response response = CPQ_RestOnboardingPaymentInfo.doGet();
        req = PrepareApi('opp1','false','true','GET');
        res = new RestResponse(); 
        RestContext.response = res;
        RestContext.request  = req;
        response = CPQ_RestOnboardingPaymentInfo.doGet();
        Test.stopTest();
    }
    
    @isTest
    static void testFetchOnboardingInformationDiffBusinessCont(){
        Test.startTest();
        List<CRM_Detail__c> details = [Select Id from CRM_Detail__c LIMIT 1];
        
        List<Opportunity> lstOppty=new List<Opportunity>();
        lstOppty= [SELECT id, Name, AccountId, Business_Contact__c FROM Opportunity WHERE IsWon=false AND StageName='Finalize' AND Name = 'Test Opp Name6' LIMIT 1];
        
        Contact c =  new Contact(Department__c='Executive',Seniority_Level__c='Founder/Owner',accountid= lstOppty[0].AccountId,title='Implementation POC',User_Title__c='Billing POC',campaign_name__c='webchat1',FirstName = 'user1',LastName = 'test1',Email = 'test.o2m@birdeye.com',Phone = '9177777888',mobilePhone = '9126789333');
        insert c;
        
        lstOppty[0].Business_Contact__c = c.Id;
        update lstOppty[0];
        
        
        
        List<Account> accs = [Select Id ,name, Integration_Type__c from Account where Id!=:lstOppty[0].AccountId LIMIT 1];
        
        c.AccountId=accs[0].Id;
        update c;
            
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(lstOppty[0].Id);
        Test.stopTest();
    }
    
    @isTest
    static void testFetchOnboardingInformationQueue(){
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp' limit 1];
        Account accObj=[Select id,customer_segment__c, Birdeye_Entity__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Small Business';
        accObj.Segment__c = 'Small Business';
        accObj.Birdeye_Entity__c ='Birdeye AU';
        update accObj;
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(opp1.Id);
        Test.startTest();
    }
    
    @isTest
    static void testFetchOnboardingInformationQueue2(){
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp' limit 1];
        Account accObj=[Select id,customer_segment__c, Birdeye_Entity__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Mid Market';
        accObj.Segment__c = 'Mid Market';
        accObj.Birdeye_Entity__c ='Birdeye AU';
        update accObj;
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(opp1.Id);
        Test.startTest();
    }
    @isTest
    static void testFetchOnboardingInformationQueue3(){
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp Name40'  limit 1];
        Account accObj=[Select id,customer_segment__c, Birdeye_Entity__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Channel';
        accObj.Segment__c = 'Channel';
        accObj.Birdeye_Entity__c ='Birdeye AU';
        update accObj;
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(opp1.Id);
        Test.startTest();
    }
    
    @isTest
    static void testFetchPaymentInformationDownsellLocation(){
        Test.startTest();   
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.loogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
        Opportunity oppObj = new Opportunity(Payment_Term__c='On Receipt',Free_Months_Included__c ='Yes',Payment_Mode__c='Manual Invoice',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
        insert oppObj;
		
		 oppObj.Pricebook2Id = pricebookId;
		 update oppObj;
		
        OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
        insert oppli; 
        
        Opportunity opp = new Opportunity();
        opp.Upsell_Type__c = 'Downsell Location';
        opp.Id = oppObj.Id;
        update opp;
		 
        //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
    
    @isTest
    static void testFetchPaymentInformationDownsellProduct(){
        Test.startTest();   
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.loogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
        Opportunity oppObj = new Opportunity(Payment_Term__c='On Receipt',Free_Months_Included__c ='Yes',Payment_Mode__c='Manual Invoice',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
        insert oppObj;
		
		oppObj.Pricebook2Id = pricebookId;
		update oppObj;
		
        OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
        insert oppli; 
        
        Opportunity opp = new Opportunity();
        opp.Upsell_Type__c = 'Downsell Product';
        opp.Id = oppObj.Id;
        opp.CPQ_Amount__c = 500;
        update opp;
		 
       // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
    
    @isTest
    static void testFetchPaymentInformationDownsellMultiple(){
        Test.startTest();   
		Id pricebookId2 = Test.getStandardPricebookId();
		Id pricebookId = [Select id from Pricebook2 where Name = 'Direct Customers'].Id;
		Product2 p2Obj = new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true);
		insert p2Obj;
		
		PricebookEntry priObj2 = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj2;
		
		PricebookEntry priObj = new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = p2Obj.Id,UnitPrice = 200.00,IsActive = true);
		insert priObj;
		Id recTypeId=[Select id ,Name from Recordtype where Recordtype.Name='Channel'].id;
		Id crmRecId=[Select id from CRM_Detail__c where name ='ABELDent' Limit 1].id;
		Account acc = new Account(AccountNumber = '165926049121372',Industry='Legal',Integration_Type__c='BirdEye - Native Integration',CRM_Detail__c=crmRecId,name='Test Account 8',Website='www.loogle5.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc; 
        Opportunity oppObj = new Opportunity(Payment_Term__c='On Receipt',Free_Months_Included__c ='Yes',Payment_Mode__c='Manual Invoice',RecordTypeId=recTypeId,Accountid=acc.id,IsConvertMultilocation__c=true,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Term__c='Annual',name='Test Opp Channel',Stagename='Finalize',CloseDate=datetime.now().date());
        insert oppObj;
		
		oppObj.Pricebook2Id = pricebookId;
		update oppObj;
		
        OpportunityLineItem oppli = new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = priObj.Id,TotalPrice = 10 * priObj.UnitPrice);
        insert oppli; 
        
        Opportunity opp = new Opportunity();
        opp.Upsell_Type__c = 'Downsell Multiple';
        opp.Id = oppObj.Id;
        update opp;
		 
       // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        
        Test.stopTest();
    }
    
    
    
    
    @isTest
    static void testGetPlanCode(){
        
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'australia', 'Reseller Cobranded', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'australia', 'Reseller Cobranded', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'australia', 'Reseller Cobranded', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'australia', 'Reseller Cobranded', 'Birdeye US');
        
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Dominate', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Enterprise', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Reseller Whitelabel', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united states', 'Reseller Cobranded', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united states', 'Reseller Cobranded', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united states', 'Reseller Cobranded', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united states', 'Reseller Cobranded', 'Birdeye US');
        
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Flex', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Starter', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Growth', 'Birdeye US');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Dominate', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Dominate', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Dominate', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Dominate', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Enterprise', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Enterprise', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Enterprise', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Enterprise', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Reseller Whitelabel', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Reseller Whitelabel', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Reseller Whitelabel', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Reseller Whitelabel', 'Birdeye AU');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Annual', 'united kingdom', 'Reseller Cobranded', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Biannual', 'united kingdom', 'Reseller Cobranded', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Quarterly', 'united kingdom', 'Reseller Cobranded', 'Birdeye UK');
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', 'united kingdom', 'Reseller Cobranded', 'Birdeye UK');
        
        CPQ_RestOnboardingPaymentInfo.getPlanCode('Monthly', null, 'Reseller Cobranded', 'Birdeye AU');
    }
    
    
    
    
    @isTest
    static void testFetchOnboardingInformationCPQ_Uk(){
        Opportunity opp1 =[Select Id,accountid,stagename from Opportunity where stagename='Finalize' AND Name ='Test Opp' limit 1];
        Account accObj=[Select id,customer_segment__c, Birdeye_Entity__c from Account where id=:opp1.accountid]; 
        accObj.customer_segment__c='Mid Market';
        accObj.Segment__c = 'Mid Market';
        accObj.Birdeye_Entity__c ='Birdeye AU';
        update accObj;
        CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(opp1.Id);
        
    }
    
    @isTest
    static void testCPQ_RestOnboarding()
    {
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            opps.add(oppObj);
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        Test.stopTest();
        
     /*   for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
            CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
        }  */
        
    }
    
    
    @isTest
    static void testCPQ_RestOnboarding2()
    {
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Quarterly';
            opps.add(oppObj);
        }
		update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
		Test.stopTest();
	}
  
    
    @isTest
      static void testPilotOppCreditCard(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            oppObj.Pilot_Type__c = 'Full Rollout';
            opps.add(oppObj);
        }
        update opps;
          
          
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        Test.stopTest();
    }
    
	
	@isTest
      static void testPilotOppCreditCard2(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Quarterly';
            oppObj.Pilot_Type__c = 'Full Rollout';
            opps.add(oppObj);
        }
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
		Test.stopTest();
	  }
	
    @isTest
      static void testPilotOppManualInvoice(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            oppObj.Pilot_Type__c = 'Full Rollout';
            oppObj.Payment_Mode__c = 'Manual Invoice';
            oppObj.Payment_Term__c = 'On Receipt';
            opps.add(oppObj);
        }
        update opps;
          
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
         //   CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.(oppObj.Id);
		}
        Test.stopTest();
    }
    
	@isTest
      static void testPilotOppManualInvoice2(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Quarterly';
            oppObj.Pilot_Type__c = 'Full Rollout';
            oppObj.Payment_Mode__c = 'Manual Invoice';
            oppObj.Payment_Term__c = 'On Receipt';
            opps.add(oppObj);
        }
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
		Test.stopTest();
	  }
    
	@isTest
      static void testOpp10DLCProd(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
       		opps.add(oppObj);
        }
        update opps;
          
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        Test.stopTest();
    }
    
	
	@isTest
      static void testOpp10DLCProd2(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity]){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Quarterly';
       		opps.add(oppObj);
        }
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
		Test.stopTest();
	  }
	  
	  
    @isTest
    static void testOppReActivation(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity where Type = 'New Business']){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            oppObj.Upsell_Type__c = 'Reactivation';
       		opps.add(oppObj);
        }
        update opps;
          
          
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
         //   CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Quarterly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
            //CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        Test.stopTest();
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
       
    }
    
     @isTest
    static void testInActiveRecurly(){
        Test.startTest();
        
        LIST<recurly_v2__Recurly_Account__c> lstRecurly= new  LIST<recurly_v2__Recurly_Account__c>();
        lstRecurly= [SELECT Id FROM recurly_v2__Recurly_Account__c];
        for(recurly_v2__Recurly_Account__c rec : lstRecurly){
            rec.recurly_v2__Status__c = 'Inactive';
        }
        
        update lstRecurly;
        
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity where Type = 'New Business']){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            oppObj.Upsell_Type__c = 'Reactivation';
       		opps.add(oppObj);
        }
        update opps;
          
          
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
         //   CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
         //   CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Quarterly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        Test.stopTest();
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
    
    }
    
    @isTest
    static void testExistingBusinessDownsell(){
        Test.startTest();
        List<Opportunity> opps = new List<Opportunity>();
        for(Opportunity oppObj :[Select Id,stagename,Opportunity_Sales_Segment__c,ACV_USD__c from Opportunity where Type = 'Existing Business']){
            oppObj.CPQ_Amount__c = 500;
            oppObj.Billing_Frequency__c = 'Annual';
            oppObj.Upsell_Type__c = 'Downsell Product';
      		opps.add(oppObj);
        }
        update opps;
          
          
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            if(oppObj.Opportunity_Sales_Segment__c != 'Channel'){
                oppObj.Billing_Frequency__c = 'Biannual';
			}
        }
        update opps;
        
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
          //  CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Quarterly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
         //   CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
        
        Test.stopTest();
        
        for(Opportunity oppObj : opps){
            oppObj.Billing_Frequency__c = 'Monthly';
		}
        update opps;
        for(Opportunity oppObj : opps){
            CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation(oppObj.Id);
           // CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation(oppObj.Id);
		}
       
    }
    
    @isTest
    static void testDummyMethod(){
        CPQ_RestOnboardingPaymentInfo.dummyMethod();
    }
    
}