/**
 * @description       : Execute the after delete trigger action.
 * @author            : Suresh Naralasetti
 * @group             : BizzApps
 * @last modified on  : 01-02-2025
 * @last modified by  : Suresh Naralasetti
**/
public class TAF_QuoteLine_AfterDelete implements TriggerAction.AfterDelete {

    public void afterDelete(List<SBQQ__QuoteLine__c> oldList){
        Map<Id, SBQQ__QuoteLine__c> oldMap = new Map<Id, SBQQ__QuoteLine__c>(oldList);
        
        //https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
        CPQ_TriggerQuoteLineHelper.updatePilotonQuoteOnDelete(oldList);
        CPQ_TriggerQuoteLineHelper.updatePaidStartDate(oldList,null, false);
         CPQ_TriggerQuoteLineHelper.updateMaxDiscount(null, oldMap);
        //https://birdeye.atlassian.net/browse/BIRD-113294 :: Suresh Naralasetti
        CPQ_TriggerQuoteLineHelper.updateRenewalSubtype(oldList, null);
        //https://birdeye.atlassian.net/browse/BIRD-126698 :: Suresh Naralasetti
        CPQ_TriggerQuoteLineHelper.updateUpsellSubtype(oldList, null);
    }

}