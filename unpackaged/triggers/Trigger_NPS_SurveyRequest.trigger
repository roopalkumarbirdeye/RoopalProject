Trigger Trigger_NPS_SurveyRequest on NPS_Survey_Request__c (after insert, after update, after delete, after undelete) {
    if(trigger.isAfter){
        if(trigger.isUpdate){
            Trigger_NPSObjectHandler.AfterUpdate(Trigger.newMap,Trigger.oldMap);
            Trigger_NPSObjectHandler.sendReferralLink(Trigger.new,Trigger.oldMap);

        }
    }
    
     if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete)){    
        CalculateNPSCaseTriggerHelper.runNPSReqTrigger(Trigger.new, 'NPS_Req');
         CalculateNPSCaseTriggerHelper.updateLastNpsScoreOnContact(Trigger.new,trigger.oldMap);
        
    }else if(Trigger.isAfter && Trigger.isDelete){
        CalculateNPSCaseTriggerHelper.runNPSReqTrigger(Trigger.old, 'NPS_Req');
    }
    Log.get().publish();
}