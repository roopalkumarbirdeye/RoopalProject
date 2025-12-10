/*
@Name: Ritesh
@Change:New
@User Stroy : BIRDEYE-106339
@Created Date:- 12/12/2022
@Description :Test coverage for Schedule_AddResellerBillingForAccount
*/
@isTest
public class Schedule_AddResellerForAccTest {
    @testSetup 
    static void setup() {
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Master_Config__c> listCustom = new List<Master_Config__c>();
        listCustom.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        listCustom.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        listCustom.add(new Master_Config__c(Name='BatchSize_ResellerBillingForAccount',FieldValue__c='200'));
        listCustom.add(new Master_Config__c(Name='RBAccountQueryFilterLogic',FilterLogic__c='ParentId = NULL AND Type =\'Customer\' AND Segment__c = \'Channel\' AND Account_Status__c =\'Active\' Order By CreatedDate DESC'));
        insert listCustom;
        Account acc= new Account(name='test2',Type='Customer',Account_Status__c='Active',Industry='Advertising / Media / Agency',accountnumber='21132132',Engagement_Status__c='New',Segment__c='Channel');
        insert acc;
       	System.debug('Account Id'+acc.Id);
    }
    @isTest
    public static void executeTest(){
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_AddResellerBillingForAccount());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
    @isTest
    public static void testAccWithResellerBilling(){
        Account acc= new Account(name='test2',Type='Customer',Account_Status__c='Active',Industry='Advertising / Media / Agency',accountnumber='21132135',Engagement_Status__c='New',Segment__c='Channel');
        insert acc;
        Reseller_Billing__c resBill = new Reseller_Billing__c();
        resBill.Account__c = acc.Id;
        resBill.Active__c = true;
        insert resBill;
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_AddResellerBillingForAccount());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}