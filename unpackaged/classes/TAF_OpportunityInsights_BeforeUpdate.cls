public class TAF_OpportunityInsights_BeforeUpdate implements TriggerAction.BeforeUpdate {
    
    public void BeforeUpdate(List<Opportunity_Insights__c> newList, List<Opportunity_Insights__c> oldList){
        Map<Id,Opportunity_Insights__c> oldMap = new Map<Id,Opportunity_Insights__c>(oldList);
        OpportunityInsightsTriggerHandler.updateOpportunityInsightName(newList, oldMap);
        OpportunityInsightsTriggerHandler.updateQualficationField(newList, oldMap);
    }
}