/**
 * @description       : Execute After UnDelete actions.
 * @author            : Ravi
 * @group             : Bizapps
 * @last modified on  : 04-19-2023
 * @last modified by  : Ravi
**/
public class TAF_Case_AfterUnDelete implements TriggerAction.AfterUndelete {

    public void afterUndelete(List<Case> newList){
        CalculateNPSCaseTriggerHelper.runCaseTrigger(newList,null, 'Case');
        CaseTriggerHandler.NPSaverage(newList, null);
        
        //Added as part of BIRDEYE-112037
        CaseTriggerHandler.updateAccOpenChargeBackField(newList,null,'undelete');
    }
}