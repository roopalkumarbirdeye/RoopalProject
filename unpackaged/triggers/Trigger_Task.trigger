trigger Trigger_Task on Task (Before Insert,after insert,after update, before update) {
    
    if(sObject_Trigger_Setting__mdt.getInstance('Task') != null && sObject_Trigger_Setting__mdt.getInstance('Task')?.Has_Run_Trigger_Frame_Work__c && Trigger_TaskHandler_New.isRunTaskTestClass){
        //Trigger_TaskHandler_New Class as Helper Class
        //Search TAF_Task Class for before and After Method Called from Trigger
        //Trigger_TaskHandler_Test as Test Class
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}