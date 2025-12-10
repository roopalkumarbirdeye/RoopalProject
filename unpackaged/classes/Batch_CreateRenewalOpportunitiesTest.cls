/*
@Author:Om Shankar
@Change:New BIRDEYE-67798
@Created Date:- 29 Sep 2020
@modified by: 

@Description :Test Class of Batch_CreateRenewalOpportunities and schedler 
*/

@isTest
Public Class Batch_CreateRenewalOpportunitiesTest
{
    
 /*   //Test setup method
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
        
        List<Master_Config__c> mConfig= new List<Master_Config__c>();
        mConfig.add(new Master_Config__c(Name='ServiceContractDataA',QueryText__c='EndDate=:threeMonth'));
        mConfig.add(new Master_Config__c(Name='ServiceContractDataB',FieldName__c='Auto_Renewed__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));
        mConfig.add(new Master_Config__c(Name='ServiceContractDataC',FieldName__c='Account.Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Enterprise'));
        mConfig.add(new Master_Config__c(Name='ServiceContractDataD',QueryText__c='EndDate=:sixMonth'));
        mConfig.add(new Master_Config__c(Name='ServiceContractDataE',FieldName__c='Account.Customer_Segment__c',FieldOperator__c='!=',FieldType__c='String',FieldValue__c='Enterprise'));
        //mConfig.add(new Master_Config__c(Name='ServiceContractDataE',FieldName__c='Auto_Renewed__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));
        mConfig.add(new Master_Config__c(Name='ServiceContractDataQueryFilterLogic   ',FilterLogic__c='(ServiceContractDataA AND ServiceContractDataB AND ServiceContractDataE) OR (ServiceContractDataB AND ServiceContractDataC AND ServiceContractDataD)'));
        insert mConfig;
        
        List<OwnerConfiguration__c> lstOwne=new List<OwnerConfiguration__c>();
        lstOwne.add(new OwnerConfiguration__c(Name='RenewalSMBOwner',OwnerId__c='0051Q00000VMH85',OwnerName__c='Rohit Sharma'));
        lstOwne.add(new OwnerConfiguration__c(Name='RenewalMMOwner',OwnerId__c='00536000002o89u',OwnerName__c='Alisha Patel'));
        lstOwne.add(new OwnerConfiguration__c(Name='RenewalEnterPriseOwner',OwnerId__c='00536000002o89u',OwnerName__c='Saad Rizvan'));
        insert lstOwne;
        
        
        
        Profile p02 = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u02 = new User(Alias = 'bb', Email='bbb@aaa.com',
                            EmailEncodingKey='UTF-8', LastName='bb', FirstName='bb', LanguageLocaleKey='en_US',
                            LocaleSidKey='en_US', ProfileId = p02.Id,
                            TimeZoneSidKey='America/Los_Angeles', UserName='bb@aaa.com',
                            IsActive = false
                           );
        insert u02;
        
        //Create An account
        Account acc = new Account(name='Test',Customer_Segment__c='Small Business',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),CC_Rep__c=userinfo.getuserid());
        Insert acc;
        Account acc1 = new Account(name='Test',Customer_Segment__c='Commercial',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),OwnerId=userinfo.getuserid());
        Insert acc1;
        Account acc2 = new Account(name='Test',Customer_Segment__c='Channel',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),OwnerId=u02.Id);
        Insert acc2;
        
        Account acc3 = new Account(name='Test',Customer_Segment__c='Mid Market',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),OwnerId=u02.Id);
        Insert acc3;
        
        Account acc4 = new Account(name='Test',Customer_Segment__c='Enterprise',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),OwnerId=u02.Id);
        Insert acc4;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        
        //use standard pricebook
        Id pricebookId = Test.getStandardPricebookId();
        
        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Core Product',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Messenger',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Interactions',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Integrations',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'GSR',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Chatbot AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Ticketing',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Benchmarking',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Insights',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Surveys AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        //Create Bundle_Feature__c
        List<Bundle_Feature__c> lstBunFeatures=new List<Bundle_Feature__c>();
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(1).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(2).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(3).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(4).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(5).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(6).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(7).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(8).id,Included__c=true,Is_Addon_Editable__c=false));
        insert lstBunFeatures;
        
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
        insert pbEntry;
        
        List<ServiceContract> lstctObj= new List<ServiceContract>();
        List<ContractLineItem> lstcli=new List<ContractLineItem>();
        
        ServiceContract ctObj= new ServiceContract();
        ctObj.Name='In Test Class';
        ctObj.ContactId=objContact.Id;
        ctObj.accountId=acc.Id;
        ctObj.ApprovalStatus='Approved';
        ctObj.Auto_Renewed__c=false;
        ctObj.StartDate=Datetime.now().dateGMT();
        ctObj.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj.Term=12;
        ctObj.Pricebook2id=pricebookId;
        ctObj.Ownerid=userinfo.getUserId();
        ctObj.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj);
        
        ServiceContract ctObj1= new ServiceContract();
        ctObj1.Name='In Test Class1';
        ctObj1.ContactId=objContact.Id;
        ctObj1.accountId=acc2.Id;
        ctObj1.Auto_Renewed__c=false;
        ctObj1.ApprovalStatus='Approved';
        ctObj1.StartDate=Datetime.now().dateGMT();
        ctObj1.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj1.Term=24;
        ctObj1.Pricebook2id=pricebookId;
        ctObj1.Ownerid=userinfo.getUserId();
        ctObj1.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj1);
        //insert lstctObj;
        
        ServiceContract ctObj2= new ServiceContract();
        ctObj2.Name='In Test Class1';
        ctObj2.ContactId=objContact.Id;
        ctObj2.accountId=acc1.Id;
        ctObj2.Auto_Renewed__c=false;
        ctObj2.ApprovalStatus='Approved';
        ctObj2.StartDate=Datetime.now().dateGMT();
        ctObj2.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj2.Term=24;
        ctObj2.Pricebook2id=pricebookId;
        ctObj2.Ownerid=userinfo.getUserId();
        ctObj2.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj2);
        
        ServiceContract ctObj3= new ServiceContract();
        ctObj3.Name='In Test Class1';
        ctObj3.ContactId=objContact.Id;
        ctObj3.accountId=acc3.Id;
        ctObj3.Auto_Renewed__c=false;
        ctObj3.ApprovalStatus='Approved';
        ctObj3.StartDate=Datetime.now().dateGMT();
        ctObj3.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj3.Term=24;
        ctObj3.Pricebook2id=pricebookId;
        ctObj3.Ownerid=userinfo.getUserId();
        ctObj3.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj3); 
        
        ServiceContract ctObj4= new ServiceContract();
        ctObj4.Name='In Test Class1';
        ctObj4.ContactId=objContact.Id;
        ctObj4.accountId=acc4.Id;
        ctObj4.Auto_Renewed__c=false;
        ctObj4.ApprovalStatus='Approved';
        ctObj4.StartDate=Datetime.now().dateGMT();
        ctObj4.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj4.Term=24;
        ctObj4.Pricebook2id=pricebookId;
        ctObj4.Ownerid=userinfo.getUserId();
        ctObj4.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj4); 
        
        insert lstctObj;
        
        ContractLineItem cli=new ContractLineItem();
        cli.Description='Creating the Contract Line items';
        cli.ServiceContractid=lstctObj.get(0).id;
        cli.PricebookEntryId=pbEntry.get(0).id;
        cli.UnitPrice=200;
        cli.Quantity=2;
        lstcli.add(cli);
        
        ContractLineItem cli1=new ContractLineItem();
        cli1.Description='Creating the Contract Line items2';
        cli1.ServiceContractid=lstctObj.get(1).id;
        cli1.PricebookEntryId=pbEntry.get(0).id;
        cli1.UnitPrice=100;
        cli1.Quantity=1;
        lstcli.add(cli1);
        insert lstcli;
        
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=acc.id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        insert recObj;    
        
        recurly_v2__Recurly_Subscription__c rSub = new recurly_v2__Recurly_Subscription__c(recurly_v2__Subscription_Status__c = 'Active',recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='1234',recurly_v2__Quantity__c=1,recurly_v2__Account__c=acc.id,recurly_v2__Recurly_Account__c=recObj.id);
        insert rSub;
    }
    
    
    Public Static testmethod  Void BatchClass()
    {   
        Test.StartTest();
         Batch_CreateRenewalOpportunities aRs= new Batch_CreateRenewalOpportunities ();
         aRs.today=date.today().addmonths(3);
         ID batchprocessid = Database.executeBatch(aRs,5);
        
        Batch_CreateRenewalOpportunities aRs1= new Batch_CreateRenewalOpportunities ();
        aRs1.today=date.today().addmonths(6);
        ID batchprocessid1 = Database.executeBatch(aRs1,5);
        
        Batch_CreateRenewalOpportunities aRs2= new Batch_CreateRenewalOpportunities ();
         aRs2.today=date.today().addmonths(9);
         ID batchprocessid2 = Database.executeBatch(aRs2,5);

        Test.StopTest();
    }
    
    Public Static testmethod  Void SchedulerClass()
    {
        Test.StartTest();
        Schedule_Batch_CreateRenewalOpportunity schedule1= new Schedule_Batch_CreateRenewalOpportunity();
        String sch = '0 0 23 * * ? ';
        system.schedule('BatchAutoRenewServiceContracts', sch, schedule1);
        Test.StopTest();
       
    }
    */
}