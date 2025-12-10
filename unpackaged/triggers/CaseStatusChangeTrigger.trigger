/**
 Purpose: Business logic of Case status change object
 **/
trigger CaseStatusChangeTrigger on Case (after insert, after update) {

    if(Trigger.isInsert && Trigger.isAfter)
    {
        if(label.STOPCaseStatus=='false'){
            //CaseStatusChangeTriggerHandler.OnAfterInsert(Trigger.new);
        }
    } 
    else if (Trigger.isUpdate && Trigger.isAfter)
    {    
        if(label.STOPCaseStatus=='false'){
            //CaseStatusChangeTriggerHandler.OnAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
    
    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete )){    
        CalculateNPSCaseTriggerHelper.runCaseTrigger(Trigger.new,Trigger.oldMap, 'Case');
    }else if(Trigger.isAfter && Trigger.isDelete){
        CalculateNPSCaseTriggerHelper.runCaseTrigger(Trigger.old,null, 'Case');
    }

}