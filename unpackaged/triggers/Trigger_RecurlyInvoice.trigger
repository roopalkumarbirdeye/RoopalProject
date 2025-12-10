/**
Trigger: Recurly invoice - create case for invoice past due 10 days
**/
trigger Trigger_RecurlyInvoice on recurly_v2__Recurly_Invoice__c (after insert,after update, after delete, after undelete) {

     if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete)){
          Trigger_RecurlyInvoiceHandler.Accountcalculation(Trigger.new);
     }
     if(Trigger.isAfter && Trigger.isDelete){
         Trigger_RecurlyInvoiceHandler.Accountcalculation(Trigger.old);
     }
    if(Trigger.isAfter)
    {
        if(Trigger.isupdate)
        {
            Trigger_RecurlyInvoiceHandler.updateAccount(Trigger.new,Trigger.oldmap);       
            Trigger_RecurlyInvoiceHandler.resetRecurlyEmailFlags(Trigger.new,Trigger.oldmap);
            Trigger_RecurlyInvoiceHandler.closeRelatedCase(Trigger.new,Trigger.oldmap);
        }
    }
     
    if(Trigger.isAfter)
    {
        if(Trigger.isInsert)
        {
        Trigger_RecurlyInvoiceHandler.updateAccount(Trigger.new,Trigger.oldmap);        
        }
    }
	Log.get().publish();    

}