public class TAF_Task_BeforeInsert implements TriggerAction.BeforeInsert{
    
    public void beforeInsert(List<Task> newList){
        For(Task newTask: newList){
            Trigger_TaskHandler_New.populateType(newTask);
            Trigger_TaskHandler_New.updateChorusNotesAndEmailActivityAndCallObject(newTask);
        }
        Trigger_TaskHandler_New.updatePBTOCodeFieldUpdates(newList, null);
        Trigger_TaskHandler_New.updateMQLDate(newList);
    }
}