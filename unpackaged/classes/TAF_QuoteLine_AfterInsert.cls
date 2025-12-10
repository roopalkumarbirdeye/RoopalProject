/**
 * @description       : Execute the after insert trigger action.
 * @author            : Suresh Naralasetti
 * @group             : BizzApps
 * @last modified on  : 01-02-2025
 * @last modified by  : Suresh Naralasetti
**/
public class TAF_QuoteLine_AfterInsert implements TriggerAction.AfterInsert {
    
    public void afterInsert(List<SBQQ__QuoteLine__c> newList){ 
        
        //https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
        CPQ_TriggerQuoteLineHelper.updateQuotesRefactor(newList,null);
        //commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
        //CPQ_TriggerQuoteLineHelper.updateSetupFeeOnOpp(newList,oldMap);
        CPQ_TriggerQuoteLineHelper.handleTriggerENT(newList, null);
        //commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
        //CPQ_TriggerQuoteLineHelper.updateReserveFundOnQuote(newList, oldMap);
        CPQ_TriggerQuoteLineHelper.createUpdateResellerBilling(newList, null);
        CPQ_TriggerQuoteLineHelper.handleAmendment(newList, null);
        CPQ_TriggerQuoteLineHelper.updatePaidStartDate(newList,null, false);
         CPQ_TriggerQuoteLineHelper.updateMaxDiscount(newList, null);
      //CPQ_TriggerQuoteLineHelper.amendmentDownsellRemove(newList, oldMap);
        //https://birdeye.atlassian.net/browse/BIRD-113294 :: Suresh Naralasetti
       CPQ_TriggerQuoteLineHelper.updateRenewalSubtype(newList, null);
       //https://birdeye.atlassian.net/browse/BIRD-126698 :: Suresh Naralasetti
       CPQ_TriggerQuoteLineHelper.updateUpsellSubtype(newList, null);
    }
}