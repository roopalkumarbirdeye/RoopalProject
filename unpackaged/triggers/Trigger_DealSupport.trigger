trigger Trigger_DealSupport on Deal_Support__c (before insert, before update, after update) {
    if( Trigger.isBefore && Trigger.isInsert){
        if(DealSupportHandler.skipDealSupportTrigger == false){
            DealSupportHandler.updateSOWRequiredOnOpportunity(Trigger.new,Trigger.oldMap);
        }
        
        
    }
    if(Trigger.isBefore && Trigger.isUpdate){
        //DealSupportHandler.dsrTAT(Trigger.new,Trigger.oldMap);
    }
    if(Trigger.isAfter && Trigger.isUpdate){
        DealSupportHandler.dsrTAT(Trigger.new,Trigger.oldMap);
    }
    Log.get().publish(); 
}