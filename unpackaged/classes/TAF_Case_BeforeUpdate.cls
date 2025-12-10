/**
* @description       : Execute Before Update actions.
* @author            : Ravi
* @group             : Bizapps
* @last modified on  : 04-19-2023
* @last modified by  : Ravi
**/
public class TAF_Case_BeforeUpdate implements TriggerAction.BeforeUpdate {
    public static Boolean isEnabled = true;
    
    public void beforeUpdate(List<Case> newList, List<Case> oldList){
        if(TAF_Case_BeforeUpdate.isEnabled){
            Map<Id, Case> oldMap = new Map<Id, Case>(oldList);
            Map<Id, Case> newMap  = new Map<Id,Case>(newList); 
            
            List<Case> updateCasesList  = new List<Case>();
            
            for(Case ca : newList){
                if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(ca.Id) == 1){
                    updateCasesList.add(ca);
                }
            }
            
            if(!updateCasesList.isEmpty()){
                CaseTriggerHandler.updateSetBusinesHours(newList,oldMap,true);
                //Added as part of BIRDEYE-103306
                CaseTriggerHandler.OnCaseCloseUpdateAdoptionScore(newList,oldMap);
                CaseTriggerHandler.updateChurnData(newList, oldMap);
            }
            
            CaseTriggerHandler.updateCaseInfoAsInvalid(newList);
            CaseTriggerHandler.updateResolvedDateTime(newList,oldMap);
            CaseInvalidQAutoClose.autoCloseCasesInvalid(newList, oldMap);
            CaseTriggerHandler.assignCaseToActiveUserIfReopened(newList,oldMap,newMap); 
            //CaseTriggerHandler.reopenCaseAndSendEmail(newList, oldMap,newMap); 
            CaseTriggerHandler.AwaitingCustomersNotification(newList, oldMap);
            CaseTriggerHandler.OnChangeCaseStrikeValue(newList,oldMap); 
            CaseTriggerHandler.updateautomationflag(newList,oldMap);
            CaseTriggerHandler.changeOwnerFromRetentionTeam(newList, oldMap);
            CaseTriggerHandler.onCancelCaseCreationValidation(newList, oldMap);
            // CaseTriggerHandler.assignCaseUsingRoundRobin(newList, newMap, oldList, oldMap);//BIRDEYE-153307 Changes - Navy
            CaseTriggerHandler.calculateStatusDuration(newList, oldMap);
        }
    }
}