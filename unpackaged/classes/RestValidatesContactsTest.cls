/*****************************************************************************************
* Class         : RestValidatesContactsTest
* Purpose       : Test class for RestValidatesContacts
* Created       : June 19, 2020    Om Shankar
* Modifications :  
*****************************************************************************************/

@isTest
Public Class RestValidatesContactsTest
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
        
        List<BillingCountry__c> lstBillingCountry =new List<BillingCountry__c>();
        lstBillingCountry.add(new BillingCountry__c(Name='UNITED STATES',CountryCode__c='US'));
        lstBillingCountry.add(new BillingCountry__c(Name='New York',StateCode__c='NY'));
        insert lstBillingCountry;

        
        List<CRM_Detail__c>lstCRMToInsert=new List<CRM_Detail__c>();
        lstCRMToInsert.add(new CRM_Detail__c(name='ABELDent'));
        lstCRMToInsert.add(new CRM_Detail__c(name='other'));
        insert lstCRMToInsert;
        
        Account acc = new Account(name='Test',CRM_Detail__c = lstCRMToInsert.get(0).Id,CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111111122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;*/
        
    
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Type='Existing Business',Accountid=acc.id,Payment_Mode__c='Manual Invoice',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Billing_Frequency__c='Annual',Subscription_Months__c=2,Payment_Mode__c='Manual Invoice',upsell_type__c='Re-Contract',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Term__c='Annual',name='Test Opp-upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        
        insert lstOpportunity;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        oppObj.Stagename='Finalize';
        Update oppObj;
        
        Opportunity oppObj1 =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND upsell_type__c='Re-Contract' limit 1];
        oppObj1.Stagename='Finalize';
        Update oppObj1;
        
        Opportunity oppObj2 =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND upsell_type__c='Add Location' limit 1];
        oppObj2.Stagename='Finalize';
        //Update oppObj2;
        
        Id pricebookId = Test.getStandardPricebookId();

        //Create  products
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Reviews AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Core Product',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Messenger',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Interactions',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Integrations',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Google Seller Ratings',ProductCode = 'GSR',ProductType__c='Domain',isActive = true));
        lstProds.add(new Product2(Name = 'Chatbot AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Ticketing',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Benchmarking',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Insights',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Surveys AI',ProductType__c='Feature',isActive = true));
        lstProds.add(new Product2(Name = 'Professional Services',productcode='ProfServ',ProductType__c='Services',isActive = true));
        lstProds.add(new Product2(Name = 'Mass Texting',productcode='mass_texting',ProductType__c='Domain',isActive = true));
        Insert lstProds;
        Id bundledProdId=lstProds.get(0).Id;
        system.debug('bundledProdId%%%%%'+bundledProdId);
        //Create Bundle_Feature__c
        /*
        List<Bundle_Feature__c> lstBunFeatures=new List<Bundle_Feature__c>();
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(1).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(2).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(3).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(4).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(5).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(6).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(7).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(8).id,Included__c=true,Is_Addon_Editable__c=false));
        lstBunFeatures.add(new Bundle_Feature__c(Bundle_Product__c=bundledProdId,Feature_Product__c=lstProds.get(14).id,Included__c=false,Is_Addon_Editable__c=true));
        insert lstBunFeatures;
        */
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
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(14).Id,UnitPrice = 5.00,IsActive = true));
        insert pbEntry;

        //create  opportunity line item. 
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj.Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(14).Id,TotalPrice = 10 * pbEntry.get(14).UnitPrice));
        
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(2).Id,TotalPrice = 10 * pbEntry.get(2).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(3).Id,TotalPrice = 10 * pbEntry.get(3).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(4).Id,TotalPrice = 10 * pbEntry.get(4).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(5).Id,TotalPrice = 10 * pbEntry.get(5).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(6).Id,TotalPrice = 10 * pbEntry.get(6).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(7).Id,TotalPrice = 10 * pbEntry.get(7).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(8).Id,TotalPrice = 10 * pbEntry.get(8).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(9).Id,TotalPrice = 10 * pbEntry.get(9).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(10).Id,TotalPrice = 10 * pbEntry.get(10).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(11).Id,TotalPrice = 10 * pbEntry.get(11).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(12).Id,TotalPrice = 10 * pbEntry.get(12).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(13).Id,TotalPrice = 10 * pbEntry.get(13).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppObj1.Id,Quantity = 2,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(14).Id,TotalPrice = 10 * pbEntry.get(14).UnitPrice));
        insert lstLineItems;
        
        
    }
    
    //Testmethod
     Public Static testmethod  Void checkDuplicates()
    {   RestValidatesContacts.ContactWrapper contactsWrap;
        Opportunity opp1 =[Select Id,stagename from Opportunity where stagename='Finalize' limit 1];
        List<RestValidatesContacts.ContactWrapper> lstcontactsWrap = new List<RestValidatesContacts.ContactWrapper>();                
        contactsWrap = new RestValidatesContacts.ContactWrapper();
        contactsWrap.firstName='Test';
        contactsWrap.lastname='shankar';
        contactsWrap.email='test@test.com';
        contactsWrap.phone='9212345678';
        contactsWrap.mobile='9212345678';
        contactsWrap.title='Payment POC';
        lstcontactsWrap.add(contactsWrap);
        
        contactsWrap = new RestValidatesContacts.ContactWrapper();
        contactsWrap.firstName='user';
        contactsWrap.lastname='test';
        contactsWrap.email='test.shankar@birdeye.com';
        contactsWrap.phone='9111111122';
        contactsWrap.mobile='9122111122';
        contactsWrap.title='Payment POC';
        lstcontactsWrap.add(contactsWrap);
        system.debug(lstcontactsWrap.size());
        RestValidatesContacts.RequestWrapper request = new RestValidatesContacts.RequestWrapper();
        
        
        request.opportunityId=opp1.Id;
        request.contactsToValidates=lstcontactsWrap;
        
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/ValidatesContacts';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        RestValidatesContacts.ResponseWrapper response = RestValidatesContacts.doPost();
    }
    
}