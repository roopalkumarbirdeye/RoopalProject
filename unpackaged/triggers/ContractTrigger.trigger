trigger ContractTrigger on Contract (After insert, After Update, before insert, before update) {
    //ContractSubscriptionHandler.processSubscriptions(trigger.new, trigger.oldmap);
    
    if(Trigger.isAfter && Trigger.isInsert){
        ContractSubscriptionHandler.exprireOriginalContractOnRenewal(Trigger.new);
        
    }
    if ((Trigger.isBefore && Trigger.isInsert) || (Trigger.isBefore && Trigger.isUpdate)){
        ContractSubscriptionHandler.updateContractName(Trigger.new);
    }
    if(Trigger.isAfter && Trigger.isUpdate){
        ContractSubscriptionHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        ContractSubscriptionHandler.updateRenewalOppData(Trigger.new, Trigger.oldMap);
    }
}