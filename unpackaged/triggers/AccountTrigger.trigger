trigger AccountTrigger on Account (before insert,after insert,after update,before update, Before Delete, after delete , after undelete) {
    
    if(sObject_Trigger_Setting__mdt.getInstance('Account') != null && sObject_Trigger_Setting__mdt.getInstance('Account')?.Has_Run_Trigger_Frame_Work__c && AccountTriggerHandler_New.isRunTesClass){
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}