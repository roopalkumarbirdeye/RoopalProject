/**
 * @description       : Execute the before update trigger action.
 * @author            : Suresh Naralasetti
 * @group             : BizzApps
 * @last modified on  : 01-02-2025
 * @last modified by  : Suresh Naralasetti
**/
public class TAF_QuoteLine_BeforeUpdate implements TriggerAction.BeforeUpdate {
    
	public void beforeUpdate(List<SBQQ__QuoteLine__c> newList, List<SBQQ__QuoteLine__c> oldList){
        System.debug('Executed TAF_QuoteLine_BeforeUpdate');
        Map<Id, SBQQ__QuoteLine__c> oldMap = new Map<Id, SBQQ__QuoteLine__c>(oldList);
        Map<Id, SBQQ__QuoteLine__c> newMap  = new Map<Id,SBQQ__QuoteLine__c>(newList); 
        
        CPQ_TriggerQuoteLineHelper.updateFreeTrialDates(newList,null);
        CPQ_TriggerQuoteLineHelper.calculateDiscountPercentage(newList, oldMap);
        CPQ_TriggerQuoteLineHelper.updatePremiumTypeAddons(newList,oldMap);
        CPQ_TriggerQuoteLineHelper.setPriorQuantity(newList,oldMap);
         CPQ_TriggerQuoteLineHelper.checkAndUpdatePilotManual(newList,oldMap);
       //  CPQ_TriggerQuoteLineHelper.onCustomPriorExtend(newList, oldMap);
      //CPQ_TriggerQuoteLineHelper.amendmentDownsellRemove(newList, oldMap);
      //CPQ_TriggerQuoteLineHelper.updatePaymentQuantity(newList,null);
    }
}