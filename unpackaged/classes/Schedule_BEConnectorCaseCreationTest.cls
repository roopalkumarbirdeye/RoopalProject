@isTest
public class Schedule_BEConnectorCaseCreationTest {
    
    //Below is a method with @testsetup annotation, the name can be anything like setup(), oneTimeData(), etc.
    @testSetup static void setup() {
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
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
        
        
        List<Integration_Failure_Module_Mapping__c> caseDesct=new List<Integration_Failure_Module_Mapping__c>();
        caseDesct.add(new Integration_Failure_Module_Mapping__c(Name='BirdEye Windows Connector',module__c='BE Connector'));
        caseDesct.add(new Integration_Failure_Module_Mapping__c(Name='Zapier',module__c='Zapier'));
        insert caseDesct;
        
        
        List<Master_Config__c> listCustom = new List<Master_Config__c>();
        
        listCustom.add(new Master_Config__c(Name='BECaseA',FieldName__c='isclosed',FieldOperator__c='=',FieldType__c='boolean',FieldValue__c='false'));
        listCustom.add(new Master_Config__c(Name='BECaseB',FieldName__c='Type',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Support'));
        listCustom.add(new Master_Config__c(Name='BECaseSubQueryFilterLogic',FilterLogic__c='BECaseA AND BECaseB'));
        listCustom.add(new Master_Config__c(Name='BECaseOuterA',FieldName__c='Trigger_Status__c',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Active'));
        listCustom.add(new Master_Config__c(Name='BECaseOuterB',FieldName__c='Integration_Detail__r.Status__c',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Active'));
        listCustom.add(new Master_Config__c(Name='BECaseOuterC',FieldName__c='Integration_Detail__r.Account__r.Account_Status__c',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Active'));
        listCustom.add(new Master_Config__c(Name='BECaseOuterD',QueryText__c='  (Integration_Detail__r.Case_Creation_Resume_Date__c=NULL OR Integration_Detail__r.Case_Creation_Resume_Date__c <=:dtToday)'));
        listCustom.add(new Master_Config__c(Name='BECaseOuterE',FieldName__c='Integration__r.Segment__c ',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Channel'));
        listCustom.add(new Master_Config__c(Name='BECaseOuterF',FieldName__c='Integration_Detail__r.Crm__r.Name',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Zapier'));

        listCustom.add(new Master_Config__c(Name='BECaseOuterSubQueryFilterLogic',FilterLogic__c='BECaseOuterA AND BECaseOuterB AND BECaseOuterC'));

        
        insert listCustom;
        
        // Create common test accounts
        List<Account> testAccts = new List<Account>();
           Account acc= new Account(name='test2',Type='Prospect',Account_Status__c='Active',Industry='Advertising / Media / Agency',accountnumber='21132132',Engagement_Status__c='New',Segment__c='Channel');
        insert acc; 
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));        
        Account accObj2 = new Account(Segment__c='Small Business',account_status__c='Active',parentid = acc.id,Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
  
        
        System.debug('Hi this is test Account Id'+acc.Id);
        CRM_Detail__c crm=new CRM_Detail__c();
        crm.Name='Zapier';
        insert crm;
        
       System.debug('Hi this is test crm'+crm);

       Integration_Detail__c intg=new Integration_Detail__c();
                intg.Account__c=acc.Id;
                intg.Authorized__c='Yes';
                intg.CRM__c=crm.Id;
                intg.Case_Creation_Resume_Date__c=NULL;
                intg.Status__c='Active';
         insert intg;
        
   
           Trigger_Detail__c td=new Trigger_Detail__c();
           td.Integration_Detail__c= intg.Id;
           td.Exception_Start_Date_Time__c=datetime.now().adddays(-10);
           td.Email_Send_Date__c=date.today();
           td.Trigger_Type__c='Pull';
           td.Trigger_Status__c='Active';
           td.Issue_Description__c='This is for testing';
           insert td;
           
           Trigger_Detail__c td1=new Trigger_Detail__c();
           td1.Integration_Detail__c= intg.Id;
           td1.Last_Load_Date_Time__c=datetime.now().adddays(-10);
           td1.Exception_Start_Date_Time__c=datetime.now().adddays(-10);
           //td.Email_Send_Date__c=date.today();
           td1.Trigger_Type__c='Push';
           td1.Trigger_Status__c='Active';
           td1.Issue_Description__c='This is for testing';
           insert td1;  
           
        testAccts.add(accObj);
        testAccts.add(accObj1);   
        testAccts.add(accObj2); 
        insert testAccts;
        
        List<Integration_Detail__c > listIntegration = new List<Integration_Detail__c >();
        for(Integer i = 0; i< 5; i++){
            Integration_Detail__c objInteg = new Integration_Detail__c();
            objInteg.Account__c = testAccts[0].Id;
            objInteg.Name = 'Intergation';
            objInteg.Authorized__c = 'NA';
            objInteg.Integration_Type__c = 'BirdEye - BE Connector';
            objInteg.lastLoadDate__c = System.now();
            objInteg.Status__c = 'Active';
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
            objTrig.Trigger_Status__c = 'Active';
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
        c.status = 'Resolved';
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
        
        
            List<Integration_Detail__c > listIntegration2 = new List<Integration_Detail__c >();
        for(Integer i = 0; i< 5; i++){
            Integration_Detail__c objInteg = new Integration_Detail__c();
            objInteg.Account__c = testAccts[2].Id;
            objInteg.Name = 'Intergation';
            objInteg.Authorized__c = 'NA';
            objInteg.Integration_Type__c = 'BirdEye - BE Connector';
            objInteg.lastLoadDate__c = System.now();
            objInteg.Status__c = 'Active';
            listIntegration2.add(objInteg);
        }
        listIntegration2[3].Authorized__c = 'No';
        listIntegration2[1].Authorized__c = 'NA';
        listIntegration2[2].Authorized__c = 'Yes';
        insert listIntegration2;
        
        List<Trigger_Detail__c> listTrigDetails2 = new List<Trigger_Detail__c>();
        for(Integration_Detail__c objInt : listIntegration2){
            Trigger_Detail__c objTrig = new Trigger_Detail__c();
            objTrig.Integration_Detail__c = objInt.Id;
            objTrig.Last_Load_Date_Time__c = datetime.now().dategmt().adddays(-9);
            objTrig.Exception_Start_Date_Time__c = datetime.now().dategmt().adddays(-9);
            objTrig.Trigger_Status__c = 'Active';
            objTrig.Trigger_Type__c = 'Pull';
            listTrigDetails2.add(objTrig);
        }
        listTrigDetails2[0].Trigger_Type__c = 'Pull';
        listTrigDetails2[1].Trigger_Type__c = 'Push';
        
        insert listTrigDetails2;
        
        for(Trigger_Detail__c objDetail : listTrigDetails2){
            
        }
        
        Case c2 = new Case();
        c2.type='support';
        c2.Case_Reason_dependent__c='Question';
        c2.modules__c='Aggregation';
        c2.subject='Case Created #';       
        c2.accountid=testAccts[2].id; 
        c2.origin='Email';
        c2.status = 'Resolved';
        c2.Trigger_Detail__c = listTrigDetails[0].Id;
        c2.Integration_Detail__c = listIntegration[0].Id;
        insert c2;
        
        Case newCase2 = new Case();
        newCase2.type='support';
        newCase2.Case_Reason_dependent__c='Question';
        newCase2.modules__c='Aggregation';
        newCase2.subject='Case Created #';       
        newCase2.accountid=testAccts[2].id; 
        newCase2.origin='Email';
        newCase2.status = 'New';
        newCase2.Trigger_Detail__c = listTrigDetails[1].Id;
        newCase2.Integration_Detail__c = listIntegration[1].Id;
        insert newCase2;
    }
    static testMethod void executeTest(){
        
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_BEConnectorCaseCreation());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        InvokeBatchBEConnectorCaseCreation.scheduleBeConnectorCaseCreation();
        Test.stopTest();
    }
    
    @isTest
    static void testIntegrationStatusNotWorking(){
        List<Account> accs = [Select Id, Name, Integration_Status__c, Updated_Integration_Status__c from Account];
        for(Account acc : accs){
            acc.Integration_Status__c = 'Not Working';
        	acc.Updated_Integration_Status__c = 'Ongoing Onboarding';
        }
        
        update accs;
        List<Integration_Detail__c> integDetails = [Select Id, Account__c from Integration_Detail__c];
        for(Integration_Detail__c integ:integDetails){
            integ.Updated_Integration_Status_30_days__c = System.today();
        }
        
        update integDetails;
        
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_BEConnectorCaseCreation());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        InvokeBatchBEConnectorCaseCreation.scheduleBeConnectorCaseCreation();
        Test.stopTest();
        
    }
    
    @isTest
    static void testIntegrationStatusFalsePositive(){
        List<Account> accs = [Select Id, Name, Integration_Status__c, Updated_Integration_Status__c from Account];
        for(Account acc : accs){
            acc.Integration_Status__c = 'Not Working';
        	acc.Updated_Integration_Status__c = 'Business workflow / False Positives';
        }
        
        update accs;
        List<Integration_Detail__c> integDetails = [Select Id, Account__c from Integration_Detail__c];
        for(Integration_Detail__c integ:integDetails){
            integ.Case_Creation_Resume_Date__c = System.today();
        }
        
        update integDetails;
        
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_BEConnectorCaseCreation());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        InvokeBatchBEConnectorCaseCreation.scheduleBeConnectorCaseCreation();
        Test.stopTest();
        
    }
    
    @isTest
    static void testIntegrationStatusOngoingOnboardingNo(){
        List<Account> accs = [Select Id, Name, Integration_Status__c, Updated_Integration_Status__c from Account];
        for(Account acc : accs){
            acc.Integration_Status__c = 'Not Working';
        	acc.Updated_Integration_Status__c = 'Ongoing Onboarding';
        }
        
        update accs;
        List<Integration_Detail__c> integDetails = [Select Id, Account__c from Integration_Detail__c];
        for(Integration_Detail__c integ:integDetails){
            integ.Authorized__c = 'No';
            integ.Updated_Integration_Status_30_days__c = System.today();
        }
        
        update integDetails;
        
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_BEConnectorCaseCreation());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        InvokeBatchBEConnectorCaseCreation.scheduleBeConnectorCaseCreation();
        Test.stopTest();
        
    }
    
    @isTest
    static void testIntegrationStatusFalsePositiveNo(){
        List<Account> accs = [Select Id, Name, Integration_Status__c, Updated_Integration_Status__c from Account];
        for(Account acc : accs){
            acc.Integration_Status__c = 'Not Working';
        	acc.Updated_Integration_Status__c = 'Business workflow / False Positives';
        }
        
        update accs;
        List<Integration_Detail__c> integDetails = [Select Id, Account__c from Integration_Detail__c];
        for(Integration_Detail__c integ:integDetails){
            integ.Authorized__c = 'No';
            integ.Case_Creation_Resume_Date__c = System.today();
        }
        
        update integDetails;
        
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_BEConnectorCaseCreation());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        InvokeBatchBEConnectorCaseCreation.scheduleBeConnectorCaseCreation();
        Test.stopTest();
        
    }
    
    
}