public class TAF_Lead_BeforeInsert implements TriggerAction.BeforeInsert{
    public void beforeInsert(List<Lead> newList){
        try{
            Set<String> leadSourceSet = new Set<String>{'Web Lead', 'Inbound Call', 'Live Chat', 'List Upload'};
                
            LeadTriggerHandler_New.beforeInsertBusinessRules(newList);
            for(Lead newLead: newList){
                LeadTriggerHandler_New.updateSalesSegment(newLead, null);
                //LeadTriggerHandler_New.updateLeadLandLineTexting(newLead, null);
                LeadTriggerHandler_New.updateLeadInfo(newLead, null);
            //    LeadTriggerHandler_New.assignedDateRepOnOwnerChange(newLead, null);
                LeadTriggerHandler_New.SetSkipDuplicateRuleField(newLead);
                //LeadTriggerHandler_New.UpdateLeadStage(newLead, null);
                //LeadTriggerHandler_New.UpdateMQLDate(newLead,leadSourceSet);
            }
            
            // Call IndustrySubcategory_Helper
            if(IndustrySubcategory_Helper.subcategoryConfig().Active__c){
                IndustrySubcategory_Helper.defaultIndustryForIntegrationLead(newList);
            }
            //LeadTriggerHandler_New.beforeInsertUpdateLeadType(newList, null);
            LeadTriggerHandler_New.LeadActivityReports(newList, null, null);
            LeadTriggerHandler_New.LeadReassignReasonAndNotes(newList, null, null);
            UtilityClass.updateChannel(newList,'Lead');
            //BIRDEYE-111604
            LeadTriggerHandler_New.updateDomainName(newList, null);
           
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('LeadTriggerBeforeInsert.beforeInsert\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }
}