/**
* @description       : Excute After Update actions
* @author            : Ravi
* @group             : Bizapps
* @last modified on  : 02-06-2023
* @last modified by  : Ravi
**/
public class TAF_Case_AfterUpdate implements TriggerAction.AfterUpdate {
    public static Boolean isEnabled = true;
    
    public void afterUpdate(List<Case> newList, List<Case> oldList) {
        if (TAF_Case_AfterUpdate.isEnabled) {
            System.debug('after update>>');
            
            List<Case> caseList = new List<Case>();
            List<Id> contactIds = new List<Id>();
            Map<Id, Case> newMap  = new Map<Id,Case>(caseList);
            Map<Id, Case> oldMap = new Map<Id, Case>(oldList);
            for(Case objCase : newList){			
                if(objCase.Reason<>null && objCase.IsClosed && objCase.contactId != null && objCase.Reason.equals('2-week Checkin')){
                    System.debug('In If---'+objCase.contactId);
                    contactIds.add(objCase.contactId);
                }
                
                //each record execute only once.
                if (TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(objCase.Id) == 1 ) {                  
                    caseList.add(objCase);
                    /*if(objCase.Reason<>null && objCase.IsClosed && objCase.contactId != null && objCase.Reason.equals('2-week Checkin')){
contactIds.add(objCase.contactId);
}*/
                }
            }
            
            if(!newList.isEmpty()){
                
                //Added as part of BIRDEYE-112037
                CaseTriggerHandler.updateAccOpenChargeBackField(newList,oldMap,'Update');
                CaseTriggerHandler.UpdateContactLastNPSScore(newList,oldMap);
                
                if(!system.isbatch()){
                    
                    if(CheckRecursive.runOnce())
                    {
                        //sync SFDC changes to JIRA
                        CaseTriggerHandler.SyncJIRAwithSFDC(newList,oldMap);   
                        
                        // Call Check in api for Closed case : added 26 Oct 2018 for promoters
                        if(CaseTriggerHandler.caseCheckinConfig().Case_CheckIn__c){ // To Verify if check-in feature allowed or not for closed cases.
                            CaseTriggerHandler.closedCaseCheckIn(newList,oldMap);
                        }
                        // End closed case check api call out                
                        
                    }
                }
                if(!CaseTriggerHandler.isSelfOnboard ){
                    CaseTriggerHandler.setCCRepForSelfOnboarded(newList,oldMap);
                }                        
                CaseTriggerHandler.EmailToOwnerManager(newList, newMap, oldMap);
                CaseTriggerHandler.reOpenCaseCounter(newList,oldMap);
                CaseTriggerHandler.updateAccountOnboardStatus(newList,oldList);
                CaseTriggerHandler.onCancelCaseCreation(newList, oldMap);
                CaseTriggerHandler.updateRetentionCategory(newList, oldMap);
                
                CalculateNPSCaseTriggerHelper.runCaseTrigger(newList,oldMap,'Case');
                if(label.STOPCaseStatus=='false'){
                    //CaseStatusChangeTriggerHandler.OnAfterUpdate(newList, oldMap);
                }
            }
            if(!caseList.isEmpty()){
                CaseTriggerHandler.NPSaverage(newList, oldMap);
                CaseTriggerHandler.UpdateAccountLastQBRDate(newList,oldMap);
            }
            CaseTriggerHandler.updateAccCustomerType(newList, oldMap);
            
            if(!contactIds.isempty())
            {
                CaseTriggerHandler.onAfterUpdate(contactIds);
            }
            System.debug('CaseTriggerHandler.haveIRunAlready>>'+CaseTriggerHandler.haveIRunAlready);
            if( !CaseTriggerHandler.haveIRunAlready ){
                //CaseTriggerHandler.updateAccountQBRDates(newList,oldMap);
                CaseTriggerHandler.updateAccIntegrationStatus(newList,oldMap);            
                CaseTriggerHandler.updateAccountCancellationFlds(newList,oldMap);  
                CaseInvalidQAutoClose.autoCloseCaseCommentInvalid(newList, oldMap);
                CaseTriggerHandler.assignCaseUsingRoundRobin(newList, newMap, oldList, oldMap);//BIRDEYE-153307 Changes - Navy
                CaseTriggerHandler.createDCORcase(newList, oldMap, newMap); 
            }
            
            // Call Survey Checkin API for case closure survey
            if(!System.isbatch() && !System.isfuture()){ 
                CaseTriggerHandler.onUpdatesendSurvey(newList,oldMap);
                CaseTriggerHandler.retentionHistoryOfCustomer(newList,oldMap);
            }
        }
    }
}