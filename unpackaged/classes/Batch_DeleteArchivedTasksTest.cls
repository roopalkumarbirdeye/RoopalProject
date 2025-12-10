//BIRDEYE - 94429 - 93% Data Storage-->Cleanup Data
//BIRDEYE-96701-Delete system generated tasks
//Test class for the Batch class - Batch_DeleteArchivedTasks
//Test class for the Scheduler class - Schedule_Batch_DeleteArchivedTasks

@isTest
public class Batch_DeleteArchivedTasksTest {
    @testSetup
    static void setupData()
    {
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='DeleteArchivedCaseA',FieldName__c='IsArchived',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));
        customSet1.add(new Master_Config__c(Name='DeleteArchivedCaseB',FieldName__c='IsDeleted',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));
        customSet1.add(new Master_Config__c(Name='DeleteArchivedCaseC',QueryText__c='calendar_year(Createddate) = 2022'));
        customSet1.add(new Master_Config__c(Name='DeleteArchivedCaseD',QueryText__c='calendar_month(createddate) = 2'));
        customSet1.add(new Master_Config__c(Name='DeleteArchivedCaseQueryFilterLogic',FilterLogic__c='DeleteArchivedCaseA AND DeleteArchivedCaseB AND DeleteArchivedCaseC AND DeleteArchivedCaseD'));
        customSet1.add(new Master_Config__c(Name='DeleteSystemTaskA',QueryText__c='Task_Eligible_for_Cleanup__c =true'));
        customSet1.add(new Master_Config__c(Name='DeleteSystemTaskB',QueryText__c='Day_Only(Createddate)=:datePeriod'));
        customSet1.add(new Master_Config__c(Name='DeleteSystemTaskC',QueryText__c='isDeleted = False'));
        customSet1.add(new Master_Config__c(Name='Date_Period',FieldValue__c='0'));
        customSet1.add(new Master_Config__c(Name='Date_Period_Archieve_Task',FieldValue__c='0'));
        customSet1.add(new Master_Config__c(Name='DeleteSystemTaskQueryFilterLogic',FilterLogic__c='DeleteSystemTaskA AND DeleteSystemTaskB AND DeleteSystemTaskC'));

        insert customSet1;
        
        List<Account_SDR_Assignment__c> customSet2=new List<Account_SDR_Assignment__c>();
        customSet2.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet2.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet2.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet2;
    }
    
    @isTest
    public static void testDeleteArchivedRecord ()
    {
        Task t = new Task (Subject='Test Task', Status='Open');
        insert t;
        
        Task apiTask = new Task (Subject='98 Case: 00515220 | Survey API Check-In Failed - 06/03/2022',Status='Open',Priority='Normal');
        insert apiTask;
        
        test.startTest();
        Batch_DeleteArchivedTasks obj = new Batch_DeleteArchivedTasks('deleteArchivedTasks');
        DataBase.executeBatch(obj,5);
        
        Batch_DeleteArchivedTasks apiDeleteBatch = new Batch_DeleteArchivedTasks('deleteSystemGeneratedTasks');
        DataBase.executeBatch(apiDeleteBatch,5);
        
        test.stopTest();
    }
    
    @isTest
    public static void testDeleteSystemGeneratedTaskScheduler()
    {
        String CRON_EXP = '0 0 0 15 3 ? *';
        Schedule_Batch_DeleteArchivedTasks batch = new Schedule_Batch_DeleteArchivedTasks();
        test.startTest();
        String jobId = System.schedule('deleteSystemGeneratedTasks',  CRON_EXP, batch);
        test.stopTest();
    }
    
    @isTest
    static void testExecute ()
    {
        List<Task> tasks = new List<Task>();
        Task t = new Task (Subject='Test Task', Status='Open');
        tasks.add(t);
        
        Task apiTask = new Task (Subject='98 Case: 00515220 | Survey API Check-In Failed - 06/03/2022',Status='Open',Priority='Normal');
        tasks.add(apiTask);
        
        insert tasks;
        
        test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        Schedule_BatchDeleteArchivedTasks batch = new Schedule_BatchDeleteArchivedTasks();
        String jobId = System.schedule('deleteSystemGeneratedTasks',  CRON_EXP, batch);
        test.stopTest();        
    }

}