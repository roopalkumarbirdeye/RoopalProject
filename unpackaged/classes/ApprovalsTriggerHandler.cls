public class ApprovalsTriggerHandler {
	public static boolean runApprovalRequiredOnQuote = false;    
    public static void updateApprovalsRequiredOnQuote(List<sbaa__Approval__c> triggerNew, Map<Id,sbaa__Approval__c> oldMap){
        Set<String> quotesIds = new Set<String>();
        List<sbaa__Approval__c> approvals = new List<sbaa__Approval__c>();
        List<SBQQ__Quote__c> updateQuotes= new List<SBQQ__Quote__c>();
        Map<String, String> mapQuoteToApproval = new Map<String,String>();
        try{
            for(sbaa__Approval__c app : triggerNew){
                if(app.Quote__c != null){
                    quotesIds.add(app.Quote__c);
                }
            }
            if(quotesIds.size() > 0){
                Datetime nowTime = System.now().addseconds(-10);
                approvals = [SELECT Id, Quote__c,sbaa__Rule__c, sbaa__Rule__r.Approval_Description__c  FROM sbaa__Approval__c where Quote__c =:quotesIds AND createddate >=: nowTime order by sbaa__ApprovalStep__c];
                for(sbaa__Approval__c app : approvals){
                    if(mapQuoteToApproval.containsKey(app.Quote__c)){
                        mapQuoteToApproval.put(app.Quote__c, mapQuoteToApproval.get(app.Quote__c)+'\n'+app.sbaa__Rule__r.Approval_Description__c);
                    }
                    else{
                        mapQuoteToApproval.put(app.Quote__c, app.sbaa__Rule__r.Approval_Description__c);
                    }
                }
                if(!mapQuoteToApproval.isEmpty()){
                    for(String key : mapQuoteToApproval.keySet()){
                        SBQQ__Quote__c rec = new SBQQ__Quote__c();
                        rec.Id = key;
                        rec.Approvals_Required__c = mapQuoteToApproval.get(key);
                        updateQuotes.add(rec);
                    }
                    update updateQuotes;
                }
            }
		}
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('ApprovalsTriggerHandler.updateApprovalsRequiredOnQuote',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().publish(ex, 'ApprovalsTriggerHandler.updateApprovalsRequiredOnQuote');
        } 
    }

    public static void trackApprovalDurations(List<sbaa__Approval__c> newList, Map<Id, sbaa__Approval__c> oldMap) {
        for (sbaa__Approval__c newRec : newList) {
            sbaa__Approval__c oldRec = oldMap != null ? oldMap.get(newRec.Id) : null;
            
            Boolean statusChanged = oldRec == null || (oldRec.sbaa__Status__c != newRec.sbaa__Status__c);
            
            if (statusChanged) {
                Datetime currentTime = System.now();
                Long durationInMillis = 0;
                Decimal hours = 0;
                String logEntry = null;
                List<sbaa__Approval__c> oldRejectedApprovals = [SELECT Id,TAT__c, sbaa__Status__c, Rejected_Timestamp__c FROM sbaa__Approval__c WHERE sbaa__Status__c = 'Rejected'  and sbaa__ApprovalStep__c  = :newRec.sbaa__ApprovalStep__c  and Quote__c = :newRec.Quote__c  ];
                
                
                
                if (newRec.sbaa__Status__c == 'Requested' && newRec.Requested_Timestamp__c == null) {
                    newRec.Requested_Timestamp__c = currentTime;
                } else if (newRec.sbaa__Status__c == 'Approved' && newRec.Approved_Timestamp__c == null) {
                    newRec.Approved_Timestamp__c = currentTime;
                }else if (newRec.sbaa__Status__c == 'Rejected' && newRec.Rejected_Timestamp__c == null) {
                    newRec.Rejected_Timestamp__c = currentTime;
                }
                
                
                if (oldRec != null && oldRec.sbaa__Status__c != null) {
                    
                    if (newRec.sbaa__Status__c == 'Approved' && oldRec.Requested_Timestamp__c != null) {
                        durationInMillis = currentTime.getTime() - oldRec.Requested_Timestamp__c.getTime();
                        hours = Decimal.valueOf(durationInMillis) / (1000 * 60 * 60);
                        newRec.Requested_to_Approved_Duration__c = hours.setScale(2);
                        newRec.TAT__c = newRec.Requested_to_Approved_Duration__c;
                        newRec.TAT_Minute__c = (newRec.TAT__c * 60).setScale(2);
                    }
                    
                    else if (newRec.sbaa__Status__c == 'Rejected' && oldRec.Requested_Timestamp__c != null) {
                        durationInMillis = currentTime.getTime() - oldRec.Requested_Timestamp__c.getTime();
                        hours = Decimal.valueOf(durationInMillis) / (1000 * 60 * 60);
                        newRec.Requested_to_Rejected_Duration__c = hours.setScale(2);
                        newRec.TAT__c = newRec.Requested_to_Rejected_Duration__c;
                        newRec.TAT_Minute__c = (newRec.TAT__c * 60).setScale(2);
                    }
                    if(oldRejectedApprovals.size()>0 && newRec.sbaa__Status__c =='Approved'){
                        Decimal totalRejectedTat = 0;
                        for(sbaa__Approval__c rejectedRecord : oldRejectedApprovals){
                            //totalRejectedTat = totalRejectedTat +rejectedRecord.TAT__c;
                            totalRejectedTat = totalRejectedTat + ((rejectedRecord.TAT__c == null) ? 0 : rejectedRecord.TAT__c);
                        }                        
                        Decimal avgTat = newRec.TAT__c = (totalRejectedTat + newRec.TAT__c)/2;
                        newRec.TAT__c = avgTat.setScale(2);
                        newRec.TAT_Minute__c = (newRec.TAT__c * 60).setScale(2);
                    }
                }
            }
        }
    }

}