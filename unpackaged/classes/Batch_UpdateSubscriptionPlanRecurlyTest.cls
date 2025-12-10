@isTest
public class Batch_UpdateSubscriptionPlanRecurlyTest {
  @testSetup
    static void setupdata(){
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        Sub_Industry__c SI3 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Contract Law', Industry__c = 'Legal' );
      
        Sub_Industry__c SI4 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Banking', Industry__c = 'Finance' );
        Sub_Industry__c SI5 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Loan', Industry__c = 'Finance' );
        Sub_Industry__c SI6 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Broker', Industry__c = 'Finance' );
        SIList.add(SI1);
        SIList.add(SI2);
        SIList.add(SI3);
        SIList.add(SI4);
        SIList.add(SI5);
        SIList.add(SI6);
        insert SIList;
        
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
         List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
   
        
        Id customerId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
     
        
        Account objAccount = new Account( Actual_Locations__c=2,Segment__c='Small Business',
            segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,
            engagement_status__c='New',account_status__c='Active',Name='Test Account3', 
            Onboard_Implemented_O__c=System.today().addDays(-5), of_Active_Child_Recurly_Accounts__c = 5,
            Type = 'Customer',
            of_Active_Recurly_Accounts__c = 0 , Birdeye_entity__c='Birdeye AU');
        
         objAccount.RecordTypeId = customerId;
        insert objAccount;       
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
            
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=objAccount.id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        recObj.recurly_v2__Deleted_At__c=system.now();
        recObj.recurly_v2__Status__c='Active';
        insert recObj;      
        

        List<recurly_v2__Recurly_Subscription__c> listSubs = new List<recurly_v2__Recurly_Subscription__c>();
        recurly_v2__Recurly_Subscription__c rSub = new recurly_v2__Recurly_Subscription__c(recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='3456',recurly_v2__Quantity__c=1,recurly_v2__Account__c=objAccount.id,recurly_v2__Recurly_Account__c=recObj.id,recurly_v2__Subscription_Status__c ='Active');
        recurly_v2__Recurly_Subscription__c rSub1 = new recurly_v2__Recurly_Subscription__c(recurly_v2__Expired_At__c=system.today().addDays(-1),recurly_v2__Current_Period_Started_At__c=DateTime.Now(),recurly_v2__Current_Period_Ends_At__c=DateTime.Now().AddDays(5),recurly_v2__SubscriptionID__c='1234',recurly_v2__Quantity__c=1,recurly_v2__Account__c=objAccount.id,recurly_v2__Recurly_Account__c=recObj.id,recurly_v2__Subscription_Status__c='Active');
        listSubs.add(rSub);
        listSubs.add(rSub1);
        insert listSubs;
       
        
    } 
       @isTest
    static void TestSomething() { 
        List<Account> acctParent = [SELECT id,billing_type__c,of_Active_Child_Recurly_Accounts__c,of_Active_Recurly_Accounts__c,Subscription_Expiration_Date__c from Account ];
        system.debug('acctParent --> '+acctParent);
      
    //    List<Account> accList = [SELECT id,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Account_Ultimate__c,Next_Invoice_On__c,Auto_Renew__c,ParentId from Account ];
        Database.executeBatch(new Batch_UpdateSubscriptionPlanRecurly ());
    }
     @isTest
    static void testScheduledJob() {
        // Instantiate the scheduled job class
        Batch_UpdateSubscriptionPlanRecurly scheduledJob = new Batch_UpdateSubscriptionPlanRecurly();

        // Ensure the scheduled job is enqueued
        Test.startTest();
        String jobId = System.schedule('TestJob', '0 0 0 * * ?', scheduledJob);
        Test.stopTest();

        // Query the CronTrigger object to verify the job has been scheduled
        CronTrigger cronTrigger = [SELECT Id, CronExpression, NextFireTime FROM CronTrigger WHERE Id = :jobId LIMIT 1];
        System.assertNotEquals(null, cronTrigger);

        // If you need to test the batch logic, you can add assertions or perform additional tests here
        // For example, you can create test data, run the batch job, and assert the results
    }
}