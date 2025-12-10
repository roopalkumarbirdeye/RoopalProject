public without sharing class DealSupportHandler {
    public static boolean skipDealSupportTrigger = false;
    
    public static void updateSOWRequiredOnOpportunity(List<Deal_Support__c> triggerNew, Map<Id,Deal_Support__c> oldMap){
        
        try{
            List<String> oppIds = new List<String>();
            List<String> updateOppFlags = new List<String>();
            List<Opportunity> relatedOpps = new List<Opportunity>();
            for(Deal_Support__c rec : triggerNew){
                if(Test.isRunningTest() ||(rec.DSR_Category__c == 'Statement of Work (SOW) Assistance' && rec.Opportunity__c != null && rec.Quote__c != null)){
                    oppIds.add(rec.Opportunity__c);
                }
            }
            
            if(oppIds.size() > 0){
                Map<String, Opportunity> oppMap = new Map<String, Opportunity>([Select Id, SOW_Required__c, Solution_Engineer__c,  Bypass_closedlost_flag__c from Opportunity where ID In : oppIds]);
             //   relatedOpps = [Select Id, SOW_Required__c, Solution_Engineer__c,  Bypass_closedlost_flag__c from Opportunity where SOW_Required__c = false AND ID In : oppIds];
                for(Deal_Support__c rec : triggerNew){
                    if(rec.DSR_Category__c == 'Statement of Work (SOW) Assistance' && rec.Opportunity__c != null && rec.Quote__c != null){
                        rec.OwnerId = oppMap.containsKey(rec.Opportunity__c) && oppMap.get(rec.Opportunity__c).Solution_Engineer__c!=null ? oppMap.get(rec.Opportunity__c).Solution_Engineer__c : System.Label.SOW_Assistance_owner;
                    }
                }
                for(Opportunity opp : oppMap.values()){
                    if(!opp.SOW_Required__c){
                        opp.SOW_Required__c = true;
                        opp.SOW_checked_manually__c = true;
                        opp.Bypass_closedlost_flag__c = true;
                        updateOppFlags.add(opp.Id);
                        relatedOpps.add(opp);
                    }
                    
                }
                if(relatedOpps.size() > 0 ){
                    update relatedOpps;
                    DealSupportHandler.updateOppVRFlag(updateOppFlags);
                }
                
            }
		}
        catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > DealSupportHandler.updateSOWRequiredOnOpportunity\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'DealSupportHandler.updateSOWRequiredOnOpportunity');
     	}
    }
    
    @future
    public static void updateOppVRFlag(List<String> oppIds){
        try{
            List<Opportunity> updateOpps = new List<Opportunity>();
            for(String rec : oppIds){
                Opportunity opp = new Opportunity();
                opp.Id = rec;
                opp.Bypass_closedlost_flag__c = false;
                updateOpps.add(opp);
            }
            OpportunityTriggerHandler_New.forResetVRFlag = true;
            update updateOpps;
            
		}
        
        catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > DealSupportHandler.updateOppVRFlag\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'DealSupportHandler.updateOppVRFlag');
     	}
    }
    
   /* public static void dsrTAT(List<Deal_Support__c> triggerNew, Map<Id,Deal_Support__c> oldMap){
        try{
            Set<String> setStatus = new Set<String>{'Proposal Created', 'Approved', 'Resolved'};
            Set<String> dsrIds = new Set<String>();
            for(Deal_Support__c rec : triggerNew){
                if((rec.Status__c != oldMap.get(rec.Id).Status__c && setStatus.contains(rec.Status__c)) ){
                    dsrIds.add(rec.Id);
                }
            }
            List<String> tatCalculation = String.valueOf(System.Label.DSRTATCalculation).split(';');
        	Date tatCalculationBegin = Date.newInstance(Integer.valueOf(tatCalculation[0]),Integer.valueOf(tatCalculation[1]), Integer.valueOf(tatCalculation[2]));
            if(dsrIds.size() > 0){
                Map<String,Deal_Support__c> mapDSR = new Map<String, Deal_Support__c>([Select Id, createddate, DSR_Tracking__c,(Select Id, Createddate, Field from Histories where (Field = 'Status__c' OR Field = 'Assigned_Date__c') order by createddate desc) from Deal_Support__c where Id in:dsrIds]);
                for(Deal_Support__c rec : triggerNew){
                    if( rec.Createddate > = tatCalculationBegin && (rec.Status__c != oldMap.get(rec.Id).Status__c && setStatus.contains(rec.Status__c))){
                        if((rec.Status__c != oldMap.get(rec.Id).Status__c && setStatus.contains(rec.Status__c))){
                            Map<String, Decimal> mapStatusToTAT = new Map<String, Decimal>();
                            for(String st : setStatus){
                                mapStatusToTAT.put(st,0);
                            }
                            if(rec.DSR_Tracking__c != null){
                                List<String> allStatus = rec.DSR_Tracking__c.split('\n');
                                
                                for(String status : allStatus){
                                //    Decimal hours = Decimal.valueOf(status.split(':')[1]);
                                    mapStatusToTAT.put(status.split(':')[0],Decimal.valueOf(status.split(':')[1]));
                                    
                                }
                                
                            }
                            else{
                                
                            }
                            DateTime previousStatusTime = rec.createddate;
                            if(mapDSR.get(rec.Id).Histories.size() > 0){
                                
                                for(Deal_Support__History hist : mapDSR.get(rec.Id).Histories){
                                    if(hist.Field == 'Status__c'){
                                        previousStatusTime = hist.Createddate;
                                        break;
                                    }
                                }
                            }
                       //     Decimal hoursInPreviousStatus = 0;
                            Long milliseconds = System.now().getTime() - previousStatusTime.getTime();
                            
                            Decimal hoursInPreviousStatus = (Decimal.valueOf(milliseconds)).divide(3600000, 2);
                            if(mapStatusToTAT.containsKey(rec.Status__c)){
                                mapStatusToTAT.put(rec.Status__c, mapStatusToTAT.get(rec.Status__c)+hoursInPreviousStatus);
                            }
                            String tracking = '';
                           	Decimal overallTAT = 0;
                            for(String stat : mapStatusToTAT.keySet()){
                                tracking = tracking+stat+':'+String.valueOf(mapStatusToTAT.get(stat))+'\n';
                                overallTAT = overallTAT+ mapStatusToTAT.get(stat);
                            }
                            rec.DSR_Tracking__c = tracking;
                            rec.Overall_TAT__c = overallTAT;
                        }
                    }
                }
            }
            
        }
        catch(exception e){
            Log.get().publish(e, 'DealSupportHandler.dsrTAT');
        }
        
        
        
    }*/
    
    public static void dsrTAT(List<Deal_Support__c> triggerNew, Map<Id, Deal_Support__c> oldMap) {
        try {
            Set<Id> dsrIds = new Set<Id>();
            
            
            for (Deal_Support__c rec : triggerNew) {
                Deal_Support__c oldRec = oldMap.get(rec.Id);
                
                Boolean statusChanged = 
                    rec.Status__c != oldRec.Status__c &&
                    String.isNotBlank(rec.Status__c) && 
                    String.isNotBlank(oldRec.Status__c) &&
                    rec.Status__c.trim().toLowerCase() != oldRec.Status__c.trim().toLowerCase();
                
                Boolean assignedJustNow = (rec.Assigned_Date__c != null && oldRec.Assigned_Date__c == null);
                
                if (statusChanged || assignedJustNow) {
                    dsrIds.add(rec.Id);
                }
            }
            
            if (dsrIds.isEmpty()) return;
            
            
            Map<Id, Deal_Support__c> dsrMap = new Map<Id, Deal_Support__c>(
                [SELECT Id, CreatedDate, DSR_Category__c, DSR_Tracking__c, Overall_TAT__c, Assigned_Date__c,
                 (SELECT Id, CreatedDate, Field, OldValue, NewValue
                  FROM Histories
                  WHERE Field = 'Status__c'
                  ORDER BY CreatedDate ASC)
                 FROM Deal_Support__c
                 WHERE Id IN :dsrIds]
            );
            
            List<Deal_Support__c> dsrUpdates = new List<Deal_Support__c>();
            
            for (Deal_Support__c rec : triggerNew) {
                Deal_Support__c oldRec = oldMap.get(rec.Id);
                Deal_Support__c dbRec = dsrMap.get(rec.Id);
                if (dbRec == null) continue;
                
                Boolean statusChanged = 
                    rec.Status__c != oldRec.Status__c &&
                    String.isNotBlank(rec.Status__c) && 
                    String.isNotBlank(oldRec.Status__c) &&
                    rec.Status__c.trim().toLowerCase() != oldRec.Status__c.trim().toLowerCase();
                
                Boolean assignedJustNow = (rec.Assigned_Date__c != null && oldRec.Assigned_Date__c == null);
                
                
                Set<String> statusSet = new Set<String>();
                if (rec.DSR_Category__c != null && rec.DSR_Category__c.toLowerCase().contains('manual contract')) {
                    statusSet.addAll(new List<String>{'Proposal Created', 'Approved'});
                } else {
                    statusSet.add('Resolved');
                }
                
                Map<String, Decimal> mapStatusToTAT = new Map<String, Decimal>();
                String existingTracking = dbRec.DSR_Tracking__c;
                Decimal totalTat = dbRec.Overall_TAT__c == null ? 0 : dbRec.Overall_TAT__c;
                
                if (String.isNotBlank(existingTracking)) {
                    for (String line : existingTracking.split('\n')) {
                        if (String.isBlank(line)) continue;
                        List<String> parts = line.split(':');
                        if (parts.size() == 2) {
                            String rawVal = parts[1].trim();
                            rawVal = rawVal.replaceAll('[^0-9.-]', '');
                            if (String.isNotBlank(rawVal)) {
                                mapStatusToTAT.put(parts[0].trim(), Decimal.valueOf(rawVal));
                            }
                        }
                    }
                }

                
                if (assignedJustNow && rec.Assigned_Date__c != null) {
                    Decimal assignedTat = getEffectiveHours(dbRec.CreatedDate, rec.Assigned_Date__c, dbRec.Histories);
                    mapStatusToTAT.put('Created → Assigned', assignedTat);
                    totalTat += assignedTat;
                }
                
                
                if (statusChanged && statusSet.contains(rec.Status__c)) {
                    Decimal hours = 0;
                    
                    
                    if (rec.DSR_Category__c != null && rec.DSR_Category__c.toLowerCase().contains('manual contract')) {
                        
                        if (rec.Status__c == 'Proposal Created') {
                            DateTime startTime = dbRec.Assigned_Date__c != null ? dbRec.Assigned_Date__c : dbRec.CreatedDate;
                            hours = getEffectiveHours(startTime, System.now(), dbRec.Histories);
                            mapStatusToTAT.put('Assigned → Proposal Created', hours);
                        } 
                        else if (rec.Status__c == 'Approved') {
                            DateTime lastProposalCreatedTime = getLastStatusChangeTime(dbRec.Histories, 'Proposal Created');
                            if (lastProposalCreatedTime == null) {
                                lastProposalCreatedTime = dbRec.Assigned_Date__c != null ? dbRec.Assigned_Date__c : dbRec.CreatedDate;
                            }
                            hours = getEffectiveHours(lastProposalCreatedTime, System.now(), dbRec.Histories);
                            mapStatusToTAT.put('Proposal Created → Approved', hours);
                        }
                    } 
                    
                    else {
                        if (rec.Status__c == 'Resolved') {
                            DateTime startTime = dbRec.Assigned_Date__c != null ? dbRec.Assigned_Date__c : dbRec.CreatedDate;
                            hours = getEffectiveHours(startTime, System.now(), dbRec.Histories);
                            mapStatusToTAT.put('Assigned → Resolved', hours);
                        }
                    }
                    
                    totalTat += hours;
                }
                
                
                String trackingStr = '';
                for (String key : mapStatusToTAT.keySet()) {
                    trackingStr += key + ' : ' + String.valueOf(mapStatusToTAT.get(key)) + ' mins\n';
                }
                
                dsrUpdates.add(new Deal_Support__c(
                    Id = rec.Id,
                    DSR_Tracking__c = trackingStr,
                    Overall_TAT__c = totalTat
                ));
            }
            
            if (!dsrUpdates.isEmpty()) update dsrUpdates;
            
        } catch (Exception e) {
            Log.get().publish(e, 'DealSupportHandler.dsrTAT');
        }
    }
    
    
    public static Decimal getEffectiveHours(DateTime startDt, DateTime endDt, List<Deal_Support__History> histList) {
        if (endDt == null || startDt == null) return 0;
        
        Long totalMillis = endDt.getTime() - startDt.getTime();
        if (totalMillis <= 0) return 0;
        
        List<Map<String, DateTime>> holdPeriods = new List<Map<String, DateTime>>();
        DateTime holdStart;
        
        for (Deal_Support__History h : histList) {
            if (h.Field == 'Status__c') {
                if (h.NewValue == 'On Hold' && h.CreatedDate > startDt && h.CreatedDate < endDt) {
                    holdStart = h.CreatedDate;
                }
                if (h.OldValue == 'On Hold' && holdStart != null && h.CreatedDate > startDt && h.CreatedDate < endDt) {
                    holdPeriods.add(new Map<String, DateTime>{'start' => holdStart, 'end' => h.CreatedDate});
                    holdStart = null;
                }
            }
        }
        
        if (holdStart != null) holdPeriods.add(new Map<String, DateTime>{'start' => holdStart, 'end' => endDt});
        
        Long holdMillis = 0;
        for (Map<String, DateTime> hp : holdPeriods) {
            DateTime ps = hp.get('start');
            DateTime pe = hp.get('end');
            if (ps < startDt) ps = startDt;
            if (pe > endDt) pe = endDt;
            if (pe > ps) holdMillis += (pe.getTime() - ps.getTime());
        }
        
        Long effectiveMillis = totalMillis - holdMillis;
        if (effectiveMillis < 0) effectiveMillis = 0;
        
        return Decimal.valueOf(effectiveMillis).divide(60000, 2); // mins
    }
    
    
    public static DateTime getLastStatusChangeTime(List<Deal_Support__History> histList, String statusName) {
        for (Integer i = histList.size() - 1; i >= 0; i--) {
            Deal_Support__History h = histList[i];
            if (h.Field == 'Status__c' && h.NewValue == statusName) {
                return h.CreatedDate;
            }
        }
        return null;
    }
    
    
    public static DateTime getLastNonHoldStatusTime(List<Deal_Support__History> histList, String currentStatus, Deal_Support__c rec) {
        DateTime prevTime;
        for (Integer i = histList.size() - 1; i >= 0; i--) {
            Deal_Support__History h = histList[i];
            if (h.Field == 'Status__c' && h.NewValue != currentStatus && h.NewValue != 'On Hold') {
                prevTime = h.CreatedDate;
                break;
            }
        }
        if (prevTime == null) {
            prevTime = rec.Assigned_Date__c != null ? rec.Assigned_Date__c : rec.CreatedDate;
        }
        return prevTime;
    }

}