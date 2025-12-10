@isTest
Public class Batch_SalesActivityReportsTest {
    @testSetup
    static void setupdata(){
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        Execution_Batch_Size__c eBtachsize=new Execution_Batch_Size__c(Name='SalesActivityReports',Batch_Size__c=100);
        insert eBtachsize;
        
        List<Master_Config__c> mConfig= new List<Master_Config__c>();
        mConfig.add(new Master_Config__c(Name='SARA',QueryText__c='CREATEDDATE=TODAY'));
        //mConfig.add(new Master_Config__c(Name='SARB',QueryText__c='Subject !=null'));
        //mConfig.add(new Master_Config__c(Name='SARC',QueryText__c='callType !=null'));
        mConfig.add(new Master_Config__c(Name='SARQueryFilterLogic',FilterLogic__c='SARA'));
        insert mConfig;
        
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        SIList.add(SI1);
        insert SIList;
                        
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        lead l1 = new lead(company='test',/*First_Assigned_Date__c=system.now(),*/Last_Assigned_Date__c =system.today()/* Last_Assigned_Date_Time__c=system.now()*/,email='test@test.com',lastname='test',phone='+2121321',auto_assignment__c=true);
        insert l1;
        
        Account acc = new Account(name='Test',Type='Prospect',/*First_Assigned_Date__c=system.now(),*/Last_Assigned_Date__c=system.today(), /*Last_Assigned_Date_Time__c=system.now(),*/actual_locations__c=1,Engagement_status__c='New',segment__c='Small Business');
        Insert acc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        //objContact.First_Assigned_Date__c=system.today();
        //objContact.Last_Assigned_Date_Time__c=system.now();
        //objContact.Last_Assigned_Date__c=system.now();
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'Om';
        objContact.accountid = acc.id;
        objContact.LastName = 'Shankar';
        objContact.Email = 'Om.shankar@birdeye.com';
        objContact.First_Assigned_Date__c=system.now();
        objContact.Last_Assigned_Date__c=system.today();
        objContact.Phone = '9212345678';        
        insert objContact;*/
        
        Opportunity opp = new Opportunity(Accountid=acc.id,/*First_Assigned_Date__c=system.now(),*/Last_Assigned_Date__c=system.today(), /*Last_Assigned_Date_Time__c=system.now(),*/Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date());
        insert opp;
        
        List<Task> taskToInsert=new List<Task>();
        taskToInsert.add(new Task(subject='Outbound call +9212345678',whoid=objContact.id,SalesLoft1__Call_Disposition__c='Connected',calltype='Outbound',Type='Call',status='Completed'));
        taskToInsert.add(new Task(subject='Inbound call +9212345670',whoid=objContact.id,SalesLoft1__Call_Disposition__c='call',calltype='Inbound',Type='Call',status='Completed'));
        taskToInsert.add(new Task(subject='Email:',Type='Email',CallType='Outbound',whoid=objContact.id,status='Completed'));
        taskToInsert.add(new Task(subject='Sent Email:',Type='Email',CallType='Outbound',whoid=objContact.id,status='Completed'));
        taskToInsert.add(new Task(subject='Reply:',Type='Email',CallType='Inbound',whoid=objContact.id,status='Completed'));
        taskToInsert.add(new Task(subject='Outbound:',Type='Call',CallType='Outbound',whoid=objContact.id,status='Completed'));
        
        taskToInsert.add(new Task(subject='Outbound:',whatid=opp.id,Type='Call',calltype='Outbound',rcsfl__RC_Logging_Type__c='call',status='Completed'));
        //taskToInsert.add(new Task(subject='Email:',Type='Email',CallType='Outbound',whatid=acc.id,status='Completed'));
        //taskToInsert.add(new Task(subject='Sent Email:',Type='Email',CallType='Outbound',whatid=acc.id,status='Completed'));
        //taskToInsert.add(new Task(subject='Reply:',Type='Email',CallType='Inbound',whatid=acc.id,status='Completed'));
        //taskToInsert.add(new Task(subject='Outbound call +9212345678',Type='Call',CallType='Outbound',whatid=acc.id,SalesLoft1__Call_Disposition__c='Connected',rcsfl__RC_Logging_Type__c='call',status='Completed'));
        taskToInsert.add(new Task(whoid=l1.id,calldurationinseconds=110,subject='Outbound to +2121321',SalesLoft1__Call_Disposition__c='Connected',Type='Call',calltype='Outbound',rcsfl__RC_Logging_Type__c='call',status='Completed'));
        taskToInsert.add(new Task(whatid=opp.id,calldurationinseconds=110,subject='Outbound to +2121321',SalesLoft1__Call_Disposition__c='Connected',Type='Call',calltype='Outbound',rcsfl__RC_Logging_Type__c='call',status='Completed'));
        taskToInsert.add(new Task(subject='Email:',Type='Email',CallType='Outbound',whoid=l1.id,status='Completed'));
        taskToInsert.add(new Task(subject='Sent Email:',Type='Email',CallType='Outbound',whoid=l1.id,status='Completed'));
        taskToInsert.add(new Task(subject='Reply:',Type='Email',CallType='Inbound',whoid=l1.id,status='Completed'));
        taskToInsert.add(new Task(subject='Email:',Type='Email',CallType='Outbound',whatid=opp.id,status='Completed'));
        taskToInsert.add(new Task(subject='Sent Email:',Type='Email',CallType='Outbound',whatid=opp.id,status='Completed'));
        taskToInsert.add(new Task(subject='Reply:',Type='Email',CallType='Inbound',whatid=opp.id,status='Completed'));
        insert taskToInsert;
    }
    
    
    //test class for Batch_SalesActivityReportsTestTest
    static testMethod void LeadBatch_SalesActivityTest() { 
        
        Test.StartTest();
        Batch_SalesActivityReports actRep= new Batch_SalesActivityReports ();
        ID batchprocessid = Database.executeBatch(actRep,20);
        Test.StopTest();
    }
    
    //test class for Batch_SalesActivityReportsTestTest for Account
    static testMethod void ContactBatch_SalesActivityTest() { 
        
        Test.StartTest();
        Batch_SalesActivityReports con= new Batch_SalesActivityReports ('Contact');
        ID batchprocessid = Database.executeBatch(con,20);
        Test.StopTest();
    }
    static testMethod void OpportunityBatch_SalesActivityTest() { 
        
        Test.StartTest();
        Batch_SalesActivityReports opp= new Batch_SalesActivityReports ('Opportunity');
        ID batchprocessid = Database.executeBatch(opp,20);
        //Batch_SalesActivityReports.incCov();
        Test.StopTest();
    }
    static testMethod void AccountBatch_SalesActivityTest() { 
        
        Test.StartTest();
        Batch_SalesActivityReports act= new Batch_SalesActivityReports ('Account');
        ID batchprocessid = Database.executeBatch(act,20);
        Test.StopTest();
    }
    
    static testMethod void ScheduleSalesActivityReportsTest() { 
        Test.StartTest();
        Schedule_Batch_SalesActivityReports  schedule1= new Schedule_Batch_SalesActivityReports ();
        String sch = '0 0 23 * * ? ';
        system.schedule('Schedule_Batch_SalesActivityReports', sch, schedule1);
        Test.StopTest();
        
    }
    
}