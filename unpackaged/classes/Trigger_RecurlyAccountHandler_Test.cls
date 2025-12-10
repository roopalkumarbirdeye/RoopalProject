@isTest

Public Class Trigger_RecurlyAccountHandler_Test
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
        
        Account objAccount = new Account();
        objAccount.Name = 'Test';
        objAccount.AccountNumber = '1234567890';
        insert objAccount;
        
   /*     Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '324242432';
        objContact.accountid=objAccount.id;
        objContact.Cancel_Survey_Disabled__c=false; */
        Contact objContact = UtilTestDataCreation.createConRecords(1, objAccount).get(0);
        insert objContact; 
          
        Case c = new Case();
        c.contactId = objContact.id;
        //c.Case_Comment__c = 'test';
        c.type='Support';
        c.Case_Reason_dependent__c='Cancellation';
        c.modules__c='Unresponsive'; 
        c.accountid=objAccount.id;   
        c.status='Closed Lost';  
        insert c;
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=objAccount.id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        insert recObj;      
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Due__c=100,recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=objAccount.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=recObj.id);
        insert rInv;
        
        recurly_v2__Recurly_Subscription__c rSub = new recurly_v2__Recurly_Subscription__c(recurly_v2__SubscriptionID__c='1234',recurly_v2__Account__c=objAccount.id,recurly_v2__Recurly_Account__c=recObj.id,recurly_v2__Expired_At__c=date.today());
        insert rSub;
        
    }
  static testMethod void testWithExistingRecurlyAccount(){
        
        recurly_v2__Recurly_Account__c recObj=[Select id,recurly_v2__Status__c,recurly_v2__Deleted_At__c FROM recurly_v2__Recurly_Account__c LIMIT 1];
        Test.startTest();       
        recObj.recurly_v2__Status__c= 'Inactive';
        update recObj;

        recObj.recurly_v2__Deleted_At__c=date.today();
        update recObj;
        
        Test.stopTest() ;
        
    }
    static testMethod void QueueableRecurlyTesting(){
        recurly_v2__Recurly_Invoice__c reInv = [SELECT Id,recurly_v2__Account__c FROM recurly_v2__Recurly_Invoice__c LIMIT 1];
        recurly_v2__Recurly_Account__c recObj=[Select id,recurly_v2__Subdomain_Name__c,recurly_v2__Status__c,recurly_v2__Account__c,recurly_v2__Deleted_At__c FROM recurly_v2__Recurly_Account__c LIMIT 1];
        Test.startTest();       
        
      /*nagaraju  QueueableRecurlyAccountHandler qhn=new QueueableRecurlyAccountHandler(new set<id>{recObj.id},new List<recurly_v2__Recurly_Account__c>{recObj},new set<id>{recObj.id});
        qhn.exception_List =new list<string>{'test 123','Log Inseted'};
        system.enqueuejob(new QueueableRecurlyAccountHandler(new set<id>{recObj.id},new List<recurly_v2__Recurly_Account__c>{recObj},new set<id>{recObj.id})); */
        Test.stopTest() ;
        
        
    }
    //nagaraju
     static testMethod void QueueableRecurlyTesting1(){
        recurly_v2__Recurly_Invoice__c reInv = [SELECT Id,recurly_v2__Account__c FROM recurly_v2__Recurly_Invoice__c LIMIT 1];
        recurly_v2__Recurly_Account__c recObj=[Select id,recurly_v2__Subdomain_Name__c,recurly_v2__Status__c,recurly_v2__Account__c,recurly_v2__Deleted_At__c FROM recurly_v2__Recurly_Account__c LIMIT 1];
        Test.startTest();       
       /* nagaraju QueueableRecurlyAccountHandler qhn1=new QueueableRecurlyAccountHandler(new set<id>{reInv.recurly_v2__Account__c},new List<recurly_v2__Recurly_Account__c>{recObj},new set<id>{recObj.id});
        qhn1.exception_List =new list<string>{'test 123','Log Inseted'};
        system.enqueuejob(new QueueableRecurlyAccountHandler(new set<id>{reInv.recurly_v2__Account__c},new List<recurly_v2__Recurly_Account__c>{recObj},new set<id>{recObj.id})); */
         Test.stopTest() ;
     }
    //nagaraju
    
    static testMethod void QueueableClosedLostTesting(){
        
        recurly_v2__Recurly_Account__c recObj=[Select id,recurly_v2__Subdomain_Name__c,recurly_v2__Account__c,recurly_v2__Status__c,recurly_v2__Deleted_At__c FROM recurly_v2__Recurly_Account__c LIMIT 1];
        Test.startTest();       
      /*nagaraju  QueueableClosedLostAccountClass qhn=new QueueableClosedLostAccountClass(new set<id>(),new set<id>{recObj.id});
        qhn.exception_List =new list<string>{'test 123','Log Inseted'};
        system.enqueuejob(new QueueableClosedLostAccountClass(null,new set<id>{recObj.id}));  nagaraju*/
        Test.stopTest() ;
        
        
    }
    
    @isTest
    static void testResetCloseLostAPIFlag(){
        List<recurly_v2__Recurly_Account__c> existingRecAccounts = new List<recurly_v2__Recurly_Account__c>();
        existingRecAccounts = [Select id, recurly_v2__Subdomain__c, recurly_v2__Status__c FROM recurly_v2__Recurly_Account__c  LIMIT 1];
        existingRecAccounts[0].recurly_v2__Status__c = 'Inactive';
        existingRecAccounts[0].Past_Due_Email_Sent_10Days__c = true;
        existingRecAccounts[0].Past_Due_Email_Sent_30Days__c = true;
        existingRecAccounts[0].Recurly_Past_Due_45_Days__c = true;
        existingRecAccounts[0].Suspension_Email_Sent_60_Days__c = true;
        existingRecAccounts[0].Cancellation_Case_Created_90_Days__c = true;
        existingRecAccounts[0].Suspension_Status__c = 'Processing Reactivation';
        existingRecAccounts[0].Process_Flag__c = true;
        existingRecAccounts[0].Call_CloseLost_Case_API__c = true;
        
        update existingRecAccounts;
        test.startTest();
        existingRecAccounts = [Select id, recurly_v2__Subdomain__c, recurly_v2__Status__c FROM recurly_v2__Recurly_Account__c LIMIT 1];
        existingRecAccounts[0].recurly_v2__Status__c = 'Active';
        update existingRecAccounts;
        test.stopTest();
        existingRecAccounts = [Select id, recurly_v2__Subdomain__c, recurly_v2__Status__c, Past_Due_Email_Sent_10Days__c, Past_Due_Email_Sent_30Days__c, Recurly_Past_Due_45_Days__c,
                               Suspension_Email_Sent_60_Days__c, Cancellation_Case_Created_90_Days__c, Process_Flag__c, Call_CloseLost_Case_API__c,
                               Suspension_Status__c FROM recurly_v2__Recurly_Account__c LIMIT 1];
        System.assertEquals(false, existingRecAccounts[0].Past_Due_Email_Sent_10Days__c);
        System.assertEquals(false, existingRecAccounts[0].Past_Due_Email_Sent_30Days__c);
        System.assertEquals(false, existingRecAccounts[0].Recurly_Past_Due_45_Days__c);
        System.assertEquals(false, existingRecAccounts[0].Suspension_Email_Sent_60_Days__c);
        System.assertEquals(false, existingRecAccounts[0].Cancellation_Case_Created_90_Days__c);
        System.assertEquals(false, existingRecAccounts[0].Process_Flag__c);
        System.assertEquals(false, existingRecAccounts[0].Call_CloseLost_Case_API__c);
        System.assertEquals(null, existingRecAccounts[0].Suspension_Status__c);
    }

    @isTest
    static void testRecurlyDeletedAccount(){
        List<recurly_v2__Recurly_Account__c> existingRecAccounts = new List<recurly_v2__Recurly_Account__c>();
        existingRecAccounts = [Select id, recurly_v2__Subdomain__c,recurly_v2__Account__c,recurly_v2__Deleted_At__c, recurly_v2__Status__c FROM recurly_v2__Recurly_Account__c  LIMIT 1];
        existingRecAccounts[0].recurly_v2__Deleted_At__c = System.now();
        update existingRecAccounts[0];
        Account acc = [SELECT Id,Recurly_Deleted_At__c FROM Account WHere Id =:existingRecAccounts[0].recurly_v2__Account__c];
        System.assertEquals(existingRecAccounts[0].recurly_v2__Deleted_At__c, acc.Recurly_Deleted_At__c);

    }
    
    
}