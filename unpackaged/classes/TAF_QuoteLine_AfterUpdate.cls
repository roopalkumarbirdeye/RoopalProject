/**
 * @description       : Execute the after update trigger action.
 * @author            : Suresh Naralasetti
 * @group             : BizzApps
 * @last modified on  : 01-02-2025
 * @last modified by  : Suresh Naralasetti
**/
public class TAF_QuoteLine_AfterUpdate implements TriggerAction.AfterUpdate {
    
    public void afterUpdate(List<SBQQ__QuoteLine__c> newList, List<SBQQ__QuoteLine__c> oldList) { 
        System.debug('Executed TAF_QuoteLine_AfterUpdate');
        Map<Id, SBQQ__QuoteLine__c> newMap  = new Map<Id,SBQQ__QuoteLine__c>(newList);
        Map<Id, SBQQ__QuoteLine__c> oldMap = new Map<Id, SBQQ__QuoteLine__c>(oldList);
        
        //https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
        CPQ_TriggerQuoteLineHelper.updateQuotesRefactor(newList,oldMap);
        //commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
        //CPQ_TriggerQuoteLineHelper.updateSetupFeeOnOpp(newList,oldMap);
        CPQ_TriggerQuoteLineHelper.handleTriggerENT(newList, oldMap);
        //commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
        //CPQ_TriggerQuoteLineHelper.updateReserveFundOnQuote(newList, oldMap);
        CPQ_TriggerQuoteLineHelper.createUpdateResellerBilling(newList, oldMap);
        CPQ_TriggerQuoteLineHelper.handleAmendment(newList, oldMap);
        CPQ_TriggerQuoteLineHelper.updatePaidStartDate(newList,oldMap, false);
        CPQ_TriggerQuoteLineHelper.updateMaxDiscount(newList, oldMap);
       //CPQ_TriggerQuoteLineHelper.amendmentDownsellRemove(newList, oldMap);
        //https://birdeye.atlassian.net/browse/BIRD-113294 :: Suresh Naralasetti
       CPQ_TriggerQuoteLineHelper.updateRenewalSubtype(newList, oldMap);
        //https://birdeye.atlassian.net/browse/BIRD-126698 :: Suresh Naralasetti
       CPQ_TriggerQuoteLineHelper.updateUpsellSubtype(newList, oldMap);
    }

}