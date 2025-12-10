@isTest

Public Class Trigger_RecurlySubscriptionHandler_Test
{
    
    @testsetup
    Public static Void testsetup()
    {
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        
        Account objAccount = new Account(segment__c='Small Business',name='test',accountnumber='1234567890');
        insert objAccount;
        
            
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=objAccount.id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        recObj.recurly_v2__Deleted_At__c=system.now();
        insert recObj;      
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Due__c=100,recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=objAccount.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=recObj.id);
        insert rInv;
        
        List<recurly_v2__Recurly_Subscription__c> listSubs = new List<recurly_v2__Recurly_Subscription__c>();
        recurly_v2__Recurly_Subscription__c rSub = new recurly_v2__Recurly_Subscription__c(recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='3456',recurly_v2__Quantity__c=1,recurly_v2__Account__c=objAccount.id,recurly_v2__Recurly_Account__c=recObj.id, recurly_v2__Current_Term_Started_At__c = Datetime.now(), recurly_v2__Current_Term_Ends_At__c = Datetime.now());
        recurly_v2__Recurly_Subscription__c rSub1 = new recurly_v2__Recurly_Subscription__c(recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='1234',recurly_v2__Quantity__c=1,recurly_v2__Account__c=objAccount.id,recurly_v2__Recurly_Account__c=recObj.id, recurly_v2__Current_Term_Started_At__c = Datetime.now(), recurly_v2__Current_Term_Ends_At__c = Datetime.now());
        listSubs.add(rSub);
        listSubs.add(rSub1);
        insert listSubs;
        
    }
    static testMethod void testWithExistingRecurlyAccount(){
        
        recurly_v2__Recurly_Subscription__c rSub=[Select id,recurly_v2__Quantity__c,recurly_v2__Current_Period_Started_At__c, recurly_v2__Current_Period_Ends_At__c FROM recurly_v2__Recurly_Subscription__c LIMIT 1];
        Test.startTest();
        rSub.recurly_v2__Expired_At__c=date.today();
         
            update rSub;
         Test.stopTest() ;
        
    }   
    static testMethod void testWithRecurlySubscription(){
        
        recurly_v2__Recurly_Subscription__c rSub=[Select id,recurly_v2__Quantity__c,recurly_v2__Current_Period_Started_At__c, recurly_v2__Current_Period_Ends_At__c FROM recurly_v2__Recurly_Subscription__c LIMIT 1];
        Test.startTest();
        rSub.recurly_v2__Expired_At__c=date.today();
            rSub.recurly_v2__Quantity__c=3;
            rSub.recurly_v2__Current_Period_Started_At__c=DateTime.Now().AddDays(15);
            rSub.recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(25);
            update rSub;
         Test.stopTest() ;
        
        Account objAccount=[Select id FROM Account LIMIT 1];
        //Case tempCase=[Select id,casenumber,subject,AccountId from Case where AccountId=:objAccount.id LIMIT 10];
        //System.assertEquals(tempCase.AccountId,objAccount.id);
        
        
    }
     static testMethod void QueueableRecurlySubscriptionTesting(){
      
         Account objAccount=[Select id FROM Account LIMIT 1];//nagaraju
        recurly_v2__Recurly_Subscription__c rSub=[Select id,recurly_v2__Account__c,recurly_v2__Quantity__c,recurly_v2__Current_Period_Started_At__c, recurly_v2__Current_Period_Ends_At__c FROM recurly_v2__Recurly_Subscription__c LIMIT 1];
        Test.startTest();       
       // system.enqueuejob(new Queueable_RecurlySubscriptionUpsellCase(new set<id>{objAccount.id}));//nagaraju
         
        Test.stopTest() ;
        
        
    }
    
    static testMethod void QueueableRecurlySubsHTesting(){
        List<recurly_v2__Recurly_Subscription__c> listrSub=[Select id,recurly_v2__Expired_At__c,recurly_v2__Account__c,recurly_v2__Quantity__c,recurly_v2__Current_Period_Started_At__c, recurly_v2__Current_Period_Ends_At__c FROM recurly_v2__Recurly_Subscription__c LIMIT 1];
        Account  accObj=[Select id,Name FROM Account LIMIT 1];
        Test.startTest();  
        /* nagaraju Queueable_RecurlySubscriptionHandler hand =new Queueable_RecurlySubscriptionHandler(new set<id>{accObj.id},listrSub);     
        system.enqueuejob(new Queueable_RecurlySubscriptionHandler(new set<id>{accObj.id},listrSub));
         */
        Test.stopTest() ;
        
        
    }
    static testMethod void ExceptionTesting(){
        List<recurly_v2__Recurly_Subscription__c> listrSub=[Select id,recurly_v2__Account__c,recurly_v2__Quantity__c,recurly_v2__Current_Period_Started_At__c, recurly_v2__Current_Period_Ends_At__c FROM recurly_v2__Recurly_Subscription__c LIMIT 1];
        Account  accObj=[Select id,Name FROM Account LIMIT 1];
        Test.startTest();  
     //  nagaraju  Queueable_RecurlySubscriptionHandler hand =new Queueable_RecurlySubscriptionHandler(new set<id>{accObj.id},listrSub);     
     //  nagaraju system.enqueuejob(new Queueable_RecurlySubscriptionHandler(new set<id>{accObj.id},listrSub));
         
        Test.stopTest() ;
        
        
    }
    @isTest
    static void testUpdateExpiredatAccount(){
        List<Account> accs = [Select Id, Name , Subscription_Expiration_Date__c from Account LIMIT 1];
        accs[0].Subscription_Expiration_Date__c= System.today().addDays(-10);
        update accs;
        List<recurly_v2__Recurly_Subscription__c> listSubs = new List<recurly_v2__Recurly_Subscription__c>();
        listSubs=[Select id,recurly_v2__Quantity__c,recurly_v2__Current_Period_Started_At__c, recurly_v2__Current_Period_Ends_At__c FROM recurly_v2__Recurly_Subscription__c LIMIT 2];
        Test.startTest();
        listSubs[0].recurly_v2__Expired_At__c=date.today();
        listSubs[1].recurly_v2__Expired_At__c=date.today();
        update listSubs;
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testUpdateContractDateOnAccount(){
        
        List<recurly_v2__Subdomain_Names__c> subDomains = new List<recurly_v2__Subdomain_Names__c>();
        subDomains = [Select Id from recurly_v2__Subdomain_Names__c];
        
        List<Account> listAccounts = new List<Account>();
        
        
        Account parentAccount = new Account(segment__c='Enterprise',name='Parent Acc',accountnumber='1234567845');
        listAccounts.add(parentAccount);
        
        Account childAccount = new Account(segment__c='Small Business',name='Child Acc',accountnumber='1234567851');
        listAccounts.add(childAccount);
        insert listAccounts;
        
        listAccounts[1].ParentId = listAccounts[0].Id;
        update listAccounts[1]; 
        
        
        recurly_v2.PostInstallScript.scheduleSync();
        List<recurly_v2__Recurly_Account__c> recAccounts = new List<recurly_v2__Recurly_Account__c>();
        
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567891';
        recObj.recurly_v2__Account__c=listAccounts[0].id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain1';
        recObj.recurly_v2__Subdomain_Name__c=subDomains[0].id;
        recObj.recurly_v2__Deleted_At__c=system.now();
        recObj.recurly_v2__Status__c = 'Active';
        recAccounts.add(recObj);   
        
        recurly_v2__Recurly_Account__c recObj1 = new recurly_v2__Recurly_Account__c();
        recObj1.recurly_v2__Code__c = '1234567845';
        recObj1.recurly_v2__Account__c=listAccounts[1].id;
        recObj1.recurly_v2__Subdomain__c='Test Subdomain2';
        recObj1.recurly_v2__Subdomain_Name__c=subDomains[0].id;
        recObj1.recurly_v2__Deleted_At__c=system.now();
        recObj1.recurly_v2__Status__c = 'Active';
        recAccounts.add(recObj1);  
        
        insert recAccounts;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Due__c=100,recurly_v2__InvoiceID__c='12343',recurly_v2__Account__c=listAccounts[0].id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=recAccounts[0].id);
        insert rInv;
        
        recurly_v2__Recurly_Invoice__c rInv1 = new recurly_v2__Recurly_Invoice__c(recurly_v2__Due__c=100,recurly_v2__InvoiceID__c='12356',recurly_v2__Account__c=listAccounts[1].id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=recAccounts[1].id);
        insert rInv1;
        
        List<recurly_v2__Recurly_Subscription__c> listSubs = new List<recurly_v2__Recurly_Subscription__c>();
        recurly_v2__Recurly_Subscription__c rSub = new recurly_v2__Recurly_Subscription__c(recurly_v2__Subscription_Currency__c = 'GBP', recurly_v2__Subscription_Status__c = 'Active',recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='3446',recurly_v2__Quantity__c=1,recurly_v2__Account__c=listAccounts[0].id,recurly_v2__Recurly_Account__c=recAccounts[0].id, recurly_v2__Current_Term_Started_At__c = Datetime.now(), recurly_v2__Current_Term_Ends_At__c = Datetime.now());
        recurly_v2__Recurly_Subscription__c rSub1 = new recurly_v2__Recurly_Subscription__c(recurly_v2__Subscription_Currency__c = 'GBP',recurly_v2__Subscription_Status__c = 'Active',recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='1134',recurly_v2__Quantity__c=1,recurly_v2__Account__c=listAccounts[0].id,recurly_v2__Recurly_Account__c=recAccounts[0].id, recurly_v2__Current_Term_Started_At__c = Datetime.now(), recurly_v2__Current_Term_Ends_At__c = Datetime.now());
        listSubs.add(rSub);
        listSubs.add(rSub1);
        insert listSubs;
        
        List<recurly_v2__Recurly_Subscription__c> listSubs1 = new List<recurly_v2__Recurly_Subscription__c>();
        recurly_v2__Recurly_Subscription__c rSub2 = new recurly_v2__Recurly_Subscription__c(recurly_v2__Subscription_Currency__c = 'GBP',recurly_v2__Subscription_Status__c = 'Active',recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='2312',recurly_v2__Quantity__c=1,recurly_v2__Account__c=listAccounts[1].id,recurly_v2__Recurly_Account__c=recAccounts[1].id, recurly_v2__Current_Term_Started_At__c = Datetime.now(), recurly_v2__Current_Term_Ends_At__c = Datetime.now());
        recurly_v2__Recurly_Subscription__c rSub3 = new recurly_v2__Recurly_Subscription__c(recurly_v2__Subscription_Currency__c = 'GBP',recurly_v2__Subscription_Status__c = 'Active',recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='2341',recurly_v2__Quantity__c=1,recurly_v2__Account__c=listAccounts[1].id,recurly_v2__Recurly_Account__c=recAccounts[1].id, recurly_v2__Current_Term_Started_At__c = Datetime.now(), recurly_v2__Current_Term_Ends_At__c = Datetime.now());
        listSubs1.add(rSub2);
        listSubs1.add(rSub3);
        insert listSubs1;
        
        List<Date> dates = new List<Date>();
        dates.add(System.today());
        dates.add(System.today().addDays(2));
        
        Trigger_RecurlySubscriptionHandler.getOldestDate(dates);
        Trigger_RecurlySubscriptionHandler.getLatestDate(dates);
    }

}