trigger ClosedLostAccountTrigger on recurly_v2__Recurly_Account__c (after update) {
    if(Trigger.isAfter || Trigger.isUpdate){
        ClosedLostAccountClass.updateRecAccount(Trigger.new, Trigger.oldmap);                           
    }
}