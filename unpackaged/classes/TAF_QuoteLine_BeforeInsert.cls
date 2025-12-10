/**
 * @description       : Execute the before insert trigger action.
 * @author            : Suresh Naralasetti
 * @group             : BizApps
 * @last modified on  : 01-02-2025
 * @last modified by  : Suresh Naralasetti
**/
public class TAF_QuoteLine_BeforeInsert implements TriggerAction.BeforeInsert {
	
    public void beforeInsert(List<SBQQ__QuoteLine__c> newList){
        System.debug('TAF_QuoteLine_BeforeInsert beforeInsert is Called');
        
       CPQ_TriggerQuoteLineHelper.updateCPQBundleIncluded(newList,null);
       CPQ_TriggerQuoteLineHelper.updateFreeTrialDates(newList,null);
       CPQ_TriggerQuoteLineHelper.calculateDiscountPercentage(newList,null);
       CPQ_TriggerQuoteLineHelper.updatePremiumTypeAddons(newList,null);
       CPQ_TriggerQuoteLineHelper.setPriorQuantity(newList,null);
       CPQ_TriggerQuoteLineHelper.onCustomPriorExtend(newList);
     //CPQ_TriggerQuoteLineHelper.amendmentDownsellRemove(newList, oldMap);
     //CPQ_TriggerQuoteLineHelper.updatePaymentQuantity(newList,null);
    }
}