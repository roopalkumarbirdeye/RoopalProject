/**
 * @description       : Execute After delete actions.
 * @author            : Ravi
 * @group             : Bizapps
 * @last modified on  : 04-24-2023
 * @last modified by  : Ravi
**/
public class TAF_Case_AfterDelete implements TriggerAction.AfterDelete {

    public void afterDelete(List<Case> oldList){
        Map<Id, Case> oldMap = new Map<Id, Case>(oldList);
        CalculateNPSCaseTriggerHelper.runCaseTrigger(oldList,null, 'Case');        
        //Added as part of BIRDEYE-112037
        CaseTriggerHandler.updateAccOpenChargeBackField(null,oldMap,'delete');
        CaseTriggerHandler.NPSaverage(oldList, oldMap);
    }
}