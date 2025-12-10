public without sharing class ClosedWonOppEventTriggerHandler {
    public static void closedWonOpp(List<ClosedWonOpp__e> listLogEvent){
        SET<Id> oppIdSet = new Set<Id>();
        List<Opportunity> updateOppList = new List<Opportunity>();
        for (ClosedWonOpp__e event : listLogEvent) {
            if (event.Opportunity_Id__c != null) {
                oppIdSet.add(event.Opportunity_Id__c);
            }
        }
        if(oppIdSet.size() > 0){
            for(Opportunity oppRec: [Select Id,StageName From Opportunity where Id IN :oppIdSet and isClosed = false]){
                oppRec.StageName = 'Closed Won';
                updateOppList.add(oppRec);
            }
            try {
                update updateOppList;
            }catch (DmlException dmlex) {for (Integer i = 0; i < dmlex.getNumDml(); i++) {Log.get().publish(dmlex.getDmlMessage(i),'ClosedWonOppEventTriggerHandler.closedWonOpp',String.valueOf(updateOppList[i].Id));batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > ClosedWonOppEventTriggerHandler.closedWonOpp\n SMB Opportunity Id('+String.valueOf(updateOppList[i].Id)+') Not Close Won Because :\n',dmlex.getmessage()+'\n'+dmlex.getStackTraceString());}}
        }
    }
}