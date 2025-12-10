trigger CPQ_QuoteTrigger on SBQQ__Quote__c (before insert,before update,after insert, after update, after delete) {
    
    if(!CPQ_QuoteTriggerHandler.skipCPQQuoteTrigger){
        
        if (Trigger.isBefore && Trigger.isInsert){
            CPQ_QuoteTriggerHandler.updateQuoteSbqqBillingFrequency(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuotePricebook(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateMigratedRenewalQuote(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteFieldSet(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.EntShowValidation(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteEndDate(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateRenewalStartDate(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleSpecialTerm(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleBeforeInsertOppLine(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateDatesOnExtendOptOut(Trigger.new,Trigger.oldMap );
            CPQ_QuoteTriggerHandler.handleExtendQuotePrimary(Trigger.new,Trigger.oldMap );
        }
        
        if (Trigger.isBefore && Trigger.isUpdate){
            
            CPQ_QuoteTriggerHandler.updateQuoteSbqqBillingFrequency(Trigger.new,Trigger.oldMap);
            //CPQ_QuoteTriggerHandler.voidApprovalsRequired(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteFieldSet(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteEndDate(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.EntShowValidation(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateAmendedQuoteStartDate(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateRenewalStartDate(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.restrictBackwardStageOnQuote(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleSpecialTerm(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleBeforeUpdate(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuotePricebook(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteStatusOnApproval(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateOnPrimaryQuoteChangeCurrency(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateDatesOnExtendOptOut(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.validateQuoteShowComponentPricing(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleExtendQuotePrimary(Trigger.new,Trigger.oldMap );
            
        }
        
        if (Trigger.isAfter && Trigger.isInsert) {
            CPQ_QuoteTriggerHandler.UpdateOpportunityFields(Trigger.newMap,Trigger.oldMap,'afterInsert');
            CPQ_QuoteTriggerHandler.SetupforSelfAmend(Trigger.new,Trigger.oldMap,'afterInsert');
            CPQ_QuoteTriggerHandler.updateCongaTableName(Trigger.new, Trigger.oldMap);
            //CPQ_QuoteTriggerHandler.updateOppApprovalStatus(Trigger.newMap,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleDownsell(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteOnManualDSR(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleAfterInsertUpdatePricebook(Trigger.new);
            CPQ_QuoteTriggerHandler.handleExtendQuoteOptOut(Trigger.new);
        }
        
        if (Trigger.isAfter && Trigger.isUpdate) { 
            //CPQ_QuoteTriggerHandler.updateOppDocusign(Trigger.newMap,Trigger.oldMap);
            //CPQ_QuoteTriggerHandler.updateOppApprovalStatus(Trigger.newMap,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.UpdateOpportunityFields(Trigger.newMap,Trigger.oldMap,'afterUpdate');
            CPQ_QuoteTriggerHandler.SetupforSelfAmend(Trigger.new,Trigger.oldMap,'afterUpdate');
            CPQ_QuoteTriggerHandler.updateQuoteKpiFields(Trigger.new, Trigger.oldMap);
            //CPQ_QuoteTriggerHandler.updateQuoteApprovals(Trigger.new, Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateCongaTableName(Trigger.new, Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updatePaymentStartDate(Trigger.new, Trigger.oldMap);
            //CPQ_QuoteTriggerHandler.updateQuoteLineBillingFrequency(Trigger.new, Trigger.oldMap);
            //    CPQ_QuoteTriggerHandler.updateDSRResolvedForManualContract(Trigger.new, Trigger.oldMap);
            CPQ_QuoteTriggerHandler.processPrimaryQuotes(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.updateQuoteOnManualDSR(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.selfamendUpdateOpportunity(Trigger.new,Trigger.oldMap);
            CPQ_QuoteTriggerHandler.handleExtendQuoteOptOut(Trigger.new);
        }
        
        // Changes start for BIRD-139570 - Navy
        
        if(Trigger.isAfter && Trigger.isDelete){
            CPQ_QuoteTriggerHandler.deleteOpptyLineItems(Trigger.oldMap);
        }
        // Changes end for BIRD-139570 - Navy
        Log.get().publish();
        
    }
}