@isTest
public class OppProdsLineItemsCtrlTest {
    

    public static List<Opportunity> oppList;
    static testMethod void testGetopptys(){
        testData();
        OppProdsLineItemsCtrl objOPLI = new OppProdsLineItemsCtrl();
        objOPLI.opportunityId = oppList[0].Id;
        objOPLI.getopptys();
    }
    
     static testMethod void testGetopptysSub(){
        testData();
        OppProdsLineItemsCtrl objOPLI = new OppProdsLineItemsCtrl();
        objOPLI.opportunityId = oppList[1].Id;
        objOPLI.getopptys();
    }
     static testMethod void testGetopptysSub1(){
        testData();
         oppList[0].Upsell_Type__c = 'Add Add-Ons';
         update  oppList[0];	
        OppProdsLineItemsCtrl objOPLI = new OppProdsLineItemsCtrl();
        objOPLI.opportunityId = oppList[0].Id;
        objOPLI.getopptys();
    }
     static testMethod void testGetopptysSub2(){
        testData();
         oppList[0].Upsell_Type__c = 'Re-Contract';
         update  oppList[0];	
        OppProdsLineItemsCtrl objOPLI = new OppProdsLineItemsCtrl();
        objOPLI.opportunityId = oppList[0].Id;
        objOPLI.getopptys();
    }
    //Test setup method
    Public static Void testData()
    {
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Payment_Mode__c='Manual Invoice',Type='Existing Business',upsell_type__c='Add Location',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Upsell_Type__c='',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        
        insert lstOpportunity;
        oppList=new List<Opportunity>();
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc;
        for(Opportunity obj:lstOpportunity){
            obj.Stagename='Finalize';
            obj.Upsell_Type__c = 'New';
            oppList.add(obj);
        }
        update oppList; 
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
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(0).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = oppList.get(1).Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
      
        insert lstLineItems;
    }
    
    @isTest
    public static void testResellerBillingTable ()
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
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        test.startTest();
        Account accReseller = new Account(name='Test Reseller Billing Table',Segment__c='Channel',Type='Prospect', Industry = 'Advertising / Media / Agency');
        insert accReseller;
        Account insertedAcc = [Select id,name,Segment__c from Account where id =: accReseller.Id];
        //insertedAcc.Segment__c = 'Channel';
        //update insertedAcc;
        system.debug('Inserted Account Segment - ' +insertedAcc.Segment__c);
        
        Id recordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();

        Opportunity opp1 = new Opportunity(Accountid=insertedAcc.Id,Meeting_Set__c=System.today(),Term__c='Annual',name='Test Opp Reseller Billing',Stagename='1. Qualify',Type='Existing Business',CloseDate=datetime.now().date(), RecordTypeId=recordTypeId);
        insert opp1;
        
        Opportunity insertedOpp = [Select id,name,accountId,recordTypeId from Opportunity where id=:opp1.Id];
        system.debug('Opportunity record type id - ' +insertedOpp.RecordTypeId);
        
        Product2 proReseller =   new Product2 (Name = 'Reseller Cobranded', Family = 'Reseller', Billing_Frequency__c='Monthly', ProductType__c='Bundle', IsActive=true);
        insert proReseller;
        
        Product2 insertedProd = [Select Id,name from Product2 where id=:proReseller.Id];
        
        Reseller_Billing__c objResl = new Reseller_Billing__c();
        objResl.Account__c = insertedAcc.Id;
        objResl.Opportunity__c = insertedOpp.Id;
        objResl.Product__c = insertedProd.Id;
        objResl.Start_Qty__c =1;
        objResl.Min_Qty__c = 2;
        objResl.End_Qty__c = 9;
        objResl.Price__c  = 1800;
        objResl.Type__c = 'Tier';
        insert objResl;
        
        OppProdsLineItemsCtrl objOPLI = new OppProdsLineItemsCtrl();
        objOPLI.opportunityId = insertedOpp.Id;
        objOPLI.getopptys();
        
        test.stopTest();
    }
}