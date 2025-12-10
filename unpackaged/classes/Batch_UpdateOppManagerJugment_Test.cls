@isTest
Public class Batch_UpdateOppManagerJugment_Test {
    
    @testsetup
    public static void setupData()
    {
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        msList.add(new Master_Config__c(name = 'Batch_UpdateOppManagerJugment', FieldValue__c='2025-02-05 16:23:46'));
        insert msList;
        
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account',Onboard_Scheduled_For__c=date.today());    
        insert accObj;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        insert objContact; 
        
        Opportunity opp = new Opportunity(Accountid=accObj.id,Term__c='Annual',name='Test Opp',Stagename='1. Qualify',CloseDate=datetime.now().date());
        insert opp;
    }
    
    public static testmethod void testmethod1(){
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        test.startTest();        
        User testUser = [SELECT Id FROM User where Name like '%Naveen Gupta%'and ForecastEnabled = true and IsActive = true Limit 1]; 
        User testUser2 = [SELECT Id FROM User where Name like '%Dave Lehman%'and ForecastEnabled = true and IsActive = true Limit 1];
        
        System.runAs(testUser) {
            opp.ownerId = testUser2.Id;
            update opp;
            ForecastingSrcRecJudgment fsj = new ForecastingSrcRecJudgment(ReferenceObjectId = opp.Id, JudgmentValue ='IN', JudgmentOwnerId = testUser.Id );
            insert fsj;
        }
        
        Schedule_Batch_UpdateOppManagerJugment m1= new Schedule_Batch_UpdateOppManagerJugment();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        test.stoptest();
    }
    
    public static testmethod void testmethod2(){
        Opportunity opp = [SELECT Id, Manager_Judgement__c FROM Opportunity LIMIT 1];
        
        test.startTest();
            opp.Manager_Judgement__c = 'Out';
            update opp;
        
        Sch_Batch_UpdateOppManagerJugmentBlank m1= new Sch_Batch_UpdateOppManagerJugmentBlank();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        test.stoptest();
        
        Opportunity opp2 = [SELECT Id, Manager_Judgement__c FROM Opportunity where Id =: opp.Id LIMIT 1];
        System.debug('opp2  ---> '+opp2);
    }
}