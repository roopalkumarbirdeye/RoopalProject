public class TAF_OpportunityInsights_AfterUpdate implements TriggerAction.AfterUpdate {

    public void AfterUpdate(List<Opportunity_Insights__c> newList, List<Opportunity_Insights__c> oldList){
        Map<Id,Opportunity_Insights__c> oldMap = new Map<Id,Opportunity_Insights__c>(oldList);
        OpportunityInsightsTriggerHandler.updateOpportunityAndAccountValues(newList, oldMap);
        //OpportunityInsightsTriggerHandler.updateLowQualityDealOnOpp(newList, oldMap);
    }
}