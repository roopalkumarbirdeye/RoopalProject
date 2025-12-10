@isTest
private class CustomerWelcomeEmailClassTest {
    @testSetup
    static void setupdata(){
        //List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(name='CustomerSignupAPI',API_URL__c='http://demo13.birdeye.com:8080/resources/v1/business/restore/{account-number}?skipClosedCheck=true',BirdEye_API_Key__c='',Type__c='CustomerSignupAPI'));
        insert lstApiConfig;
    }
    static testMethod void addUserWithSuccess() {
        
        Account accObj = new Account(Segment__c='Small Business',AccountNumber ='1234567890', account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c='Implementation POC';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        insert objContact;*/
        test.starttest();
        Test.setMock(HttpCalloutMock.class, new CustomerWelcomeEmailClassMock(200));
        CustomerWelcomeEmailClass.createUser(new Set<Id>{accObj.Id});
        test.stoptest();
    }
    static testMethod void addUserWithFail() {
        
        Account accObj = new Account(Segment__c='Small Business',AccountNumber ='1234567890', account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c='Implementation POC';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        insert objContact;*/
        test.starttest();
        Test.setMock(HttpCalloutMock.class, new CustomerWelcomeEmailClassMock(400));
        CustomerWelcomeEmailClass.createUser(new Set<Id>{accObj.Id});
        test.stoptest();
    }
    
    static testMethod void createUserOnContact() {
        
        Account accObj = new Account(Segment__c='Small Business',AccountNumber ='1234567890', account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c='Implementation POC';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        insert objContact;*/
        test.starttest();
        PageReference myVfPage = Page.CustomerWelcomeEmail;
        Test.setCurrentPage(myVfPage);
        ApexPages.currentPage().getParameters().put('id',objContact.Id);
        Test.setMock(HttpCalloutMock.class, new CustomerWelcomeEmailClassMock(200));
        CustomerWelcomeEmailClass.createUserOnContact();
        test.stoptest();
    }
    
    static testMethod void createUserOnContactPasswordExist() {
        
        Account accObj = new Account(Segment__c='Small Business',AccountNumber ='1234567890', account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj; 
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c='Implementation POC';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        objContact.Birdeye_Password__c='Test@1234';
        insert objContact;*/
        test.starttest();
        PageReference myVfPage = Page.CustomerWelcomeEmail;
        Test.setCurrentPage(myVfPage);
        ApexPages.currentPage().getParameters().put('id',objContact.Id);
        Test.setMock(HttpCalloutMock.class, new CustomerWelcomeEmailClassMock(200));
        CustomerWelcomeEmailClass.createUserOnContact();
        test.stoptest();
    }
    
    static testMethod void createUserOnContactOnError() {
        
        Account accObj = new Account(Segment__c='Small Business',AccountNumber ='1234567890', account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj; 
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c='Implementation POC';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        insert objContact;*/
        test.starttest();
        PageReference myVfPage = Page.CustomerWelcomeEmail;
        Test.setCurrentPage(myVfPage);
        ApexPages.currentPage().getParameters().put('id',objContact.Id);
        Test.setMock(HttpCalloutMock.class, new CustomerWelcomeEmailClassMock(400));
        CustomerWelcomeEmailClass.createUserOnContact();
        test.stoptest();
    }
    
}