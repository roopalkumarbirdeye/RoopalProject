trigger Trigger_ContractLineItem on ContractLineItem (before insert,before update,after Insert) {
   /* if(Trigger.isafter && Trigger.isInsert){
        ContractLineItemHandler.InsertBundledProducts(trigger.new,trigger.OldMap );
    }
    if(Trigger.isInsert && Trigger.isbefore){
        ContractLineItemHandler.updateBundleProduc(trigger.new,trigger.OldMap);
    }
    if(Trigger.isupdate && Trigger.isbefore){
        ContractLineItemHandler.updateBundleProduc(trigger.new,trigger.OldMap);
    }*/
    Log.get().publish(); 
}