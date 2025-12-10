public class TAF_Task_BeforeUpdate implements TriggerAction.BeforeUpdate{
    public void BeforeUpdate(List<Task> newList, List<Task> oldList){
        Map<Id,Task> oldMap = new Map<Id,Task>(oldList);
        List<Task> taskList = new List<Task>();
        for(Task newTask: newList){
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(newTask.Id) == 1){
                taskList.add(newTask);
                Trigger_TaskHandler_New.updateChorusNotesAndEmailActivityAndCallObject(newTask);
            }
        }
        
        if(!taskList.isEmpty()){
            Trigger_TaskHandler_New.updatePBTOCodeFieldUpdates(newList, oldMap);
        }
    }
}