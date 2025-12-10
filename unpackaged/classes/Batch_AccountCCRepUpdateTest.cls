@isTest
private class Batch_AccountCCRepUpdateTest {
    
    @testSetup static void setup() {
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
            customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
            customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
            customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
            customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
            customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
            customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
            customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
      	
        List<CRM_Detail__c>lstCRMToInsert=new List<CRM_Detail__c>();
        lstCRMToInsert.add(new CRM_Detail__c(name='ABELDent'));
        lstCRMToInsert.add(new CRM_Detail__c(name='other'));
        insert lstCRMToInsert;
        
        //AccountTriggerHandler.dontSkipCopyOnBatch = false;
        Account acc = new Account(name='Test', Type='Prospect', CRM_Detail__c = lstCRMToInsert.get(0).Id, Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),CC_Rep__c=userinfo.getuserid());
        insert acc;
        
        Account acc1 = new Account(name='Test',ParentId=acc.Id, Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',Industry='Legal',CRM_Version__c='V10.x and above',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Business_Type__c='Single Location',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        insert acc1;
    }
    
  	@isTest static void executeBatch(){           
		Test.startTest();
			Batch_AccountCCRepUpdate accountCCRepUpdate = new Batch_AccountCCRepUpdate();
			Database.executeBatch(accountCCRepUpdate);
		Test.stopTest();
    }
    
   @isTest static void executeTest(){
        
        Test.startTest();
            String CRON_EXP = '0 0 0 15 3 ? *';
            String jobId = System.schedule('New',  CRON_EXP, new Batch_AccountCCRepUpdateSchedule());
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
            System.assertEquals(CRON_EXP, ct.CronExpression);
            System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}