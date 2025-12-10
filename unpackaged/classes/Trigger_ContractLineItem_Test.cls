@isTest
Public Class Trigger_ContractLineItem_Test
{

    /*Public Static testmethod  Void method2()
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
        lstApiConfig.add(new API_Config__c(name='BillingSetup',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='billingSetup'));
        lstApiConfig.add(new API_Config__c(name='UpdateFeature',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='UpdateFeature'));
        insert lstApiConfig;
        
        Account acc = new Account(name='Test',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
       
     /*   Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111111122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact; 
        
        Id pricebookId = Test.getStandardPricebookId();

        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));

        Insert lstProds;
        
        Id bundledProdId=lstProds.get(0).Id;
        
        List<Bundle_Feature__c> lstBunFeatures=new List<Bundle_Feature__c>();
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(1).id,Included__c=true,Is_Addon_Editable__c=false));
        insert lstBunFeatures;
        
       
        system.debug('bundledProdId%%%%%'+bundledProdId);
        
        //Create pricebook entry
        List<PricebookEntry>pbEntry=new List<PricebookEntry>();
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        
        insert pbEntry;
        
         List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Plan_Name__c=bundledProdId,type='Renewal',Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
        
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = lstOpportunity.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        insert lstLineItems;
        
        List<ServiceContract> lstctObj= new List<ServiceContract>();
        List<ContractLineItem> lstcli=new List<ContractLineItem>();
        
        ServiceContract ctObj= new ServiceContract();
        ctObj.Name='In Test Class';
        ctObj.ContactId=objContact.Id;
        ctObj.accountId=acc.Id;
        ctObj.ApprovalStatus='Approved';
        ctObj.StartDate=Datetime.now().dateGMT();
        ctObj.EndDate=Datetime.now().dategmt().addMonths(12);
        ctObj.Term=12;
        ctObj.Pricebook2id=pricebookId;
        ctObj.Ownerid=userinfo.getUserId();
        ctObj.Plan_name__c=bundledProdId;
        lstctObj.add(ctObj);
        
        
        
        insert lstctObj;
        
        ContractLineItem cli=new ContractLineItem();
        cli.Description='Creating the Contract Line items';
        cli.ServiceContractid=lstctObj.get(0).id;
        cli.Opportunity__c=lstOpportunity.get(0).Id;
        cli.PricebookEntryId=pbEntry.get(0).id;
        cli.UnitPrice=200;
        cli.Quantity=2;
        lstcli.add(cli);
        
        
        insert lstcli;
    }*/
}