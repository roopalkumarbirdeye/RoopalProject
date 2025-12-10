@isTest
private class Queueable_QuotaCreditTest {

    @testsetup
    public static Void testsetup()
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
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18') );
        insert msList;
        
        List<Quota_Credit_Config__c> listQCConfig = new List<Quota_Credit_Config__c>();
        listQCConfig.add(new Quota_Credit_Config__c(Name='Channel_Renewal',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null,Debook_Period_By_Entity__c='[{"nm":"US","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"UK","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"AU","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]}]'));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Commercial_Existing Business',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Small Business_Renewal',ACV_Limit__c= 0,No_of_Month__c= 90,QC_Percent__c= 1,Rule_Applied__c= null,Debook_Period_By_Entity__c='[{"nm":"US","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"UK","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"AU","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]}]'));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Channel_Existing Business',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Mid Market_Existing Business',ACV_Limit__c= 10000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Small Business_Existing Business',ACV_Limit__c= 0,No_of_Month__c= 90,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Enterprise_Renewal',ACV_Limit__c= 25000,No_of_Month__c= 365,QC_Percent__c= 1,Rule_Applied__c= null,Debook_Period_By_Entity__c='[{"nm":"US","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"UK","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"AU","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]}]'));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Mid Market_Renewal',ACV_Limit__c= 10000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null,Debook_Period_By_Entity__c='[{"nm":"US","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"UK","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"AU","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]}]'));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Commercial_Renewal',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null,Debook_Period_By_Entity__c='[{"nm":"US","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"UK","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]},{"nm":"AU","lwrap":[{"val":180,"nm":"New"},{"val":180,"nm":"Exist"}]}]'));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Enterprise_Existing Business',ACV_Limit__c= 25000,No_of_Month__c= 365,QC_Percent__c= 1,Rule_Applied__c= null));
        insert listQCConfig;
        Account acc = getAccount();
        insert acc;
        Account accMidMarket = getMidMarketAccount();
        insert accMidMarket;

        List<Opportunity> listOpportunity = getListOpportunity(acc.Id);
        listOpportunity.addAll(getListOpportunity(accMidMarket.Id));
        insert listOpportunity;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        List<Product2> lstProds=new List<Product2>();
        lstProds.add(new Product2(Name = 'Premium Annual',ProductCode = 'enterprise_annual',Product_Description_Contract__c='Reviews, Messenger, Integrations',ProductType__c='Bundle',Billing_Frequency__c='Annual',Family='Direct',isActive = true));
        lstProds.add(new Product2(Name = 'Listings AI',ProductCode = 'Listings AI',Product_Description_Contract__c='-﻿ Online Listing: Create consistent business listing (name, address, phone number) on 50+ sites; share photos, videos, and incentives on 50+ sites.',ProductType__c='Feature',isActive = true));
        Insert lstProds;

        //Create pricebook entry
        List<PricebookEntry>pbEntry=new List<PricebookEntry>();
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(0).Id,UnitPrice = 200.00,IsActive = true));
        pbEntry.add(new PricebookEntry(Pricebook2Id = pricebookId,Product2Id = lstProds.get(1).Id,UnitPrice = 20.00,IsActive = true));        
        insert pbEntry;
        
        //create  opportunity line item. 
        List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
        lstLineItems.add(new OpportunityLineItem(OpportunityId = listOpportunity[0].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(0).Id,TotalPrice = 10 * pbEntry.get(0).UnitPrice));
        lstLineItems.add(new OpportunityLineItem(OpportunityId = listOpportunity[1].Id,Quantity = 10,Subscription_Months__c=12,PricebookEntryId = pbEntry.get(1).Id,TotalPrice = 10 * pbEntry.get(1).UnitPrice));
        //insert lstLineItems;
        
        
    }
    
    private static Account getAccount(){
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Small Business',Customer_Segment__c='Small Business',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        return acc;
    }
    
    private static Account getMidMarketAccount(){
        Account acc = new Account(name='Test 2',Subscription_Expiration_Date__c=Date.today().addDays(100),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Customer_Segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        return acc;
    }
    
    private static Quota_Credit__c getQCRecord(){
        Quota_Credit__c qc = new Quota_Credit__c(Quota_Credit__c=100,OwnerId=userinfo.getUserId());
        return qc;
    }
    
    private static List<Opportunity> getListOpportunity(Id accId){
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Professional_Fee__c = 1 , Setup_Fees__c = 1, Accountid=accId,Term__c='Annual',name='Test Opp',Stagename='Qualify',Customer_Segment__c='Small Business',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Small Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',Customer_Segment__c='Mid Market',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Reactivation',Customer_Segment__c='Commercial',Opportunity_Sales_Segment__c='Commercial',Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Renewal',Customer_Segment__c='Enterprise',Opportunity_Sales_Segment__c='Enterprise',Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Customer_Segment__c='Channel',Opportunity_Sales_Segment__c='Channel',Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date()));

        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c = 'Reactivation',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Small Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c = 'New',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Small Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c = 'Reactivation',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c = 'New',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Mid Market',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c = 'Reactivation',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Commercial',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c = 'New',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Commercial',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c = 'Reactivation',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Enterprise',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c = 'New',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Enterprise',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c = 'Reactivation',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Channel',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        lstOpportunity.add( new Opportunity(Accountid=accId,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Upsell_Type__c = 'New',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Channel',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        return lstOpportunity;
    }
    
    private static List<Opportunity> getOpportunity(){
List<Opportunity> lstOpportunity = [SELECT Id, CurrencyIsoCode, IsDeleted, AccountId, RecordTypeId, Name, StageName, Amount,
                                    CloseDate, Type, NextStep, LeadSource, IsWon, OwnerId,
                                    MRR__c, Term__c, Annual_Revenue__c,Subscription_Plan__c, Setup_Fees__c,
                                    Owner_Segment__c, Invoice_Billing__c,
                                    Contract_Start_Date__c, Contract_End_Date__c,
                                    Account_Segment__c, Tradeshow_Name__c,
                                    MQL_Date_Time__c, Account_Number__c, ACV_Formatted__c,
                                    Account_Business_Type__c, Annual_Or_Monthly__c, Auto_Renewal__c,
                                    Original_Contract_Start_Date__c, Owner_Name__c, Payment_Mode__c, Payment_Status__c,
                                    Payment_Term__c, Plan_Name__c,Qualified_Date__c, Setup_Fees_Charged__c, 
                                    Special_Terms__c, Subscription_Days__c,
                                    Subscription_Months__c, TotalDiscount__c, Upsell_Type__c, Billing_Frequency__c, Business_Contact__c,
                                    Total_Tax__c,Previous_MRR__c,Term_in_Months_and_Days__c, ARR__c, 
                                    Opportunity_Sales_Segment__c, Professional_Fee__c, 
                                    Customer_Segment__c, Approval_Type__c, Renewal_Term_Approval__c,
                                    Renewal_Term__c,Conversion_Rate__c, /*First_Assigned_Date__c,*/ Plan_Name2__c, Account.Customer_Segment__c,Assigned_SDR__c FROM Opportunity limit 100];
        //System.enqueueJob(new Queueable_QuotaCredit(lstOpportunity));
        return lstOpportunity;
    }
    
    public static testmethod void testQuotaCreditForClosedWonSmallBusinessSubscriptionMonths(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Subscription_Months__c=11;
                //opp.Opportunity_Sales_Segment__c='Mid Market';
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        Account ac = [SELECT Id FROM Account Where Name = 'Test' LIMIT 1]; //Nagaraju
        UtilTestDataCreation.createConRecords(1,ac);//Nagaraju
        UtilTestDataCreation.createContactForAccounts(new List<Account>{ac});//Nagaraju
        UtilTestDataCreation.createLeads(1);//Nagaraju
        UtilTestDataCreation.createAccount();//Nagaraju
        UtilTestDataCreation.createOpportunity();//Nagaraju
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));//Nagaraju
        
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonSubscriptionMonths(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Subscription_Months__c=11;
                opp.Opportunity_Sales_Segment__c='Mid Market';
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonSubscriptionMonthsCommercial(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Subscription_Months__c=11;
                opp.Opportunity_Sales_Segment__c='Commercial';
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonSubscriptionMonthsChannel(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Subscription_Months__c=11;
                opp.Opportunity_Sales_Segment__c='Channel';
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonSubscriptionMonthsEnterprise(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Subscription_Months__c=11;
                opp.Opportunity_Sales_Segment__c='Enterprise';
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
     
    
    public static testmethod void testQuotaCreditForClosedWonExistingBusiness(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            system.debug('JSON.serialize(opp)------>>>>'+JSON.serialize(opp));
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.EXISTING_BUSINESS;
                opp.Opportunity_Sales_Segment__c='Enterprise';
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        system.debug('JSON.serialize(listOpportunity)------>>>>'+JSON.serialize(listOpportunity));
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonReactivation(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Opportunity_Sales_Segment__c='Channel';
                opp.Contract_Start_Date__c = system.today().addDays(45);
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }

    public static testmethod void testQuotaCreditForClosedWonReactivationCommercial(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Opportunity_Sales_Segment__c='Commercial';
                opp.Contract_Start_Date__c = system.today().addDays(45);
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonReactivationEnterprise(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Opportunity_Sales_Segment__c='Enterprise';
                opp.Contract_Start_Date__c = system.today().addDays(45);
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonReactivationMidMarket(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Opportunity_Sales_Segment__c='Mid Market';
                opp.Contract_Start_Date__c = system.today().addDays(45);
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonReactivationSubscriptionMonth(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Subscription_Months__c=11;
                opp.Contract_Start_Date__c = system.today().addDays(45);
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        Queueable_QuotaCredit.getPreviousTotalACV(listOpportunity);
        test.stopTest();
    }
    
    
    public static testmethod void testQuotaCreditForClosedWonRenewal(){
        Test.startTest();
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.RENEWAL;
                opp.Opportunity_Sales_Segment__c='Commercial';
                opp.Contract_Start_Date__c = system.today();
                listOpportunity.add(opp);
            }  
        }
   //     update listOpportunity;
        System.enqueueJob(new Queueable_QuotaCredit(listOpportunity));
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditForClosedWonReactivationMidMark(){
        Test.startTest();
        Account acc = getMidMarketAccount();
        insert acc;
        acc.Subscription_Expiration_Date__c=system.today().addDays(100);
        update acc;
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Opportunity_Sales_Segment__c='Mid Market';
                opp.Contract_Start_Date__c = system.today();
                opp.AccountId=acc.Id;
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        Helper_QuotaCredit.quotaRecNewBusinessReactivation(listOpportunity,null);
        
        test.stopTest();
    }
    public static testmethod void testcheckQuotaCreditRecord(){
        Account acc = getMidMarketAccount();
        insert acc;
        test.startTest();
            Quota_Credit__c qc = getQCRecord();
            qc.Account__c=acc.Id;
            insert qc;
            Quota_Credit__c qc2 = getQCRecord();
            qc2.Account__c=acc.Id;
            qc2.Type__c='Downsell';
            insert qc2;
            Helper_QuotaCredit qcHelper = new Helper_QuotaCredit();
            Helper_QuotaCredit.checkQuotaCreditRecord(qc.Id);
        test.stopTest();
    }
    
    public static testmethod void testcheckQuotaCreditRecordForNull(){
        test.startTest();
            Quota_Credit__c qc = getQCRecord();
            insert qc;
            Helper_QuotaCredit qcHelper = new Helper_QuotaCredit();
            Helper_QuotaCredit.checkQuotaCreditRecord(null);
            Helper_QuotaCredit.opportunityOnboardRepCSM(null,null); //Nagaraju
        try{ Helper_QuotaCredit.quotaCreditOwnerDataSetup(null);}catch(Exception e){}//Nagaraju
        Helper_QuotaCredit.quotaRecNewBusinessReactivation(null,null);//Nagaraju
        test.stopTest();
    }
    
    public static testmethod void testQuotaCreditSplit(){
        test.startTest();
            Quota_Credit__c qc = getQCRecord();
            insert qc;
            Helper_QuotaCredit.splitQCRecord(qc.Id, userinfo.getUserId(),10);
        test.stopTest();
    }
    public static testmethod void testQuotaCreditSplitNull(){
        test.startTest();
            Quota_Credit__c qc = getQCRecord();
            insert qc;
            Helper_QuotaCredit.splitQCRecord(qc.Id, null,10);
        test.stopTest();
    }
    public static testmethod void testQuotaCreditSplitPercentNull(){
        test.startTest();
            Quota_Credit__c qc = getQCRecord();
            insert qc;
            Helper_QuotaCredit.splitQCRecord(qc.Id, null,null);
        test.stopTest();
    }
    
    public static testmethod void testGetQuotaCreditDate(){
        test.startTest();   
            Queueable_QuotaCredit.GetQuotaCreditDate(date.today(), date.today().addDays(45));
            Queueable_QuotaCredit.GetQuotaCreditDate(date.today().addDays(45), date.today());            
            Queueable_QuotaCredit.GetQuotaCreditDate(date.today().addDays(55), date.today());
            Date myDate1 = Date.newInstance(2022, 1, 14);
            Date myDate2 = Date.newInstance(2021, 2, 13);
            Queueable_QuotaCredit.GetQuotaCreditDate(myDate1, myDate2);
            Queueable_QuotaCredit.checkNullString(null);
            Queueable_QuotaCredit.checkNullDecimal(null);
        Account acc =getAccount();
        List<Opportunity> opp =getListOpportunity(acc.Id);
        
        Quota_Credit_Rule__c ru;
   //     Queueable_QuotaCredit.quotaCreditRecord(opp[0],'',1.2,acc.OwnerId,ru);
        test.stopTest();
    }
    
    @isTest
    static void testQuotaQCDatechange(){
        Account acc = getMidMarketAccount();
        insert acc;
        test.startTest();
            Quota_Credit__c qc = getQCRecord();
            qc.Account__c=acc.Id;
            qc.Quota_Credit_Date__c = Date.today();
            insert qc;
        
            qc.Quota_Credit_Date__c = Date.today().addDays(2);
            update qc;
            
        test.stopTest();
    }
    
    @isTest
     static void testQuotaCreditForClosedWonMidMarketReactivation(){
        Test.startTest();
        Account acc = getMidMarketAccount();
        insert acc;
        acc.Subscription_Expiration_Date__c=system.today().addDays(100);
        update acc;
        List<Opportunity> listOpportunity= new List<Opportunity>();
        for(Opportunity opp: getOpportunity()){
            if(opp.Type==QuotaCreditConstant.NEW_BUSINESS){
                opp.Type = QuotaCreditConstant.REACTIVATION;
                opp.Opportunity_Sales_Segment__c='Mid Market';
                opp.Contract_Start_Date__c = system.today();
                opp.AccountId=acc.Id;
                listOpportunity.add(opp);
            }   
        }
        update listOpportunity;
        Helper_QuotaCredit.quotaRecNewBusinessReactivation(listOpportunity,null);
        
        test.stopTest();
    }
    
    @isTest
    static void testOpportunityOnboardRepCSM(){
        Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
       
        Id recId=[Select Id from Recordtype where name='Channel'].Id;
        Opportunity opp = new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Negotiate',CloseDate=datetime.now().date());
        insert opp;
        opp.Stagename='Finalize';
        opp.Demo_Held__c=true;
        opp.Upsell_Type__c='AS IS';
        opp.Type='Renewal';
        opp.Payment_Status__c='Paid';
        opp.RecordTypeId=recId;
        update opp;
        
        opp.Stagename='Closed Won';
        opp.payment_status__c='Paid';
        opp.onboard_status__c='Skipped';
        update opp;
    }
    
}