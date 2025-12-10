trigger ApprovalsTrigger on sbaa__Approval__c (after insert, before insert, before update) {
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        ApprovalsTriggerHandler.trackApprovalDurations(Trigger.new, Trigger.oldMap);
    }
    if(ApprovalsTriggerHandler.runApprovalRequiredOnQuote){
        ApprovalsTriggerHandler.updateApprovalsRequiredOnQuote(trigger.new, trigger.oldMap);
    }
    Log.get().publish();
}