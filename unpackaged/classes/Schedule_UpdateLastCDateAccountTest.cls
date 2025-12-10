/*
@Name: Ritesh
@Change:New
@User Stroy : BIRDEYE-93915
@Created Date:- 06/30/2022
@Description :Test coverage for Schedule_UpdateLastContactDateAccount
*/
@isTest
public class Schedule_UpdateLastCDateAccountTest {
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
        listCustom.add(new Master_Config__c(Name='BatchSize_UpdateLastConDateAcc',FieldValue__c='200'));
        listCustom.add(new Master_Config__c(Name='ULCDTaskUpdateTaskFilterLogic',FilterLogic__c='AccountId != NULL AND Account.Type =\'Customer\' AND CreatedDate = YESTERDAY Order By CreatedDate'));
        listCustom.add(new Master_Config__c(Name='ULCDEmailUpdateEmailFilterLogic',FilterLogic__c='CreatedDate = YESTERDAY Order By CreatedDate'));
        insert listCustom;
        List<Account> testAccts = new List<Account>();
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
       	Account acc= new Account(name='test2',Type='Customer',Account_Status__c='Active',Industry='Advertising / Media / Agency',accountnumber='21132132',Engagement_Status__c='New',Segment__c='Channel');
        insert acc;
        
       	System.debug('Account Id'+acc.Id);
        testAccts.add(accObj);
        testAccts.add(accObj1); 
        insert testAccts;
        Task t = new Task(subject='Outbound:',whatid=acc.id, CallDurationInSeconds = 300,CallDisposition ='call');
        insert t;
        Datetime yesterday = Datetime.now().addDays(-1);
		Test.setCreatedDate(t.Id, yesterday);
                
        emailmessage em1 = new emailmessage(subject='Case Created #',RelatedToId=acc.id,htmlbody='test',Incoming=true,FromAddress='test@test.com');
        insert em1;   
		Test.setCreatedDate(em1.Id, yesterday);
    }
    @isTest
    public static void executeTest(){
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_UpdateLastContactDateAccount());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}