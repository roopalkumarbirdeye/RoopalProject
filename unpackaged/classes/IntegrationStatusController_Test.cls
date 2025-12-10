/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-61260
    @Change:New
    @Created Date:- 2nd feb 2020
    @Description :Test Class of Controller class for fetching child accounts List and show their status
    */
@isTest
public class IntegrationStatusController_Test {
    
    @isTest
    static void method1(){
        
           
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<API_Config__c> customconfig=new List<API_Config__c>();
        customconfig.add(new API_Config__c(Name='SubAccount_HealthStatus',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/subaccounthealthstatus',BirdEye_API_Key__c='',Type__c='SubAccount_HealthStatus'));
        insert customconfig;         
       
        Account testacc = new Account();
        testacc.Name='Test';
        testacc.AccountNumber='1234567890';
         insert testacc;
         Test.startTest();
          PageReference pageRef = Page.IntegrationStatusPage;
          Test.setCurrentPage(pageRef);
          System.debug('Opportunity id created test1: '+testacc.id);
          pageRef.getParameters().put('entprise_id','1234567890');
          pageRef.getParameters().put('feature','integration_facebook');
          pageRef.getParameters().put('displayName','Facebook+Integration+Status');
          Test.setMock(HttpCalloutMock.class, new MockIntegrationStatusResponse());
          ApexPages.StandardController sc = new ApexPages.StandardController(testacc);

          IntegrationStatusController controllerTest = new IntegrationStatusController(sc);
          //controllerTest.sendEmail();
         test.stopTest();
        
        
    }

}