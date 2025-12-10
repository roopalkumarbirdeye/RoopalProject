@IsTest
public class OnboardingDetailHandlerTest {
    @testSetup
     static void setupdata(){
        
         List<Master_Config__c> customSet1=new List<Master_Config__c>();
         customSet1.add(new Master_Config__c(Name='ChannelVACaseOwner',FieldValue__c=userinfo.getUserId()));
         customSet1.add(new Master_Config__c(Name='ChannelOnboardCaseOwner',FieldValue__c=userinfo.getUserId()));
         insert customSet1;
         Id prospectRT = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
         
         List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
         customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c=userinfo.getUserId()));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
         customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
         customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c=prospectRT));
         insert customSet;
         
         List<Master_Config__c> msList =new List<Master_Config__c>();
         msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
         msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
         insert msList;
         
         Account accObj2 = new Account(Customer_Segment__c='Small Business', Name = 'Account', Health_Score__c = 'Test score', Health_Plan__c = 'Account Setup'+ '\n'+'Dummy Plan');
         insert accObj2;
         List<Opportunity> lstOpportunity=new List<Opportunity>();
         Date db = date.today().addDays(-80);
         lstOpportunity.add(new Opportunity(Accountid=accObj2.id,Term__c='Annual',name='Test Opp',Stagename='Closed Won',CloseDate=db, Type='New Business'));
         insert lstOpportunity;
         Id pricebookId = Test.getStandardPricebookId();
         List<Product2> lstProds=new List<Product2>();
         lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
         lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
         lstProds.add(new Product2(Name = 'Reviews AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
         lstProds.add(new Product2(Name = 'Chatbot AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
		 lstProds.add(new Product2(Name = 'Social AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        
         Insert lstProds;
         
         Id bundledProdId=lstProds.get(0).Id;
         List<PricebookEntry>pbEntry=new List<PricebookEntry>();
         pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
         pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(1).Id,UnitPrice = 20.00,IsActive = true));
         pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(2).Id,UnitPrice = 20.00,IsActive = true));
         pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(3).Id,UnitPrice = 20.00,IsActive = true));
         pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(4).Id,UnitPrice = 20.00,IsActive = true));
         insert pbEntry;
         List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
         lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity[0].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
         lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity[0].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity[0].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity[0].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity[0].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));

         insert lstLineItems;
         
         Onboarding_Detail__c insertPD = new Onboarding_Detail__c(Account__c =(string)accObj2.id, google_reviews_since_joining__c = 1,
                                                                 Google_Integrated__c='Yes',Mins_Spent_on_Web_All_Time__c=11,
                                                                 Webchat_Installed_Website__c='Yes',Presence_Fixed__c='Yes',
                                                                 Survey_Running__c='Yes', DLC_Registration_status__c='Submitted',
                                                                 Integration_Status__c='Working',LinkedIn_Posts_Last_30_days__c=1,Review_Requests_Sent__c=20);
         insert  insertPD;
    }
    @isTest
    static void triggerTest(){
        Onboarding_Detail__c ob = [SELECT id,Account__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        ob.Account__c = null;
		update ob;
        Test.StopTest(); 
    }
    
    @isTest
    static void triggerTest2(){
        Onboarding_Detail__c ob = [SELECT id,Account__c,google_reviews_since_joining__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        ob.google_reviews_since_joining__c = 3;
		update ob;
        Test.StopTest(); 
    }
    
    @isTest
    static void testResetValues(){
        List<Onboarding_Detail__c> ob = [SELECT id,Account__c,google_reviews_since_joining__c From Onboarding_Detail__c Limit 1];
        LIST<ID> onboardIds = new LIST<ID>();
        onboardIds.add(ob[0].Id);
        Test.startTest();
        	OnboardingDetailHandler.resetTimeToValue(onboardIds);
        Test.StopTest(); 
    }
    
    @isTest
    static void testupdateMaxTimeToVal(){
        Onboarding_Detail__c ob = new Onboarding_Detail__c();

        Test.startTest();
        	//OnboardingDetailHandler.updateMaxTimeToVal(ob,0,999999);
        Test.StopTest(); 
    }
    
    @isTest
    static void testupdateValuesAfterCaseClose(){
        Onboarding_Detail__c ob = new Onboarding_Detail__c();
        Test.startTest();
        	OnboardingDetailHandler.updateValuesAfterCaseClose(ob,0,999999);
        Test.StopTest(); 
    }
    
    @isTest
    static void testCreateAdoptionCaseWebchat(){
        Onboarding_Detail__c ob = [SELECT id,Account__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        ob.Webchat_Installed_Website__c = 'No';
		update ob;
        ob.Webchat_Installed_Website__c = 'Yes';
		update ob;
        Test.StopTest(); 
    }
    
    @isTest
    static void testCreateAdoptionCaseReviewWidget(){
        Onboarding_Detail__c ob = [SELECT id,Account__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        ob.Review_Widget_Installed_Website__c = 'No';
		update ob;
        ob.Review_Widget_Installed_Website__c = 'Yes';
		update ob;
        Test.StopTest(); 
    }
    
    @isTest
    static void testCreateAdoptionCaseWebchatMidMarket(){
        Onboarding_Detail__c ob = [SELECT id,Account__c From Onboarding_Detail__c Limit 1];
        Account acc = new Account();
        acc.Id = ob.Account__c;
        acc.Customer_Segment__c = 'Mid Market';
        acc.Onboard_Rep__c = UserInfo.getUserId();
        update acc;
        Test.startTest();
        ob.Webchat_Installed_Website__c = 'No';
		update ob;
        ob.Webchat_Installed_Website__c = 'Yes';
		update ob;
        Test.StopTest(); 
    }
    @isTest
    static void testGetOwnerId() {
        Onboarding_Detail__c ob = [SELECT id,Account__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        Account acc = new Account();
        acc.Id = ob.Account__c;
        acc.Customer_Segment__c = 'Small Business';
        acc.Onboard_Rep__c = UserInfo.getUserId();
        acc.Onboard_Status__c = 'In Progress';
        acc.CC_Rep__c = UserInfo.getUserId();
        acc.Birdeye_Entity__c = 'Birdeye US';
        update acc;
        
        Account acc1 = new Account();
        acc1.Id = ob.Account__c;
        acc1.Customer_Segment__c = 'Small Business';
        acc1.Onboard_Rep__c = UserInfo.getUserId();
        acc1.Onboard_Status__c = 'In Progress';
        acc1.CC_Rep__c = UserInfo.getUserId();
        acc1.Birdeye_Entity__c = 'Birdeye UK';
        update acc1;
        
        Account acc2 = new Account();
        acc2.Id = ob.Account__c;
        acc2.Customer_Segment__c = 'Small Business';
        acc2.Onboard_Rep__c = UserInfo.getUserId();
        acc2.Onboard_Status__c = 'In Progress';
        acc2.CC_Rep__c = UserInfo.getUserId();
        acc2.Birdeye_Entity__c = 'Birdeye AU';
        update acc2;
        
        Test.StopTest();
        
        String ownerId = OnboardingDetailHandler.getOwnerId(acc);
        String ownerId1 = OnboardingDetailHandler.getOwnerId(acc1);
        String ownerId2 = OnboardingDetailHandler.getOwnerId(acc2);
    }
    
    @isTest
    static void testGetOwnerId1() {
        Onboarding_Detail__c ob = [SELECT id,Account__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        Account acc = new Account();
        acc.Id = ob.Account__c;
        acc.Customer_Segment__c = 'Mid Market';
        acc.Onboard_Rep__c = UserInfo.getUserId();
        acc.Onboard_Status__c = 'In Progress';
        acc.CC_Rep__c = UserInfo.getUserId();
        acc.Birdeye_Entity__c = 'Birdeye US';
        update acc;
        Test.StopTest();
        
        String ownerId = OnboardingDetailHandler.getOwnerId(acc);
    }
    
    
    
}