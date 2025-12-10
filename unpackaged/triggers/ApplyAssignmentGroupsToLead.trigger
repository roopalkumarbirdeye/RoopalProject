trigger ApplyAssignmentGroupsToLead on Lead ( before insert,after insert, before update, after update, before delete,after delete,after undelete) {
    if(sObject_Trigger_Setting__mdt.getInstance('Lead') != null && sObject_Trigger_Setting__mdt.getInstance('Lead')?.Has_Run_Trigger_Frame_Work__c){
        //LeadTriggerHandler_New Class as Helper Class
        //Search TAF_Lead Class for before and After Method Called from Trigger
        // TAF_LeadTriggerTest test Class for LeadTriggerHandler_New
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}