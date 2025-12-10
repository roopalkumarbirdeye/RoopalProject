trigger Trigger_ServiceContract on ServiceContract (before Update,after update) {
    
 /*   if(Trigger.isAfter && Trigger.isUpdate){
        Trigger_ServiceContractHandler.onchangeServiceContract(trigger.New,trigger.OldMap);
    }
    
    //BIRDEYE-112630-WF on Service Contract : Service Contract Update-Sushant
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate))
    {
        Trigger_ServiceContractHandler.updateServiceContract(trigger.New,trigger.OldMap);
    }
    //BIRDEYE-112630-End
    Log.get().publish(); */
}