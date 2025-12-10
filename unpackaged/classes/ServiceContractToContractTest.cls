@isTest
public class ServiceContractToContractTest {
    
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
		
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_US_User', FieldValue__c='00536000008H3FLAA0'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_UK_User', FieldValue__c='0055b00000RqKjRAAV'));
        msList.add(new Master_Config__c(name = 'CSM_SMB_AU_User', FieldValue__c='0055b00000Rpa8oAAB'));
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        Id customerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
          
        Account acc = new Account(name='Test',RecordTypeId=customerRecordTypeId,Account_Status__c='Active',Customer_Segment__c='Small Business',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),CC_Rep__c=userinfo.getuserid());
        Insert acc;

        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
          
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,type='Renewal',Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
       
        //use standard pricebook
        Id pricebookId = Test.getStandardPricebookId();

        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Plan',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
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
        lstProds.add(new Product2(Name = 'Payments Integrations',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Growth',ProductCode = 'Growth_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));

          Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        system.debug('bundledProdId%%%%%'+lstProds.get(0).Name);
                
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
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(14).Id,UnitPrice = 50.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(15).Id,UnitPrice = 50.00,IsActive = true));
        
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
          
        ServiceContract ctObj2= new ServiceContract();
        ctObj2.Name='In Test Class';
        ctObj2.ContactId=objContact.Id;
        ctObj2.accountId=acc.Id;
        ctObj2.ApprovalStatus='Approved';
        ctObj2.Auto_Renewed__c=false;
        ctObj2.StartDate=Datetime.now().dateGMT();
        ctObj2.EndDate=Datetime.now().dategmt().addMonths(3);
        ctObj2.Term=12;
        ctObj2.Pricebook2id=pricebookId;
        ctObj2.Ownerid=userinfo.getUserId();
        ctObj2.Plan_name__c=lstProds.get(15).Id;
        lstctObj.add(ctObj2);
          
          ServiceContract ctObj3= new ServiceContract();
          ctObj3.Name='In Test Class';
          ctObj3.ContactId=objContact.Id;
          ctObj3.accountId=acc.Id;
          ctObj3.ApprovalStatus='Approved';
          ctObj3.Auto_Renewed__c=false;
          ctObj3.StartDate=Datetime.now().dateGMT();
          ctObj3.EndDate=Datetime.now().dategmt().addMonths(3);
          ctObj3.Term=12;
          ctObj3.Pricebook2id=pricebookId;
          ctObj3.Ownerid=userinfo.getUserId();
          ctObj3.Plan_name__c=lstProds.get(15).Id;
          lstctObj.add(ctObj3);
        insert lstctObj;

        
        ContractLineItem cli=new ContractLineItem();
        cli.Description='Creating the Contract Line items';
        cli.ServiceContractid=lstctObj.get(0).id;
        cli.PricebookEntryId=pbEntry.get(0).id;
        cli.UnitPrice=200;
        cli.List_Price__c = 12;
        cli.Quantity=2;
        lstcli.add(cli);
        
        ContractLineItem cli1=new ContractLineItem();
        cli1.Description='Creating the Contract Line items2';
        cli1.ServiceContractid=lstctObj.get(0).id;
        cli1.PricebookEntryId=pbEntry.get(2).id;
        cli1.UnitPrice=100;
        cli1.Included__c=true;
        cli1.List_Price__c = 12;
        cli1.Quantity=1;
          
        ContractLineItem cli2=new ContractLineItem();
        cli2.Description='Creating the Contract Line items2';
        cli2.ServiceContractid=lstctObj.get(0).id;
        cli2.PricebookEntryId=pbEntry.get(14).id;
        cli2.UnitPrice=100;
        cli2.List_Price__c = 12;
        cli2.Quantity=1;
          
        ContractLineItem cli3=new ContractLineItem();
        cli3.Description='Creating the Contract Line items2';
        cli3.ServiceContractid=lstctObj.get(0).id;
        cli3.PricebookEntryId=pbEntry.get(12).id;
        cli3.UnitPrice=100;
        cli3.List_Price__c = 12;
        cli3.Quantity=1;
          
        ContractLineItem cli4=new ContractLineItem();
        cli4.Description='Creating the Contract Line items2';
        cli4.ServiceContractid=lstctObj.get(1).id;
        cli4.PricebookEntryId=pbEntry.get(15).id;
        cli4.UnitPrice=100;
        cli4.List_Price__c = 12;
        cli4.Quantity=1;
          
        ContractLineItem cli5=new ContractLineItem();
        cli5.Description='Creating the Contract Line items2';
        cli5.ServiceContractid=lstctObj.get(2).id;
        cli5.PricebookEntryId=pbEntry.get(2).id;
        cli5.UnitPrice=100;
        cli5.List_Price__c = 12;
        cli5.Quantity=1;
        cli5.StartDate=Datetime.now().dateGMT();
        cli5.EndDate=Datetime.now().dategmt().addMonths(3);
          
        ContractLineItem cli6=new ContractLineItem();
        cli6.Description='Creating the Contract Line items2';
        cli6.ServiceContractid=lstctObj.get(2).id;
        cli6.PricebookEntryId=pbEntry.get(0).id;
        cli6.UnitPrice=100;
        cli6.List_Price__c = 12;          
        cli6.StartDate=Datetime.now().dateGMT();
        cli6.EndDate=Datetime.now().dategmt().addMonths(2);
        cli6.Quantity=1;
          
        lstcli.add(cli1);
        lstcli.add(cli2);
        lstcli.add(cli3);
        lstcli.add(cli4);
        lstcli.add(cli5);
        lstcli.add(cli6);
        insert lstcli;
          
        Pricebook2 customPB = new Pricebook2(Name='Direct Customers', isActive=true);
        insert customPB;

        
        List<Product2> lstProds2=new List<Product2>();
        lstProds2.add(new Product2(Name = 'Dominate',ProductCode = 'PLAN-DOM ',Family='Bundle',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Reviews Core',ProductCode = 'SW-REV-LITE ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Reviews AI',ProductCode = 'SW-REV ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Messaging AI',ProductCode = 'SW-MSG ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Listings Core AI',ProductCode = 'SW-LST-LITE ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Listings AI',ProductCode = 'SW-LST ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Listings Healthcare',ProductCode = 'SW-LST-HLTH ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Listings Hospitality',ProductCode = 'SW-LST-HSPT ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Social AI',ProductCode = 'SW-SCL ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Appointments',ProductCode = 'SW-APT ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Appointments Pro',ProductCode = 'SW-APTPRO ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Chatbot AI',ProductCode = 'SW-WBC ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Referrals',ProductCode = 'SW-REF ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Surveys AI',ProductCode = 'SW-SRV-LCTN ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Surveys AI',ProductCode = 'SW-SRV-RESP ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Ticketing',ProductCode = 'SW-TKT ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Insights',ProductCode = 'SW-INS ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Benchmarking',ProductCode = 'SW-BNC ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Mass Texts',ProductCode = 'SW-MAS-TEXT ',ProductType__c='Domain',isActive = true));
        lstProds2.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'SW-GGL-SLRT ',ProductType__c='Domain',isActive = true));
        lstProds2.add(new Product2(Name = 'Payments',ProductCode = 'PY-PAY ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'BECS Direct',ProductCode = 'PY-BECS ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Buy Now Pay Later',ProductCode = 'PY-BUY-NWPY-LATR ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Payments Integrations',ProductCode = 'PY-INT ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Charge Back Fees',ProductCode = 'PY-CHR-BACK-FEES ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Card Reader',ProductCode = 'PY-CRD-REDR ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Field Reader',ProductCode = 'PY-FLD-REDR ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'QR Code',ProductCode = 'PY-QR ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Managed Services for Reviews',ProductCode = 'SS-MNG-SERV-REVW ',ProductType__c='Services',isActive = true));
        lstProds2.add(new Product2(Name = 'Managed Services for Chats',ProductCode = 'SS-MNG-SERV-WBCHT ',ProductType__c='Services',isActive = true));
        lstProds2.add(new Product2(Name = 'Managed Services for Social',ProductCode = 'SS-MNG-SERV-SOCL ',ProductType__c='Services',isActive = true));
        lstProds2.add(new Product2(Name = 'Birdeye Pages',ProductCode = 'SS-MNG-SERV-PGES ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Premium Support',ProductCode = 'SS-PRM-SPRT ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Professional Services',ProductCode = 'SS-PRF-SERV ',ProductType__c='Services',isActive = true));
        lstProds2.add(new Product2(Name = 'Standard Integrations',ProductCode = 'SW-BSC-INTG ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Premium Integrations',ProductCode = 'SW-PRM-INTG ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Enterprise Integrations',ProductCode = 'SW-ENT-INTG ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'One-Time Professional Services',ProductCode = 'OTS-PRF-SERV ',ProductType__c='Services',isActive = true));
        lstProds2.add(new Product2(Name = 'Setup Fee',ProductCode = 'OTS-SET-UP ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Carrier Registration Fee - Standard',ProductCode = 'TX-REG-STD ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Carrier Registration Fee - Low Volume',ProductCode = 'TX-REG-LV ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Carrier Registration Fee - Toll Free Number',ProductCode = 'TX-REG-TFN ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Carrier Texting Fee - Standard',ProductCode = 'TX-LEASE-STD ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Carrier Texting Fee - Low Volume',ProductCode = 'TX-LEASE-LV ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Carrier Texting Fee - Toll Free Number',ProductCode = 'TX-LEASE-TFN ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Flex ',ProductCode = 'PLAN-FLX',Family='Bundle',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Growth ',ProductCode = 'PLAN-GRW',Family='Bundle',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Reseller Cobranded',ProductCode = 'PLAN-RES-CO-BRND ',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Reseller Whitelabel',ProductCode = 'PLAN-RES-WHT-LBL ',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Starter',ProductCode = 'PLAN-STR ',Family='Bundle',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Payments - Credit Cards',ProductCode = 'PY-CRT-CARD-P ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Payments - Debit Cards',ProductCode = 'PY-DBT-CARD-P ',ProductType__c='Feature',isActive = true));
        lstProds2.add(new Product2(Name = 'Payments - ACH',ProductCode = 'PY-ACH ',ProductType__c='',isActive = true));
        lstProds2.add(new Product2(Name = 'Enterprise',ProductCode = 'PLAN-ENT',Family='Bundle',ProductType__c='Bundle',isActive = true));
        lstProds2.add(new Product2(Name = 'Managed Services - Cube Online',ProductCode = 'SS-MNG-SERV-CUBE ',ProductType__c='Services',isActive = true));
        lstProds2.add(new Product2(Name = 'Reserve Fund',ProductCode = 'ReserveFund ',ProductType__c='',isActive = true));
        Insert lstProds2;
        
        LIST<Product2> listProdENT= [select Id,Name,ProductCode ,Family, IsActive from Product2 where ProductCode='PLAN-ENT' and IsActive =true];
        //Create Bundle_Feature__c
       List<SBQQ__ProductOption__c> lstBunOptionFeatures=new List<SBQQ__ProductOption__c>();
        //Dominate
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(8).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(11).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Flex
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Growth                                                               
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(8).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //starter                                                    
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(2).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(3).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(5).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Enterprise                                             
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Reseller Cobranded   
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        //Reseller Whitelabel 
        lstBunOptionFeatures.add(new SBQQ__ProductOption__c(SBQQ__ConfiguredSKU__c=listProdENT[0].Id,SBQQ__OptionalSKU__c = lstProds2.get(38).Id, SBQQ__Number__c = 10, SBQQ__Required__c=true, SBQQ__Bundled__c=false));
        insert lstBunOptionFeatures;
      }
    
    public Static testmethod  Void getContractData(){        
        
        test.startTest();
        LIST<SERVICECONTRACT> serv= [SELECT ID FROM SERVICECONTRACT LIMIT 1];
        ServiceContractToContract.wrapperSCObject wrapObject = ServiceContractToContract.getContractData(serv[0].id);
        ServiceContractToContract.CreateContractSubs(wrapObject);
        ServiceContractToContract.ServiceContractToRecurly(wrapObject);
        test.stopTest();
    }
    
    public Static testmethod  Void getContractData2(){        
        
        test.startTest();
        LIST<SERVICECONTRACT> serv= [SELECT ID FROM SERVICECONTRACT LIMIT 2];
        ServiceContractToContract.wrapperSCObject wrapObject = ServiceContractToContract.getContractData(serv[1].id);
        ServiceContractToContract.CreateContractSubs(wrapObject);
        ServiceContractToContract.ServiceContractToRecurly(wrapObject);
        test.stopTest();
    }
    
    public Static testmethod  Void getContractData3(){        
        
        test.startTest();
        ServiceContractToContractHelper.peacockProduct();
        LIST<SERVICECONTRACT> serv= [SELECT ID FROM SERVICECONTRACT LIMIT 3];
        ServiceContractToContract.wrapperSCObject wrapObject = ServiceContractToContract.getContractData(serv[2].id);
        ServiceContractToContract.CreateContractSubs(wrapObject);
        ServiceContractToContract.ServiceContractToRecurly(wrapObject);
        test.stopTest();
    }
  @isTest
    public static void testQuoteLineItemsCtrl(){
        Test.startTest();
        ServiceContractToContract.justIncrement();
        Test.stopTest();
    }


}