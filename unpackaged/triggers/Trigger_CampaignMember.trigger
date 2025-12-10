trigger Trigger_CampaignMember on CampaignMember (before insert){
    if(sObject_Trigger_Setting__mdt.getInstance('CampaignMember') != null && sObject_Trigger_Setting__mdt.getInstance('CampaignMember')?.Has_Run_Trigger_Frame_Work__c){
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}