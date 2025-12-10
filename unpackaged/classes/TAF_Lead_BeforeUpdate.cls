public class TAF_Lead_BeforeUpdate implements TriggerAction.BeforeUpdate{
    public void BeforeUpdate(List<Lead> newList, List<Lead> oldList){
        try{
            Map<Id,Lead> oldMap = new Map<Id,Lead>(oldList);
            List<Lead> leadList = new List<Lead>();
            set<Id> optyIdsSet = new Set<Id>();
            for(Lead newLead: newList){
                
                if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(newLead.Id) == 1){
                    leadList.add(newLead);
                    LeadTriggerHandler_New.updateSalesSegment(newLead, oldMap.get(newLead.Id));
                    LeadTriggerHandler_New.updateLeadInfo(newLead, oldMap.get(newLead.Id));
                    //LeadTriggerHandler_New.updateLeadLandLineTexting(newLead, oldMap.get(newLead.Id));
                    //LeadTriggerHandler_New.beforeUpdateBusinessRules(newLead, oldMap.get(newLead.Id));
                    //LeadTriggerHandler_New.assignedDateRepOnOwnerChange(newLead, oldMap.get(newLead.Id));
                    LeadTriggerHandler_New.SetSkipDuplicateRuleField(newLead);
                    //LeadTriggerHandler_New.UpdateLeadStage(newLead, oldMap.get(newLead.Id));
                    LeadTriggerHandler_New.updateMQLDateTime(newLead, oldMap.get(newLead.Id));
                //    LeadTriggerHandler_New.updateDowngradeCounter(newLead, oldMap.get(newLead.Id));
                }
                LeadTriggerHandler_New.beforeUpdateBusinessRules(newLead, oldMap.get(newLead.Id));
            //    LeadTriggerHandler_New.assignedDateRepOnOwnerChange(newLead, oldMap.get(newLead.Id));
                //LeadTriggerHandler_New.UpdateLeadStage(newLead, oldMap.get(newLead.Id));
                LeadTriggerHandler_New.updateRetentionScore(newLead,oldMap.get(newLead.Id));
                
                if(oldMap.get(newLead.Id).IsConverted <> newLead.IsConverted && newLead.IsConverted && newLead.ConvertedOpportunityId <> null){
                    optyIdsSet.add(newLead.ConvertedOpportunityId);
                }
            }
            if(!leadList.isEmpty()){
                LeadTriggerHandler_New.LeadReassignReasonAndNotes(newList, oldList, oldMap);
                LeadTriggerHandler_New.updateDomainName(newList, oldMap);
                //LeadTriggerHandler_New.beforeInsertUpdateLeadType(newList, oldMap);
                LeadTriggerHandler_New.LeadActivityReports(newList, oldList, oldMap);
                //BIRD-12277
                //LeadTriggerHandler_New.updateChannelOnCampaignFieldUpdateOnLead(newList,oldMap);
            }
            UtilityClass.updatChannelForDowngradedReMQLedLead(newList, oldMap);
            if(optyIdsSet.size() > 0){
                //LeadTriggerHandler_New.updateLeadStageAfterConvert(optyIdsSet, newList);
            }           
           
            
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('LeadTriggerBeforeInsert.BeforeUpdate\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }
}