trigger Trigger_RecurlyTransaction on recurly_v2__Recurly_Transaction__c (after insert,after update) {

 if(Trigger.isAfter)
    {
        if(Trigger.isupdate)
        {
        Trigger_RecurlyTransactionHandler.updateAccount(Trigger.new,Trigger.oldmap);        
        }
    }
     
    if(Trigger.isAfter)
    {
        if(Trigger.isInsert)
        {
        Trigger_RecurlyTransactionHandler.updateAccount(Trigger.new,Trigger.oldmap);        
        }
    }    

}