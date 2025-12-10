trigger Trigger_Opportunity_Insights on Opportunity_Insights__c (before insert,before update,after insert,after update, before Delete) {
    if(sObject_Trigger_Setting__mdt.getInstance('Opportunity_Insights') != null && sObject_Trigger_Setting__mdt.getInstance('Opportunity_Insights')?.Has_Run_Trigger_Frame_Work__c 
       && OpportunityInsightsTriggerHandler.toStopOpportunityInsightsTrigger == false){
        //OpportunityInsightsTriggerHandler Class as Helper Class
        //Search TAF_OpportunityInsights Class for before and After Method Called from Trigger
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}