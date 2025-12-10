/*
* @Created Date:- 27th October 2022
* @Author : Srinubabu Pilla
* @Description : This class is used to create an activity/Task to get the proper information for loss of an opportunity #BIRDEYE-109786*              : depending on differen business scenario
* @Company : BirdEye
* @Name : followupOppLostActivityBatch
*/
global class followupOppLostActivityBatch implements Database.Batchable<sObject>, Schedulable{
    
    /*
    * @Created Date:- 27th October 2022
    * @Author : Srinubabu Pilla
    * @Name : start
    * @ReturnType : Database.QueryLocator
    * @param : Database.BatchableContext
    * @Description : Start method of Batch class will return Opportunity followup date passed records #BIRDEYE-109786
    */
    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        String query = 'SELECT Id, Name, StageName, Follow_Up_Date__c, OwnerId, Owner.isActive, Owner.ManagerId, Owner.Manager.IsActive, Type, Account.Type, AccountId, Account.Name FROM Opportunity where '+System.Label.OppActivityListQuery;
        return Database.getQueryLocator(query);
        
    }
    
    /*
    * @Created Date:- 27th October 2022
    * @Author : Srinubabu Pilla
    * @Name : Execute
    * @ReturnType : List<Opportunity>
    * @param : Opportunity List
    * @Description : To create followup task for the opportunity owners #BIRDEYE-109786
    */
    public void execute(Database.BatchableContext BC, List<Opportunity> oppList){
        List<Task> followUpTaskList = new List<Task>();
        try
        {
            for(Opportunity opp:oppList)
            {
                Id assigneeId = opp.Owner.isActive?opp.OwnerId:opp.Owner.ManagerId;
                Task followUpTask = new Task();
                followUpTask.Status = 'Open';
                followUpTask.WhatId = opp.Id;
                followUpTask.OwnerId = assigneeId;
                followUpTask.Subject = 'Follow up with lost opportunity';
                followUpTask.Description = 'Follow up with this lost opportunity on this account. If there is re engagement and interest then create an opportunity and mark this task complete, if not just mark this task complete';
                followUpTask.Priority = 'Normal';
                followUpTask.ActivityDate=opp.Follow_Up_Date__c!=null?(opp.Follow_Up_Date__c + 2):date.today()+1;//based on the andrew confirmation on made this followupdate as 1 day out of task creation date
                followUpTaskList.add(followUpTask);
                opp.CanIFireFollowUpGlipNotification__c = true;
            }
            if(followUpTaskList.size()>0)
            {
                insert followUpTaskList;
            }
            if(oppList.size()>0)
            {
                update oppList;
            }
        }
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > followupOppLostActivityBatch.Execute\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'followupOppLostActivityBatch.execute');
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
    
    /*
    * @Created Date:- 27th October 2022
    * @Author : Srinubabu Pilla
    * @Name : Finish
    * @param : Batchable Context
    * @Description : To Execute any post-processing operations #BIRDEYE-109786
    */
    global void finish(Database.BatchableContext BC){
        // Execute any post-processing operations 
    }
    
    /*
    * @Created Date:- 27th October 2022
    * @Author : Srinubabu Pilla
    * @Name : Schedulable Execute
    * @param : Schedulable Context
    * @Description : To schedule the batch job by daily #BIRDEYE-109786
    */
    global void execute(SchedulableContext sc)
    {
        followupOppLostActivityBatch b = new followupOppLostActivityBatch();
        database.executebatch(b,100);  
        /* Use below code snippet to schedule this batch job : 12 AM GMT
         * String sch = '0 0 0 * * ? *';
           followupOppLostActivityBatch schedularClass = new followupOppLostActivityBatch();
           system.schedule('followupOppLostActivityBatch',sch,schedularClass);  
		*/
    }
    
}