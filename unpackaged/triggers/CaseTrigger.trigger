trigger CaseTrigger on Case (before insert, before update, after insert, after update, after delete, after undelete) {
    if(sObject_Trigger_Setting__mdt.getInstance('Case') != null && sObject_Trigger_Setting__mdt.getInstance('Case')?.Has_Run_Trigger_Frame_Work__c){
        new MetadataTriggerHandler().run(); 
         Log.get().publish();
    }
}