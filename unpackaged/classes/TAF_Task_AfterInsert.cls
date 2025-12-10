public class TAF_Task_AfterInsert implements TriggerAction.AfterInsert{
    public void AfterInsert(List<Task> newList){
        Map<Id,Task> newMap = new Map<Id,Task>(newList);
        Trigger_TaskHandler_New.updateCounters(newList,null);
        Trigger_TaskHandler_New.updateStatusOnAccountsLeads(newList, newMap, null);
        //if(!System.isbatch() && !System.isfuture()){
        //    Trigger_TaskHandler_New.UpdateLeadAttakTime(newList, newMap, null);
        //}
    }
}