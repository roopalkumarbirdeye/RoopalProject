trigger Trigger_RecurlySubscription on recurly_v2__Recurly_Subscription__c (after insert, after update) {
    Trigger_RecurlySubscriptionHandler  objHandler = new Trigger_RecurlySubscriptionHandler();
    
    if(Trigger.isAfter)
    {
        if(Trigger.isupdate)
        {
            objHandler.updateExpiredatAccount(Trigger.new,Trigger.oldMap);
            objHandler.updateNextInvoiceOnAccount(Trigger.new, Trigger.oldMap, 'afterUpdate');
            Trigger_RecurlySubscriptionHandler.updateContractDateOnAccount(Trigger.new,Trigger.oldMap);
            //Trigger_RecurlySubscriptionUpsellCase.createUpsellCase(Trigger.new,Trigger.oldMap);
        }
        
        if (Trigger.isinsert)
        {
            Trigger_RecurlySubscriptionHandler.updateContractDateOnAccount(Trigger.new,Trigger.oldMap);
            objHandler.updateNextInvoiceOnAccount(Trigger.new, Trigger.oldMap, 'afterInsert');
        }
    }
    Log.get().publish();
}