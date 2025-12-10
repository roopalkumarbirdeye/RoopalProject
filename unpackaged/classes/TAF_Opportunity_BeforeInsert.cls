public class TAF_Opportunity_BeforeInsert implements TriggerAction.BeforeInsert {
    
    public void beforeInsert(List<Opportunity> newList){
        try{
            OpportunityTriggerHandler_New.updateCampaignsourceForTradeShow(newList);
            if(IndustrySubcategory_Helper.subcategoryConfig().Active__c){
                IndustrySubcategory_Helper.copySubIndustrytoOpportunity(Trigger.New);
            }
            OpportunityTriggerHandler_New.CopySubExpirationDate(newList);
            OpportunityTriggerHandler_New.beforeOppInsert(newList);
            OpportunityTriggerHandler_New.validationOnNewBusiness(newList);
            //OpportunityTriggerHandler_New.updateExecLineManager(newList, null);
            OpportunityTriggerHandler_New.updateStageCompletionDate (newList, null);
            for(Opportunity newOpp: newList){
                OpportunityTriggerHandler_New.updateUserRole(newOpp,null);
                OpportunityTriggerHandler_New.UpdatebusinessContactVR(newOpp);
                OpportunityTriggerHandler_New.OpportunityActivityReports(newOpp,null);
                //OpportunityTriggerHandler_New.updateLeadSource(newOpp);
                OpportunityTriggerHandler_New.updateStageToAlign(newOpp);
            }
            //OpportunityTriggerHandler_New.copyLeadAttProspectAccount(newList);
            OpportunityTriggerHandler_New.updateChannelOnOppCreatedFromAcc(newList);
            //UtilityClass.updateChannel(newList,'Opportunity');
            //BIRDEYE-119533
            OpportunityTriggerHandler_New.updateOptyAttributes(newList);
            
            Helper_QuotaCredit.opportunityOnboardRepCSM(newList,null);
            OpportunityTriggerHandler_New.updateOppBusinessType(newList,null);
            OpportunityTriggerHandler_New.inserManualRenewalOpportunity(newList,null);
            OpportunityTriggerHandler_New.updateCpqAmountForGlipNotification(newList, null);
            OpportunityTriggerHandler_New.updateUpdateMRR(newList,null);
            OpportunityTriggerHandler_New.updatePrimaryContactOpportunityFieldFromContactRoles(newList,null);
            OpportunityTriggerHandler_New.updateOppNamingConvention(newList,null);
            //OpportunityTriggerHandler_New.updateOwnerFunction(newList,null);
            for(Opportunity newOpp: newList){
                OpportunityTriggerHandler_New.updateOppTeam(newOpp);
            }
            OpportunityTriggerHandler_New.restrictOpportunityCreation(newList);
            OpportunityTriggerHandler_New.onCreateUpsellOpp(newList);
            OpportunityTriggerHandler_New.onCreateUpdatePilot(newList);
            //OpportunityTriggerHandler_New.updateLowQualityDealFlag(newList,null);
            OpportunityTriggerHandler_New.updateCpqFlagOnOpp(newList,null);
            OpportunityTriggerHandler_New.updatePricebookIdOnCpqOpp(newList,null);
            OpportunityTriggerHandler_New.updateSubscriptionDaysOnCpqUpsell(newList,null);
            //OpportunityTriggerHandler_New.updateMRRonCancellation(newList,null);
            OpportunityTriggerHandler_New.updateConStartDatetimeCpq(newList,null);
            OpportunityTriggerHandler_New.updateFreeMonthDays(newList,null);
            OpportunityTriggerHandler_New.updatepilotstartdate(newList, null);
            OpportunityTriggerHandler_New.updateDownsellOnCpq(newList, null);
            OpportunityTriggerHandler_New.opportunityAtRiskUpdate(newList, null);
            OpportunityTriggerHandler_New.updateCpqExchangeRate(newList, null);
            OpportunityTriggerHandler_New.updateCpqFlagOwnerChange2(newList,null,'beforeInsert');
            OpportunityTriggerHandler_New.updateQualifyData(newList, null, true);
            OpportunityTriggerHandler_New.updateOppData(newList, null);
            OpportunityTriggerHandler_New.updateCpqRenewalOpp(newList,null);
            OpportunityTriggerHandler_New.updateRedGreenField(newList,null);
	        OpportunityTriggerHandler_New.validateRenewalOpportunities(newList,null);
            OpportunityTriggerHandler_New.updateClosedWonDateTime(newList,null);
            OpportunityTriggerHandler_New.updateRenewelOppData(newList,null);
           OpportunityTriggerHandler_New.updateSQLDateTimeForRenewalOpp(newList,null);
            OpportunityTriggerHandler_New.setForecastACVOnOpp(newList,null);
               OpportunityTriggerHandler_New.updatePreviousPilotMonths(newList, null);
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerBeforeInsert.beforeInsert\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }
}