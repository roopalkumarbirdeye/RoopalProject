trigger Trigger_Subscription on SBQQ__Subscription__c (before insert, after insert, after update) {
    if( Trigger.isBefore && Trigger.isInsert){
        SubscriptionHandler.populateOriginalPurchasedDate(Trigger.new,Trigger.oldMap);
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            SubscriptionHandler.updateQuantityOnAccount(Trigger.new, Trigger.oldMap);
        }
        if(Trigger.isUpdate){
            SubscriptionHandler.updateQuantityOnAccount(Trigger.new, Trigger.oldMap);
        }
    } 
	Log.get().publish(); 
}