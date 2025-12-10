public class TAF_OpportunityInsights_AfterInsert implements TriggerAction.AfterInsert{
    public void AfterInsert(List<Opportunity_Insights__c> newList){
        OpportunityInsightsTriggerHandler.updateOpportunity(newList);
    }
}