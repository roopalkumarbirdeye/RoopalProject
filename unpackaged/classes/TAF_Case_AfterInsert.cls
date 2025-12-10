/**
* @description       : Execute the after insert trigger action.
* @author            : Ravi
* @group             : BizzApps
* @last modified on  : 02-06-2023
* @last modified by  : Ravi
**/
public class TAF_Case_AfterInsert implements TriggerAction.AfterInsert{
    
    public void afterInsert(List<Case> newList){ 
        CaseTriggerHandler.NPSaverage(newList, null);
        CaseTriggerHandler.updateAccOpenChargeBackField(newList,null,'Insert');
        CaseTriggerHandler.UpdateAccountLastQBRDate(newList,null);
        caseTriggerHandler.UpdateContactLastNPSScore(newList,null);
        CaseTriggerHandler.AssignCasesUsingAsgnmentRules(newList,null);
        CaseTriggerHandler.updateAccountCancellationFlds(newList,null);
        CaseTriggerHandler.assignCaseUsingRoundRobin(newList,null,null,null);//BIRDEYE-153307 Changes - Navy
        CaseTriggerHandler.notifyCCRep(newList,null);
        CaseTriggerHandler.activateAutoRespRule(newList);
        CaseTriggerHandler.updateSetBusinesHours(newList,null,false);        
        CalculateNPSCaseTriggerHelper.runCaseTrigger(newList,null,'Case');
        if(label.STOPCaseStatus=='false'){
            //CaseStatusChangeTriggerHandler.OnAfterInsert(newList);
        }
        CaseTriggerHandler.updateCaseOnTalkDeskActivity(newList,null);
        CaseTriggerHandler.updateAccCustomerType(newList,null);
        CaseTriggerHandler.onSuccesPortalURLInsert(newList,null);
        CaseTriggerHandler.retentionHistoryOfCustomer(newList,null);
        CaseTriggerHandler.onCancelCaseCreation(newList, null);
    } 
    
}