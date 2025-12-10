public class TAF_Opportunity_BeforeUpdate implements TriggerAction.BeforeUpdate {
    public static boolean isOpportunityTriggerBypass = false;
    public static boolean isbatchRun = false;
    
    public void BeforeUpdate(List<Opportunity> newList, List<Opportunity> oldList){
        Map<Id,Opportunity> oldMap = new Map<Id,Opportunity>(oldList);
        if(TAF_Opportunity_BeforeUpdate.isbatchRun == false)
            OpportunityTriggerHandler_New.updateUpdateMRR(newList,oldMap);
        if(TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass == false){
            try{
                //Map<Id,Opportunity> oldMap = new Map<Id,Opportunity>(oldList);
                List<Opportunity> oppList = new List<Opportunity>();
                Set<String> profiles = new Set<String>();
                profiles.addall(Label.Closed_Opp_Update_Profiles.split(','));
                Set<String> userIds = new Set<String>();
                userIds.addall(Label.Closed_Opp_Update_Users.split(','));
                for(Opportunity newOpp: newList){
                    if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(newOpp.Id) == 1){
                        oppList.add(newOpp);
                        OpportunityTriggerHandler_New.updateUserRole(newOpp,oldMap);
                        OpportunityTriggerHandler_New.OpportunityActivityReports(newOpp,oldMap);
                        OpportunityTriggerHandler_New.updatePushCounter(newOpp, oldMap.get(newOpp.Id));
                        OpportunityTriggerHandler_New.lockClosedWonOpp(newOpp,oldMap, profiles, userIds);
                    }
                }
                OpportunityTriggerHandler_New.updateCpqAmountForGlipNotification(newList, oldMap);
              
                OpportunityTriggerHandler_New.updateRenewalSubtype(newList,oldMap);
                OpportunityTriggerHandler_New.UpdateStagePriorValue(newList,oldMap);
                OpportunityTriggerHandler_New.updateFreeMonths(newList);
                
                //      OpportunityTriggerHandler_New.updateOnboardStatusWebCheckoutOpp(newList,oldMap);
                if(!oppList.isEmpty()){
                    //BIRDEYE - 94322 - Sushant -- Start            
                    OpportunityTriggerHandler_New.updateOpportunityTeamForReporting(newList, oldMap);
                    OpportunityTriggerHandler_New.updatepilotstartdate(newList, oldMap);
                    //OpportunityTriggerHandler_New.updateExecLineManager(newList, oldMap);
                    OpportunityTriggerHandler_New.updateStageCompletionDate (newList, oldMap);
                    OpportunityTriggerHandler_New.inserManualRenewalOpportunity(newList,oldMap);
                    Helper_QuotaCredit.opportunityOnboardRepCSM(newList,oldMap);
                    OpportunityTriggerHandler_New.updateOppBusinessType(newList,oldMap);
                    OpportunityTriggerHandler_New.updatePrimaryContactOpportunityFieldFromContactRoles(newList,oldMap);
                    //OpportunityTriggerHandler_New.updateOwnerFunction(newList,oldMap);
                    OpportunityTriggerHandler_New.Updatedocusigncontractdate(newList,oldMap);
                    OpportunityTriggerHandler_New.updateApprovalOnInnovationFeeChange(newList,oldMap);
                    OpportunityTriggerHandler_New.updateSQLACVField(newList,oldMap);
                    OpportunityTriggerHandler_New.updateRetentionScore(newList,oldMap);
                    //pilot
                    // OpportunityTriggerHandler_New.updatePilotOpportunity(newList,oldMap);
                    // BIRD-12349
                    //OpportunityTriggerHandler_New.updateChannelOnCampaignFieldUpdateOnOpportunity(newList,oldMap);
                    OpportunityTriggerHandler_New.sendGeneratedContractOnClosedWon(newList,oldMap);
                    OpportunityTriggerHandler_New.updateCpqFlagOnOpp(newList,oldMap);
                    OpportunityTriggerHandler_New.updatePricebookIdOnCpqOpp(newList,oldMap);
                    OpportunityTriggerHandler_New.updateOppData(newList,oldMap);
                    OpportunityTriggerHandler_New.updateRenewelOppData(newList,oldMap);
                    //OpportunityTriggerHandler_New.updateAutoRenewelOppValidation(newList,oldMap);
                    OpportunityTriggerHandler_New.updateSQLDateTimeForRenewalOpp(newList,oldMap);
                }
                OpportunityTriggerHandler_New.opportunityAtRiskUpdate(newList, oldMap);
                //OpportunityTriggerHandler_New.updateLowQualityDealFlag(newList,oldMap);
                //OpportunityTriggerHandler_New.updateApprovalType(newList,oldMap);
                OpportunityTriggerHandler_New.updateSQLDataOnSQLApproval(newList,oldMap);
                OpportunityTriggerHandler_New.updateSubscriptionDaysOnCpqUpsell(newList,oldMap);
                OpportunityTriggerHandler_New.updateConStartDatetimeCpq(newList,oldMap);
                OpportunityTriggerHandler_New.updateOppNamingConvention(newList,oldMap);
                OpportunityTriggerHandler_New.updateFreeMonthDays(newList,oldMap);
                OpportunityTriggerHandler_New.updateDownsellOnCpq(newList,oldMap);
                //OpportunityTriggerHandler_New.updateNextQtyPriceCpq(newList,oldMap);                

                OpportunityTriggerHandler_New.updateCpqExchangeRate(newList, oldMap);
                //BIRD-87419
                OpportunityTriggerHandler_New.updateOfSALForm(newList, oldMap);
                OpportunityTriggerHandler_New.updateQualifyData(newList, oldMap, true);
                OpportunityTriggerHandler_New.updateSOWRequired(newList,oldMap);
                OpportunityTriggerHandler_New.updateCloseDateOnLost(newList,oldMap);
                OpportunityTriggerHandler_New.updateRedGreenField(newList,oldMap);
                OpportunityTriggerHandler_New.closeLostRenewalOpp2(newList,oldMap);
                OpportunityTriggerHandler_New.setOnboardNotScheduledOnPaidForUS(newList,oldMap);
                 OpportunityTriggerHandler_New.pilotDocusignBeforeUpdate(newList,oldMap);
                OpportunityTriggerHandler_New.updateCloseDateLogic(newList,oldMap);
                if(TAF_Opportunity_BeforeUpdate.isbatchRun == false && !System.isBatch()){
                    OpportunityTriggerHandler_New.updateClosedWonDateTime(newList,oldMap);
                }
                OpportunityTriggerHandler_New.updateOptOutDate(newList,oldMap);
				OpportunityTriggerHandler_New.updateOptOutOnWaiver(newList,oldMap);
                OpportunityTriggerHandler_New.setForecastACVOnOpp(newList,oldMap);
                OpportunityTriggerHandler_New.handleRemovalOnboard(newList,oldMap);
                  OpportunityTriggerHandler_New.updatePreviousPilotMonths(newList, oldMap);
            }catch(exception e){
                batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerBeforeInsert.updateRecordType\n',e.getmessage()+'\n'+e.getStackTraceString() );
            }
        }
    }
}