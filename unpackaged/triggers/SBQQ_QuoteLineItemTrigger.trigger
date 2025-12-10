trigger SBQQ_QuoteLineItemTrigger on SBQQ__QuoteLine__c (after insert, after update, before insert, before update,after delete) {
    if(sObject_Trigger_Setting__mdt.getInstance('QuoteLine') != null && sObject_Trigger_Setting__mdt.getInstance('QuoteLine')?.Has_Run_Trigger_Frame_Work__c){
        new MetadataTriggerHandler().run(); 
         Log.get().publish();
    }	
}