trigger Trigger_Opportunity on Opportunity (before insert,before update,after insert,after update, before Delete){
    if(sObject_Trigger_Setting__mdt.getInstance('Opportunity') != null && sObject_Trigger_Setting__mdt.getInstance('Opportunity')?.Has_Run_Trigger_Frame_Work__c
      && OpportunityTriggerHandler_New.forResetVRFlag == false){
        //OpportunityTriggerHandler_New Class as Helper Class
        //Search TAF_Opportunity Class for before and After Method Called from Trigger
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}