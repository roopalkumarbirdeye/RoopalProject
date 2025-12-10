public class TAF_Task_AfterUpdate implements TriggerAction.AfterUpdate{
    public void AfterUpdate(List<Task> newList, List<Task> oldList){
        Map<Id,Task> oldMap = new Map<Id,Task>(oldList);
        Map<Id,Task> newMap = new Map<Id,Task>(newList);
        List<Task> taskList = new List<Task>();
        for(Task newTask: newList){
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(newTask.Id) == 1){
                taskList.add(newTask);
            }
        }
        
        if(!taskList.isEmpty()){
            Trigger_TaskHandler_New.updateCounters(newList, oldmap);
            Trigger_TaskHandler_New.updateStatusOnAccountsLeads(newList, newmap, oldmap);
            //if(!System.isbatch() && !System.isfuture()){
            //    Trigger_TaskHandler_New.UpdateLeadAttakTime(newList, newmap, oldmap);
            //}            
        }
    }
}