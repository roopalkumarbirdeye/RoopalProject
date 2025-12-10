/**
 * @description       : Execute the before insert trigger action.
 * @author            : Ravi
 * @group             : BizApps
 * @last modified on  : 04-19-2023
 * @last modified by  : Ravi
**/
public class TAF_Case_BeforeInsert implements TriggerAction.BeforeInsert {
    public static boolean isTestRunOldTriger = false;
    public void beforeInsert(List<Case> newList){
        CaseTriggerHandler.removeJIRAId(newList);
        CaseTriggerHandler.updateCaseInfoAsInvalid(newList);
        CaseTriggerHandler.updateResolvedDateTime(newList,null);
        CaseTriggerHandler.updateSetBusinesHours(newList,null,true);
        CaseTriggerHandler.setCcRepEmail(newList);
        CaseTriggerHandler.setAutoResponseFlag(newList);
        CaseTriggerHandler.setCaseTypeAndCategory(newList);
        CaseTriggerHandler.assignCaseOwnerToTCSM(newList, null);
        CaseTriggerHandler.clearCESAndNPSScoreOnCloneCase(newList);
        CaseTriggerHandler.updateChurnData(newList, null);
        CaseTriggerHandler.OnCaseCloseUpdateAdoptionScore(newList, null);
        CaseTriggerHandler.changeOwnerFromRetentionTeam(newList, null);
        CaseTriggerHandler.onCancelCaseCreationValidation(newList, null);
        //CaseTriggerHandler.assignCaseUsingRoundRobin(newList,null,null,null);//BIRDEYE-153307 Changes - Navy
        CaseTriggerHandler.setInitialStatusStartTime(newList, null);
    }
}