@isTest
public class Schedule_BEConnectorCaseResolvedTest {
    
    //Below is a method with @testsetup annotation, the name can be anything like setup(), oneTimeData(), etc.
    @testSetup static void setup() {
        
        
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
        listCustom.add(new Master_Config__c(Name='BECaseResolvedA',FieldName__c='isclosed',FieldOperator__c='=',FieldType__c='boolean',FieldValue__c='false'));
        listCustom.add(new Master_Config__c(Name='BECaseResolvedB',FieldName__c='Type',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Support'));
        listCustom.add(new Master_Config__c(Name='BECaseResolvedC',FieldName__c='Status',FieldOperator__c='!=',FieldType__c='string',FieldValue__c='Resolved'));
        listCustom.add(new Master_Config__c(Name='BECaseResolvedSubQueryFilterLogic',FilterLogic__c='BECaseResolvedA AND BECaseResolvedB AND BECaseResolvedC'));
        insert listCustom;
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        insert SI1;
        // Create common test accounts
        List<Account> testAccts = new List<Account>();
        for(Integer i=0;i<10;i++) {
            testAccts.add(new Account(Name = 'TestAcct'+i, Account_Status__c='Active', Integration_Status__c = 'Opted Out', Sub_Industry1__c=SI1.id,industry='Legal'));
        }
        insert testAccts;
        
        List<Integration_Detail__c > listIntegration = new List<Integration_Detail__c >();
        for(Account objAcc : testAccts){
            Integration_Detail__c objInteg = new Integration_Detail__c();
            objInteg.Account__c = objAcc.Id;
            objInteg.Name = 'Intergation';
            objInteg.Authorized__c = 'NA';
            objInteg.Integration_Type__c = 'BirdEye - BE Connector';
            objInteg.lastLoadDate__c = System.now();
            objInteg.Status__c = 'Inactive';
            listIntegration.add(objInteg);
        }
        listIntegration[3].Authorized__c = 'No';
        listIntegration[1].Authorized__c = 'NA';
        listIntegration[2].Authorized__c = 'Yes';
        insert listIntegration;
        
        List<Trigger_Detail__c> listTrigDetails = new List<Trigger_Detail__c>();
        for(Integration_Detail__c objInt : listIntegration){
            Trigger_Detail__c objTrig = new Trigger_Detail__c();
            objTrig.Integration_Detail__c = objInt.Id;
            objTrig.Last_Load_Date_Time__c = datetime.now().dategmt().adddays(-9);
            objTrig.Exception_Start_Date_Time__c = datetime.now().dategmt().adddays(-9);
            objTrig.Trigger_Status__c = 'Inactive';
            objTrig.Trigger_Type__c = 'Pull';
            listTrigDetails.add(objTrig);
        }
        listTrigDetails[0].Trigger_Type__c = 'Pull';
        listTrigDetails[1].Trigger_Type__c = 'Push';
        
        insert listTrigDetails;
        
        for(Trigger_Detail__c objDetail : listTrigDetails){
            
        }
        
        Case c = new Case();
        c.type='support';
        c.Case_Reason_dependent__c='Question';
        c.modules__c='Aggregation';
        c.subject='Case Created #';       
        c.accountid=testAccts[0].id; 
        c.origin='Email';
        c.status = 'New';
        c.Trigger_Detail__c = listTrigDetails[0].Id;
        c.Integration_Detail__c = listIntegration[0].Id;
        insert c;
        
        Case newCase = new Case();
        newCase.type='support';
        newCase.Case_Reason_dependent__c='Question';
        newCase.modules__c='Aggregation';
        newCase.subject='Case Created #';       
        newCase.accountid=testAccts[0].id; 
        newCase.origin='Email';
        newCase.status = 'New';
        newCase.Trigger_Detail__c = listTrigDetails[1].Id;
        newCase.Integration_Detail__c = listIntegration[1].Id;
        insert newCase;
    }
    static testMethod void executeTest(){
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_BEConnectorCaseResolved());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}