Trigger Trigger_RecurlyAccount on recurly_v2__Recurly_Account__c (before update, after update, after insert , after delete, after undelete) {

    Trigger_RecurlyAccountHandler handler = new Trigger_RecurlyAccountHandler();
     if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete)){
          handler.Childcal(Trigger.new);
          if(trigger.isInsert){
            handler.updateRecurlyDeletedOnAccount(trigger.new,null);  
         }
     }
     If(Trigger.isAfter && Trigger.isDelete){
         handler.Childcal(Trigger.old);
     }
    if(Trigger.isAfter && Trigger.isUpdate){
            handler.updateExpiredAtAccount(Trigger.new,Trigger.oldmap);                     
            ClosedLostAccountClass.updateRecAccount(Trigger.new,Trigger.oldmap); 
            handler.updateRecurlyDeletedOnAccount(trigger.new,trigger.oldMap);
    }
    if(Trigger.isBefore && Trigger.isUpdate){
    	Trigger_RecurlyAccountHandler.resetCloseLostAPIFlag(Trigger.new,Trigger.old); 
    }
}