@isTest(seeAllData = false)
private class ClosedLostAccountTriggerHandlerTest{
    @testsetup
    static void setup(){
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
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
        
  //      Test.setMock(HttpCalloutMock.class, new MockHttpResponseUsageVf ());
        Close_Recurly_Account__c conFortest= new Close_Recurly_Account__c();
        conFortest.name='closedlost';
        conFortest.Recurly_API_URL__c='https://api.birdeye.com/resources/v1/business/AccountNumBatch/closedlost';
        insert conFortest;
        
    }
    
    @isTest
    static void testSingleAccount(){
        
        Account objAccount = new Account();
        objAccount.Name = 'Test';
        objAccount.AccountNumber = '1234567890';
        objAccount.Website = 'https://birde1.com/';
        objAccount.Account_Status__c = 'Active';
        insert objAccount;
        
        
        recurly_v2__Subdomain_Names__c subobj =new recurly_v2__Subdomain_Names__c();
        subobj.Name ='Test Subdomain';
        insert subobj;
        
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Account__c=objAccount.Id;
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Subdomain_Name__c=subobj.id;
        insert recObj;
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseUsageVf ());
        Test.startTest();
        recObj.recurly_v2__Status__c= 'Inactive';
        update recObj;
        
       
        ClosedLostAccountScheduled closedAcc = new ClosedLostAccountScheduled();
        String sch = '0 0 23 * * ?';
        system.schedule('Test Closed Lost Account Check', sch, closedAcc);
        Test.StopTest(); 
    }
    
    @isTest
    static void testForLocationLevel(){
        
        
        Account objAccount = new Account();
        objAccount.Name = 'Test';
        objAccount.AccountNumber = '1234567890';
        objAccount.Website = 'https://birde1.com/';
        objAccount.Account_Status__c = 'Active';
        insert objAccount;
        
        Account child = new Account();
        child.Name = 'Child 1';
        child.AccountNumber = '1234567678';
        child.Website = 'https://birde1.com/';
        child.Account_Status__c = 'Active';
        child.ParentId = objAccount.Id;
        insert child;
        
        
        recurly_v2__Subdomain_Names__c subobj =new recurly_v2__Subdomain_Names__c();
        subobj.Name ='Test Subdomain';
        insert subobj;
        
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Account__c=child.Id;
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Subdomain_Name__c=subobj.id;
        
        insert recObj;
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseUsageVf ());
        Test.startTest();
        recObj.recurly_v2__Status__c= 'Inactive';
        update recObj;
        
        
        ClosedLostAccountScheduled closedAcc = new ClosedLostAccountScheduled();
        String sch = '0 0 23 * * ?';
        system.schedule('Test Closed Lost Account Check', sch, closedAcc);
        Test.StopTest(); 
    }
}