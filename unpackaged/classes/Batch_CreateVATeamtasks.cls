/**
Purpose of class: Batch class for creating VA team tasks
**/
global class Batch_CreateVATeamtasks implements Database.Batchable<sObject>,Database.Stateful{

    global List<String> exception_List = new List<String>();

    global Database.QueryLocator start(Database.BatchableContext BC){
        
        return Database.getQueryLocator('select id,Assignee_ID__c,days__c,Related_to__c,frequency__c,Subject__c,modules__c,sub_module__c from VA_Team_Task_Configs__c');
        
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {
        try
        {
            VA_Team_Task_Configs__c vtObj;  
            List<task> lstTask = new List<task>();
            
            datetime dt = datetime.now();           
            integer dayofMonth = dt.daygmt();
            integer dayofWeek = (dt.dategmt().toStartofWeek()).daysbetween(dt.dategmt());

            system.debug(dayofweek +'``'+dayofmonth);
            
            for(sobject s : scope)
            {
                vtObj =(VA_Team_Task_Configs__c)s;
                Set<string> setDays = new Set<String>();
                
                if(vtObj.days__c.contains('#'))
                setDays.addall(vtObj.days__c.split('#'));
                else
                setDays.add(vtObj.days__c);
                
                if((vtObj.frequency__c=='Weekly'&& setDays.contains(String.valueOf(dayofWeek))) || (vtObj.frequency__c=='Monthly' && setDays.contains(String.valueOf(dayofMonth))) )
                {
                    task objTask = new task();
                    objTask.subject= vtObj.subject__c;
                    objTask.whatid=vtObj.related_to__c;
                    objTask.ActivityDate=date.today();     
                    objTask.ownerid=vtObj.assignee_id__c;
                    objTask.modules__c=vtObj.modules__c;
                    objTask.sub_module__c=vtObj.Sub_module__c;
                    lstTask.add(objTask);
                }
            }  
            
            if(!lstTask.isempty())
            {     
                insert lstTask;
            }
        }
        catch(exception e)
        {
            exception_List.add('\n\n'+e.getmessage()+'\n'+e.getStackTraceString()); 
            Log.get().publish(e, 'Batch_CreateVATeamtasks.execute');
        }       
    }

    global void finish(Database.BatchableContext BC){    
        // execute any post-processing operations
        batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateVATeamtasks Batch', String.join(exception_List,'\n'));       
    }   
}