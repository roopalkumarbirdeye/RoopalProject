/*
    @Name:Om Shankar
    @Change:New
    @Created Date:- 05 August 2020 
    @modified by 
    @Description :Test class for LtngHealthStatusController and Visualforce Page
*/


    @isTest
    Public Class LtngHealthStatusControllerTest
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
            
            List<API_Config__c> lstApiConfig=new List<API_Config__c>();
            lstApiConfig.add(new API_Config__c(name='AccountHealthStatus',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/accounthealthstatus/{enterprise_id}?enterpriseNumber={enterpriseNumber}&api_key={apiKey}',BirdEye_API_Key__c='',Type__c='AccountHealthStatus'));
            lstApiConfig.add(new API_Config__c(name='DownloadHealthScore',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/download/accounthealthreport/{enterprise_id}?enterpriseNumber={enterpriseNumber}&api_key={apiKey}',BirdEye_API_Key__c='',Type__c='DownloadHealthScore'));
            insert lstApiConfig;
            
            Account acc = new Account(name='Test',Business_Type__c='Single Location',accountnumber='12345678901',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
            Insert acc;
            
            
        }
        
        
        public static  testmethod void HealthStatusTest(){
             
            Account acc =[Select Id,Name,AccountNumber FROM ACCOUNT LIMIT 1];
            Test.setMock(HttpCalloutMock.class, new MockHttpAccountHealthStatus());
            Test.startTest();
            
            LtngHealthStatusController.HealthStatusDetails(acc.AccountNumber,'1234500001');
            
            Test.stopTest();
        
        }
        
        public static  testmethod void accountDetailsTest(){
             
            Account acc =[Select Id,Name,AccountNumber FROM ACCOUNT LIMIT 1];           
            Test.startTest();
            
            LtngHealthStatusController.accountDetails(acc.AccountNumber);
            
            Test.stopTest();
        
        }
        
        public static  testmethod void HealthStatusWrapperTest(){
           LtngHealthStatusController.HealthStatusWrapper wrap= new LtngHealthStatusController.HealthStatusWrapper();
            wrap.name='Cerritos CA';  
            wrap.businessNumber='150088776180458'; 
            wrap.healthScore='0%'; 
            wrap.facebookIntegrated='No'; 
            wrap.landlineTextingEnabled='Not Eligible'; 
            wrap.addingContact='No'; 
            wrap.reviewWidget='No'; 
            wrap.crmIntegrated='Not Eligible'; 
            wrap.googleIncluded='No'; 
            wrap.generateReview='No'; 
            wrap.reviewResponse='No'; 
            wrap.listingFixed='No'; 
            wrap.webchatInstalled='No'; 
            wrap.webchatReceived='No'; 
            wrap.webchatReply='No'; 
            wrap.surveyRunning='Not Eligible'; 
            wrap.surveyResponse='Not Eligible'; 
            wrap.insightsCreated='Not Eligible'; 
            wrap.benchmarkingAdded='Not Eligible'; 
            wrap.receptionistEnabled='No'; 
            wrap.referralsReceived='Not Eligible';   
            wrap.subResellerName='Not Eligible'; 
            wrap.enterpriseName='Not Eligible'; 
            wrap.tenPlusBookingReceived='No'; 
            wrap.fiftyPlusRemindersSent='Not Eligible';             
            wrap.onePlusGooglePost='Not Eligible'; 
            wrap.onePlusInstagramPost='Not Eligible'; 
            wrap.onePlusFacebookPost='Not Eligible'; 
            wrap.x_platformAccountType='No'; 
            wrap.generateOnePlusReview='Not Eligible'; 
        }
        public static  testmethod void DownloadUrlTest(){
            Account acc =[Select Id,Name,AccountNumber FROM ACCOUNT LIMIT 1];
            Test.startTest();
            string dwonloadstr=LtngHealthStatusController.fetchDownloadDetails(acc.AccountNumber,'1234500001');
            system.debug(dwonloadstr);
            Test.stopTest();
        }
       
    }