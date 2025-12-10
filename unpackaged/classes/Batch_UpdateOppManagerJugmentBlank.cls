public class Batch_UpdateOppManagerJugmentBlank implements Database.Batchable<sObject>,Database.Stateful {
    
    public String query{get;set;}
    
    public Batch_UpdateOppManagerJugmentBlank(){
        query='Select Id, Name, Manager_Judgement__c From Opportunity Where isClosed = false and Manager_Judgement__c != null';
        system.debug('Final query->'+query );
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Opportunity> newOpps){
        Set<Id> OppIdSet = new Set<Id>();
        Map<Id,Opportunity> OppIdMap = new Map<Id, Opportunity>();
        List<Opportunity> OppUpdateList = new List<Opportunity>();
        try{
            for(Opportunity opp: newOpps){
                OppIdMap.put(opp.Id, opp);
            }
            if(OppIdMap.size() > 0){
                for(ForecastingSrcRecJudgment fsrj: [select JudgmentValue,ReferenceObjectId from ForecastingSrcRecJudgment where ReferenceObjectId In: OppIdMap.keySet()]){
                    OppIdSet.add(fsrj.ReferenceObjectId);
                }
                
                for(Opportunity opp: OppIdMap.values()){
                    if(!OppIdSet.contains(opp.Id) || OppIdSet.size() == 0){
                        Opportunity oppRec = new Opportunity(Id=opp.Id, Manager_Judgement__c=null);
                        OppUpdateList.add(oppRec);
                    }
                }
                if(OppUpdateList.size() > 0){
                    update OppUpdateList;
                }
            }
            
        }catch(exception ex){Log.get().add(ex, 'Batch_UpdateOppManagerJugmentBlank.execute');}
        
    }
    
    public void finish(Database.BatchableContext BC){
        
    }

}