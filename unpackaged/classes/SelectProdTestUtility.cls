@isTest
public class SelectProdTestUtility {
    
    public static User objUser;
    public static List<Account> listAccount;
    public static List<Contact> listContact;
    public static List<Opportunity> listOpportunity;
    public static List<Product2> listProduct;
    public static List<PriceBook2> listPriceBook2;
    public static List<PriceBookEntry> listPriceBookEntry;
    public static List<OpportunityLineItem> listOppLineItem;
    public static List<PricingRule__c> listPricingRules;
   // public static List<Bundle_Feature__c> listBundleFeatures;
    public static List<Account_SDR_Assignment__c> listAccountSDR;
    public static List<API_Config__c> listAPICOnfig;
    public static List<ApprovalProcessCoupons__c> listApprovalProcss;
//    public static List<ServiceContract> listServiceContract;
    
    public static User createUser(){
        Profile prof = [select id from profile where name LIKE '%Admin%' LIMIT 1];
        User usr = new User();
        usr.firstName = 'Test';
        usr.lastName = 'User';
        usr.profileId = prof.id;
        usr.username = 'test@test.com';
        usr.email = 'test@test.com';
        objUser = usr;
        return objUser;
    }
    
    public static List<Account_SDR_Assignment__c> createAccountSDR(){
        
        
        listAccountSDR =new List<Account_SDR_Assignment__c>();
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        listAccountSDR.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert listAccountSDR;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        return listAccountSDR;
    }
    
     public static List<API_Config__c> createAPIConfig(){
         
         listAPICOnfig = new List<API_Config__c>();
         
         API_Config__c   apiConfig=new API_Config__c(Name='SignupAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/signup',Enabled__c=true,Time_Out__c=8,Type__c='SignupAPI');
         insert apiConfig;
         
         listAPICOnfig.add(apiConfig);
         
         return listAPICOnfig;
    }
   
    public static List<Account> createAccounts(){
        
        listAccount = new List<Account>();
        
        Account acc = new Account(name='Test',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date());
        Account acc1 = new Account(name='Test',segment__c='SMB',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date());
        
        listAccount.add(acc);
        listAccount.add(acc1);
        
        insert listAccount;
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        return listAccount;
    }
    
    public static List<Contact> createContacts(){
        
        listContact = new List<Contact>();
        
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser2929@birdeye.com';
        objContact.Phone = '8527680015';
        objContact.accountid= (listAccount[0] != null?listAccount[0].id:null);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Seniority_Level__c ='Founder/Owner';
        objContact.Department__c='Executive';
        
        listContact.add(objContact);
        
        insert listContact;
        
        return listContact;
    }
    
    public static List<Opportunity> createOpportinity(){
        
        Id userId=[Select Id,Name,userrole.name from User where userrole.Name LIKE '%SDR%' LIMIT 1].ID;
        listOpportunity = new List<Opportunity>();
        
        Opportunity opp = new Opportunity(Accountid=(listAccount[0] != null?listAccount[0].id:null),Meeting_Set__c=System.today(),Term__c='Annual',name='Test Opp',Stagename='1. Qualify',CloseDate=datetime.now().date(),Type='New Business',Industry__c='Beauty', Lead_Campaign__c='tradeshow');
        Opportunity opp1 = new Opportunity(Accountid=(listAccount[0] != null?listAccount[0].id:null),Meeting_Set__c=System.today(),Term__c='Annual',name='Test Opp-upsell',Stagename='1. Qualify',Type='Existing Business',CloseDate=datetime.now().date(), Lead_Campaign__c=' ');
        Opportunity opp2 = new Opportunity(Accountid=(listAccount[0] != null?listAccount[0].id:null),Meeting_Set__c=System.today(),Term__c='Annual',name='Test Opp-upsell',Stagename='1. Qualify',Type='Renewal',CloseDate=datetime.now().date(), Lead_Campaign__c='tradeshow');
        Opportunity opp3 = new Opportunity(Accountid=(listAccount[0] != null?listAccount[0].id:null),ownerId=userId,Meeting_Set__c=System.today(),Term__c='Annual',name='Test Opp-upsell',Stagename='1. Qualify',Type='Renewal',CloseDate=datetime.now().date(),LeadSource ='Trade Show', Lead_Campaign__c='tradeshow');
		//Opportunity opp4 = new Opportunity(Accountid=(listAccount[0] != null?listAccount[0].id:null),Meeting_Set__c=System.today(),Term__c='Annual',name='Test Opp',Stagename='1. Qualify',CloseDate=datetime.now().date(),Type='New Business',Industry__c='Beauty',LeadSource ='Trade Show');

        listOpportunity.add(opp);
        listOpportunity.add(opp1);
        listOpportunity.add(opp2);
        listOpportunity.add(opp3);
        //listOpportunity.add(opp4);
        
        insert listOpportunity;
        system.debug('listOpportunity****'+listOpportunity);
        return listOpportunity;
    }
    
    public static List<Product2> createProduct2(){
        
        listProduct = new List<Product2>();
        
        //Create Product
        Product2 pro1 =   new Product2 (Name = 'Premium Annual',productCode='Premium Annual', Family = 'Direct', Billing_Frequency__c='Annual', ProductType__c='Bundle', IsActive=true);
        Product2 prodM = new Product2(Name = 'Professional Monthly', productCode='Professional Monthly',Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Bundle', IsActive=true);
        Product2 proPA = new Product2(Name = 'Premium Annual', productCode='Premium Annual',Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Bundle', IsActive=true);
        Product2 proPM = new Product2(Name = 'Premium Monthly',productCode='Premium Monthly', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Feature', IsActive=true);
        Product2 proSA = new Product2(Name = 'Standard Annual', productCode='Standard Annual', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Bundle', IsActive=true);
        Product2 proSM = new Product2(Name = 'Standard Monthly',productCode='Standard Monthly', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Feature', IsActive=true);
        Product2 prodReview = new Product2(Name = 'Reviews AI', productCode='Reviews AI', Family = 'Direct', Billing_Frequency__c='Annual', ProductType__c='Feature', IsActive=true);
        Product2 prodBirdeyePages = new Product2(Name = 'Birdeye Pages', productCode='Birdeye Pages',Group_by__c='Payment', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Add-On', IsActive=true);
        Product2 pro =   new Product2 (Name = 'Professional Annual', productCode='Professional Annual', Family = 'Direct', Billing_Frequency__c='Annual', ProductType__c='Bundle', IsActive=true);
        Product2 proReseller =   new Product2 (Name = 'Reseller Cobranded', productCode='Reseller Cobranded', Family = 'Reseller', Billing_Frequency__c='Annual', ProductType__c='Bundle', IsActive=true);
        Product2 probiannual =   new Product2 (Name = 'Premium Biannual', productCode='Premium Biannual', Family = 'Direct', Billing_Frequency__c='Biannual', ProductType__c='Bundle', IsActive=true);
        Product2 proquarter =   new Product2 (Name = 'Premium Quarterly', productCode='Premium Quarterly', Family = 'Direct', Billing_Frequency__c='Quarterly', ProductType__c='Bundle', IsActive=true);
        Product2 proPayMon = new Product2(Name = 'Payments', productCode='Payments', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Feature', IsActive=true);
        Product2 proPayAnn = new Product2(Name = 'Payments',productCode='Payments', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Feature', IsActive=true);
        Product2 proPayMonACH = new Product2(Name = 'ACH Payments',productCode='ACH',Group_by__c='Payment', Family = '', Billing_Frequency__c='Monthly', ProductType__c='Feature', IsActive=true);
        Product2 proPayAnnACH = new Product2(Name = 'ACH Payments',productCode='ACH',Group_by__c='Payment', Family = '', Billing_Frequency__c='Annual', ProductType__c='Feature', IsActive=true);
        Product2 proPayAnnCard = new Product2(Name = 'Payments_Card_Readers',productCode='Payments_Card_Readers',Group_by__c='Payment', Family = '', Billing_Frequency__c='Annual', ProductType__c='Feature', IsActive=true, Payment_Type__c='One-Time');
        Product2 proPayMonCard = new Product2(Name = 'Payments_Card_Readers',productCode='Payments_Card_Readers',Group_by__c='Payment', Family = '', Billing_Frequency__c='Monthly', ProductType__c='Feature', IsActive=true,Payment_Type__c='One-Time');
        Product2 prodmanagedchat = new Product2(Name = 'Managed services for chats', productCode='ms_for_chats', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Services', IsActive=true);
        Product2 prodmanagedgoogle = new Product2(Name = 'Managed services for Google', productCode='ms_for_google', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Services', IsActive=true);
        Product2 prodmanagedreviews = new Product2(Name = 'Managed services for reviews', productCode='ms_for_reviews', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Services', IsActive=true);
        Product2 prodmanagedpro = new Product2(Name = 'Professional services - Custom analytics', productCode='ps_custom_analytics', Family = 'Direct', Billing_Frequency__c='Monthly', ProductType__c='Services', IsActive=true);
		//BIRDEYE-123091 -Appointments & Appointments Pro - Bizapps
        Product2 prodAppointment = new Product2(Name = 'Appointments Pro', productCode='appointments', ProductType__c='Feature', IsActive=true);

        listProduct.add(pro);
        listProduct.add(prodReview);
        listProduct.add(prodBirdeyePages);
        listProduct.add(prodM);
        listProduct.add(proPA);
        listProduct.add(proPM);
        listProduct.add(proSA);
        listProduct.add(proSM);
        listProduct.add(pro1);
        listProduct.add(proReseller);
        listProduct.add(probiannual);
        listProduct.add(proquarter);
        listProduct.add(proPayMon);
        listProduct.add(proPayAnn);
        listProduct.add(proPayMonACH);
        listProduct.add(proPayAnnACH);
        listProduct.add(proPayAnnCard);
        listProduct.add(proPayMonCard);
        listProduct.add(prodmanagedchat);
        listProduct.add(prodmanagedgoogle);
        listProduct.add(prodmanagedreviews);
        listProduct.add(prodmanagedpro);
        listProduct.add(prodAppointment);
        
        insert listProduct;
        
        return listProduct;
    }
    
    public static List<PriceBook2> createPriceBook2(){
        
        listPriceBook2 = new List<PriceBook2>();
        
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        
        listPriceBook2.add(standardPricebook);
        
        return listPriceBook2;
    }
    
    public static List<PricebookEntry> createlistPriceBookEntry(){
        
        listPriceBookEntry = new List<PricebookEntry>();
        
        //Create the PricebookEntry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[0].Id:null,
            UnitPrice = 1020,
            IsActive = true
        );
        
        PricebookEntry pbe1 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[1].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe2 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[2].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe3 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[9].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe4 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[10].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        
        PricebookEntry pbe5 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[11].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
         PricebookEntry pbe6 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[3].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        
        PricebookEntry pbe7 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[12].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe8 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[13].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
       
        PricebookEntry pbe15 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[15].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe16 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[16].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe17 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[17].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
		PricebookEntry pbe14 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[14].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe18 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[18].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe19 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[19].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe20 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[20].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        PricebookEntry pbe21 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[21].Id:null,
            UnitPrice = 1000,
            IsActive = true
        );
        
        PricebookEntry pbe22 = new PricebookEntry(
            Pricebook2Id = listPriceBook2 !=null?listPriceBook2[0].Id:null,
            Product2Id = listProduct != null?listProduct[22].Id:null,
            UnitPrice = 149,
            IsActive = true
        );

        
        listPriceBookEntry.add(pbe);
        listPriceBookEntry.add(pbe1);
        listPriceBookEntry.add(pbe2);
        listPriceBookEntry.add(pbe3);
        listPriceBookEntry.add(pbe4);
        listPriceBookEntry.add(pbe5);
        listPriceBookEntry.add(pbe6);
        listPriceBookEntry.add(pbe7);
        listPriceBookEntry.add(pbe8);
        listPriceBookEntry.add(pbe15);
        listPriceBookEntry.add(pbe16);
        listPriceBookEntry.add(pbe17);
        listPriceBookEntry.add(pbe14);
        listPriceBookEntry.add(pbe18);
        listPriceBookEntry.add(pbe19);
        listPriceBookEntry.add(pbe20);
        listPriceBookEntry.add(pbe21);
		listPriceBookEntry.add(pbe22);

        
        insert listPriceBookEntry;
        
        return listPriceBookEntry;
    }
    
    public static List<OpportunityLineItem> createOppLineItems(){
        
        listOppLineItem = new List<OpportunityLineItem>();
        OpportunityLineItem optLI = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[0].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[0].Id:null), 
                                                            Discount__c = 15, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365,
                                                            Quantity =3);
        
        OpportunityLineItem optLIs = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[1].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[0].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[0].Id:null), 
                                                            Discount__c = 30, Domain__c =5, UnitPrice=200,Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365,
                                                            Quantity =3);
        
        OpportunityLineItem optLI2 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[1].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[0].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[0].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200, Subscription_Months__c  = 12,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=365,
                                                            Quantity =3);
        OpportunityLineItem optLI3 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[1].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[1].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[1].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
        OpportunityLineItem optLI4 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[1].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[2].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[1].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
        OpportunityLineItem optLI5 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[2].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[2].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[3].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
         OpportunityLineItem optLI6 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[2].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[10].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[4].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
                                                   
         OpportunityLineItem optLI7 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[2].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[11].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[5].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);

        OpportunityLineItem optLI8 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[2].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[3].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[6].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);

          OpportunityLineItem optLI12 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[2].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[12].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[7].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
        
          OpportunityLineItem optLI13 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[2].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[13].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[8].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
        
        

        OpportunityLineItem optLI15 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[15].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[10].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);

        OpportunityLineItem optLI16 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[16].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[11].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);

        OpportunityLineItem optLI17 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[17].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[12].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
        
      OpportunityLineItem optLI14 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[14].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[9].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
        
         OpportunityLineItem optLI18 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[18].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[12].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
         OpportunityLineItem optLI19 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[19].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[13].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
         OpportunityLineItem optLI20 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[20].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[14].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);
         OpportunityLineItem optLI21 = new OpportunityLineItem(OpportunityId = (listOpportunity != null?listOpportunity[0].Id:null),
                                                            Product2Id = (listProduct != null?listProduct[21].Id:null), 
                                                            PricebookEntryId=(listPriceBookEntry !=null?listPriceBookEntry[15].Id:null), 
                                                            Discount__c = 30, Domain__c =5,UnitPrice=200, Hours__c =10, ListPrice__c = 200,Subscription_Months__c= 11,Annual_Or_Monthly_Unit_Price__c=200,Subscription_Days__c=335,
                                                            Quantity =3);


        listOppLineItem.add(optLI);
        listOppLineItem.add(optLIs);
        listOppLineItem.add(optLI2);
        listOppLineItem.add(optLI3);
        listOppLineItem.add(optLI4);
        listOppLineItem.add(optLI5);
        listOppLineItem.add(optLI6);
        listOppLineItem.add(optLI7);
        listOppLineItem.add(optLI8);
        listOppLineItem.add(optLI15);
        listOppLineItem.add(optLI16);
        listOppLineItem.add(optLI17);
        listOppLineItem.add(optLI14);
         listOppLineItem.add(optLI18);
         listOppLineItem.add(optLI19);
         listOppLineItem.add(optLI20);
         listOppLineItem.add(optLI21);

        insert listOppLineItem;
        
        System.debug('name of Product'+listOppLineItem.size());

        
        return listOppLineItem;
    }
    /*
    public static List<PricingRule__c> createPricingRules(){
        
        listPricingRules = new List<PricingRule__c>();
        
        PricingRule__c objPR = new PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=1, MinQuantity__c=1, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[0].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=0.00,Country__c='US');
        PricingRule__c objPR4 = new PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=20, MinQuantity__c=2, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[0].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=0.00,Country__c='US');
        PricingRule__c objPR2 = new PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=1, MinQuantity__c=1, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[0].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=0.00,Country__c='US');
        PricingRule__c objPR1 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=20, MinQuantity__c=2, Pricing_Type__c='Limit', Product__c=(listProduct != null?listProduct[0].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR3 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=14, MinQuantity__c=10, Pricing_Type__c='Limit', Product__c=(listProduct != null?listProduct[1].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR5 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=14, MinQuantity__c=1, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[2].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR6 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=14, MinQuantity__c=1, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[2].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR7 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=14, MinQuantity__c=1, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[9].Id:null), RuleType__c='Tier', Segment__c='Reseller', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR8 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=14, MinQuantity__c=1, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[0].Id:null), RuleType__c='Tier', Segment__c='Reseller', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR9 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=20, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[1].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR10 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[1].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
		PricingRule__c objPR11 = new  PricingRule__c(Billing_Frequency__c='Monthly', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[15].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
		PricingRule__c objPR12 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[15].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR18 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[18].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR19 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[19].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR20 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[20].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');
        PricingRule__c objPR21 = new  PricingRule__c(Billing_Frequency__c='Annual', MaxQuantity__c=10, MinQuantity__c=0, Pricing_Type__c='Price', Product__c=(listProduct != null?listProduct[21].Id:null), RuleType__c='Volume', Segment__c='Direct', UnitPrice__c=8000.000,Country__c='US');


        listPricingRules.add(objPR);
        listPricingRules.add(objPR1);
        listPricingRules.add(objPR2);
        listPricingRules.add(objPR3);
        listPricingRules.add(objPR4);
        listPricingRules.add(objPR5);
        listPricingRules.add(objPR6);
        listPricingRules.add(objPR7);
        listPricingRules.add(objPR8);
        listPricingRules.add(objPR9);
        listPricingRules.add(objPR10);
        listPricingRules.add(objPR11);
        listPricingRules.add(objPR12);
        listPricingRules.add(objPR18);
        listPricingRules.add(objPR19);
        listPricingRules.add(objPR20);
        listPricingRules.add(objPR21);
        
        insert listPricingRules;
        
        return listPricingRules;
    }*/
    /*
    public static List<Bundle_Feature__c> createBundleFeatures(){
        
        listBundleFeatures = new List<Bundle_Feature__c>();
        Bundle_Feature__c objB = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[0].Id:null), Feature_Product__c=(listProduct != null?listProduct[1].Id:null), Included__c=true, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB1 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[0].Id:null), Feature_Product__c=(listProduct != null?listProduct[1].Id:null), Included__c=true, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB2 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[0].Id:null), Feature_Product__c=(listProduct != null?listProduct[1].Id:null), Included__c=false, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB3 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[0].Id:null), Feature_Product__c=(listProduct != null?listProduct[1].Id:null), Included__c=false, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB4 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[0].Id:null), Feature_Product__c=(listProduct != null?listProduct[1].Id:null), Included__c=false, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB5 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[8].Id:null), Feature_Product__c=(listProduct != null?listProduct[2].Id:null), Included__c=false, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB18 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[8].Id:null), Feature_Product__c=(listProduct != null?listProduct[18].Id:null), Included__c=false, Is_Addon_Editable__c=false);
         Bundle_Feature__c objB19 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[8].Id:null), Feature_Product__c=(listProduct != null?listProduct[19].Id:null), Included__c=false, Is_Addon_Editable__c=false);
         Bundle_Feature__c objB20 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[8].Id:null), Feature_Product__c=(listProduct != null?listProduct[20].Id:null), Included__c=false, Is_Addon_Editable__c=false);
         Bundle_Feature__c objB21 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[8].Id:null), Feature_Product__c=(listProduct != null?listProduct[21].Id:null), Included__c=false, Is_Addon_Editable__c=false);
        Bundle_Feature__c objB22 = new Bundle_Feature__c(Bundle_Product__c=(listProduct != null?listProduct[8].Id:null), Feature_Product__c=(listProduct != null?listProduct[22].Id:null), Included__c=false, Is_Addon_Editable__c=false);
        listBundleFeatures.add(objB);
        listBundleFeatures.add(objB1);
        listBundleFeatures.add(objB2);
        listBundleFeatures.add(objB3);
        listBundleFeatures.add(objB4);
        listBundleFeatures.add(objB5);
         listBundleFeatures.add(objB18);
         listBundleFeatures.add(objB19);
         listBundleFeatures.add(objB20);
         listBundleFeatures.add(objB21);
        listBundleFeatures.add(objB22);
        
        
        
        insert listBundleFeatures;
        
        return listBundleFeatures;
    }
    */
    public static List<ApprovalProcessCoupons__c> createApprovalProcess(){
        
        listApprovalProcss = new List<ApprovalProcessCoupons__c>();
        ApprovalProcessCoupons__c objB = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='CFO',Max_Discount__c=100.00, Min_Discount__c=30.00, Name='Discount1', Pre_Signed__c=true, Type__c='Discount1',Min_Days__c =20,Max_Days__c =120);
        ApprovalProcessCoupons__c objB1 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO', Max_Discount__c=30.00, Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='Discount2');
        ApprovalProcessCoupons__c objB2 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO', Max_Discount__c=30.00, Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='Setup');
        ApprovalProcessCoupons__c objB3 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO', Max_Discount__c=30.00, Approver_Level4__c='CFO',Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='SpecialTerm');
        ApprovalProcessCoupons__c objB4 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='CFO', Max_Discount__c=30.00, Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='Pilot');
        ApprovalProcessCoupons__c objB5 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO', Max_Discount__c=30.00, Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='AutoRenew');
        ApprovalProcessCoupons__c objB6 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO', Max_Discount__c=30.00, Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='Future');
        ApprovalProcessCoupons__c objB7 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='CFO', Max_Discount__c=30.00, Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='Payment11',Payment_term_Approval__c='Net 45');
        ApprovalProcessCoupons__c objB8 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='CFO',Name='Discount2', Pre_Signed__c=true, Type__c='Payment5',Payment_term_Approval__c='Net 15',ACV__c=10000,Billing_Frequency__c='Annual');
        ApprovalProcessCoupons__c objB9 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='CFO',Name='RenewalTerm', Pre_Signed__c=true, Type__c='RenewalTerm');
        ApprovalProcessCoupons__c objB10 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='CFO',Name='PaymentProduct', Pre_Signed__c=true, Type__c='PaymentProduct');
        ApprovalProcessCoupons__c objB11 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO', Max_Discount__c=30.00, Approver_Level4__c='CFO',Min_Discount__c=0.00, Name='Discount2', Pre_Signed__c=true, Type__c='Benchmarking',Benchmarking_Qty__c=50);
        ApprovalProcessCoupons__c objB12 = new ApprovalProcessCoupons__c(Approver_Level1__c='1st level manager', Approver_Level2__c='2nd level manager', Approver_Level3__c='COO',Approver_Level4__c='VP',Name='IndustryApprovers', Pre_Signed__c=true, Type__c='IndustryApprovers');
        ApprovalProcessCoupons__c objUKAUDiscount = new ApprovalProcessCoupons__c(Approver_Level1__c='1st line manager', Approver_Level2__c='2nd line manager',Name='UKAU-Discount', Type__c='UKAU-Discount',Min_Discount__c = 20, Max_Discount__c = 100);
        ApprovalProcessCoupons__c objAUDiscount40 = new ApprovalProcessCoupons__c(Approver_Level3__c='AU MD Approval',Name='UKAU-Discount>=40', Type__c='UKAU-Discount>=40',Min_Discount__c = 40, Max_Discount__c = 100);
		ApprovalProcessCoupons__c objUKAUFreeMonthSetupFee = new ApprovalProcessCoupons__c(Approver_Level4__c='Legal Approval',Name='UKAU-FreeMonthSetupFee', Type__c='UKAU-FreeMonthSetupFee',Min_Discount__c = 100, Max_Discount__c = 100, Min_Days__c=30);
        ApprovalProcessCoupons__c objUKAUAutoRenew = new ApprovalProcessCoupons__c(Approver_Level4__c='Legal Approval',Name='UKAU-AutoRenew', Type__c='UKAU-AutoRenew');
        ApprovalProcessCoupons__c objUKAUInnovationFee = new ApprovalProcessCoupons__c(Approver_Level4__c='Legal Approval',Name='UKAU-InnovationFee', Type__c='UKAU-InnovationFee', Min_Discount__c = 0);
        ApprovalProcessCoupons__c objProdDiscount = new ApprovalProcessCoupons__c(Approver_Level4__c='CFO',Max_Discount__c=20, Min_Discount__c=30.00, Name='Discount1', Pre_Signed__c=true, Type__c='ProductDiscount',Min_Days__c =20,Max_Days__c =120);
        listApprovalProcss.add(objB);        
        listApprovalProcss.add(objB1);
        listApprovalProcss.add(objB2);
        listApprovalProcss.add(objB3);
        listApprovalProcss.add(objB4);
        listApprovalProcss.add(objB5);
        listApprovalProcss.add(objB6);
        listApprovalProcss.add(objB7);
        listApprovalProcss.add(objB8);
        listApprovalProcss.add(objB9);
        listApprovalProcss.add(objB10);
		listApprovalProcss.add(objB11);
        listApprovalProcss.add(objB12);
        listApprovalProcss.add(objUKAUDiscount);
        listApprovalProcss.add(objAUDiscount40);
        listApprovalProcss.add(objUKAUFreeMonthSetupFee);
        listApprovalProcss.add(objUKAUAutoRenew);
        listApprovalProcss.add(objUKAUInnovationFee);
        listApprovalProcss.add(objProdDiscount);
        insert listApprovalProcss;
        
        return listApprovalProcss;
    }
    
    public static void createAttachments(){
        
        Blob b = Blob.valueOf('Test Data');
        
        Attachment attachment = new Attachment();
        attachment.ParentId = listAccount != null?listAccount[0].Id:null;
        attachment.Name = 'Test Attachment for Parent';
        attachment.Body = b;
        
        insert(attachment);
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = listAccount != null?listAccount[0].Id:null;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
        
    }
    
 /*   public static ServiceContract createServiceContract(){
        
        List<ContractLineItem> lstcli=new List<ContractLineItem>();
        
        ServiceContract ctObj= new ServiceContract();
        ctObj.Name='In Test Class';
        ctObj.ContactId=listContact[0].Id;
        ctObj.accountId=listAccount[0].Id;
        ctObj.ApprovalStatus='Approved';
        ctObj.StartDate=Datetime.now().dateGMT();
        ctObj.EndDate=Datetime.now().dategmt().addMonths(12);
        ctObj.Term=12;
        ctObj.Pricebook2id=listPriceBook2[0].Id;
        ctObj.Ownerid=userinfo.getUserId();
        
        System.debug('Service Contract Id =='+listProduct.get(0).Id);

        ctObj.Plan_name__c=listProduct.get(0).Id;

        insert ctObj;
        
                trigger_ServiceContractHandler.isManualOppInserted=true;

        System.debug('Service Contract Id =='+ctObj.Id);
        
        ContractLineItem cli=new ContractLineItem();
        cli.Description='Creating the Contract Line items';
        cli.ServiceContractid=ctObj.id;
        cli.PricebookEntryId=listPriceBookEntry.get(0).id;
        cli.UnitPrice=200;
     //   cli.StartDate=Datetime.now().dateGMT();
     //   cli.EndDate=Datetime.now().dategmt().addMonths(12);
        cli.Quantity=2;
        lstcli.add(cli);
        
        ContractLineItem cli1=new ContractLineItem();
        cli1.Description='Creating the Contract Line items2';
        cli1.ServiceContractid=ctObj.id;
        cli1.PricebookEntryId=listPriceBookEntry.get(0).id;
        cli1.UnitPrice=100;
        cli1.Quantity=1;
       // cli1.StartDate=Datetime.now().dateGMT();
       // cli1.EndDate=Datetime.now().dategmt().addMonths(12);
        lstcli.add(cli1);
        insert lstcli;
        return ctObj;
    }  */
}