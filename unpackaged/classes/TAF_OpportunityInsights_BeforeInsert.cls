public class TAF_OpportunityInsights_BeforeInsert implements TriggerAction.BeforeInsert{
    
    public void beforeInsert(List<Opportunity_Insights__c> newList){
        OpportunityInsightsTriggerHandler.updateOpportunityInsightName(newList, null);
        OpportunityInsightsTriggerHandler.updateQualficationField(newList, null);
        OpportunityInsightsTriggerHandler.updateDefaultValues(newList);
    }
}