//BIRDEYE - 94429 - 93% Data Storage-->Cleanup Data
//BIRDEYE-96701-Delete system generated tasks
//Batch class to delete archived tasks and system generated tasks

global class Batch_DeleteArchivedTasks implements Database.Batchable<sObject>,Database.Stateful {
    
    public String query {get;set;}
    Master_Config__c mConfig=Master_Config__c.getInstance('Date_Period');
    Master_Config__c mConfig2=Master_Config__c.getInstance('Date_Period_Archieve_Task');
    public Date datePeriod = System.today().addDays(Integer.ValueOf(mConfig.fieldvalue__c));
    public Date datePeriodArchieveTask = System.today().addMonths(Integer.ValueOf(mConfig2.fieldvalue__c));
    
    global Batch_DeleteArchivedTasks (String activityType)
    {
        //BIRDEYE-96701-Delete system generated tasks
        if (activityType == 'deleteSystemGeneratedTasks')
        {
            initQueryCreate('deleteSystemGeneratedTasks');
        }
        
        //BIRDEYE-94429-Delete archived tasks
        else if (activityType == 'deleteArchivedTasks')
        {
            initQueryCreate('deleteArchivedTasks');    
        }       
    }
    
    public void initQueryCreate(String activityType)
    {   
        if (activityType=='deleteArchivedTasks')
        {
            query='Select id FROM Task where';
            query= batchProcessUtil.initQuery(query,'DeleteArchivedCase','Query');
            system.debug('query inside initQueryCreate Final for deleteArchivedTasks->'+query ); 
        }
        
        else if (activityType=='deleteSystemGeneratedTasks')
        {
            //BIRDEYE-96701 - Task_Eligible_for_Cleanup__c is true when the Task subject contains 'API Check-In'
	    //BIRDEYE-116041 - Task_Eligible_for_Cleanup__c is true when the Task subject contains 'Thank you for Contacting Birdeye Customer Support'
            //query=Select id FROM Task where Task_Eligible_for_Cleanup__c =true and Days_Only(Createddate)<:datePeriod
            query='Select id FROM Task where';
            query= batchProcessUtil.initQuery(query,'DeleteSystemTask','Query');
            system.debug('datePeriod - '+datePeriod);
            system.debug('query inside initQueryCreate Final for deleteSystemGeneratedTasks ->'+query ); 
        }
                           
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Task> taskList) 
    {
        try 
        {
            system.debug('Tasklist size - ' +tasklist.size());
            Database.DeleteResult[] drList = Database.delete(taskList, false);
        } 
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_DeleteArchivedTasks.DeleteArchivedTasks\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().publish(ex, 'Batch_DeleteArchivedTasks.execute');
        }   
    }   
    
    global void finish(Database.BatchableContext BC) {
        system.debug('The process has been completed and the task records have been deleted');
    }
}