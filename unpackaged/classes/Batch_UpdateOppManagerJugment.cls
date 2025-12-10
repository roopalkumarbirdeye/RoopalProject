global class Batch_UpdateOppManagerJugment implements Database.Batchable<sObject>,Database.Stateful{
    
    List<String> exception_List = new List<String>();
    public String query{get;set;}
    List<Id> oppIdfail = new List<Id>();
    Master_Config__c rec = [select Id, Name, FieldValue__c from Master_Config__c where Name = 'Batch_UpdateOppManagerJugment' limit 1];
    DateTime dt = rec.FieldValue__c != null ? DateTime.valueOf(rec.FieldValue__c): System.Now().addHours(-1);
    TimeZone tz = TimeZone.getTimeZone('GMT');
    TimeZone tz2 = TimeZone.getTimeZone('America/Los_Angeles');
    DateTime dt2 = dt.addSeconds(tz2.getOffset(dt) / 1000);
    //DateTime dt = System.Now().addHours(-1);
    
    public Batch_UpdateOppManagerJugment(){
        //query='Select Id, Name, Manager_Judgement__c From Opportunity Where isClosed = false';
        Query = 'SELECT Id, JudgmentValue, ReferenceObjectId FROM ForecastingSrcRecJudgment WHERE LastModifiedDate >=:dt2';
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator(query);
    }
    
    //global void execute(Database.BatchableContext BC, List<Opportunity> newOpps){
    global void execute(Database.BatchableContext BC, List<ForecastingSrcRecJudgment> newOpps){
        //Set<Id> OppIdSet = new Set<Id>();
        //Map<Id,Opportunity> OppIdMap = new Map<Id, Opportunity>();
        Map<Id,String> OppIdMap = new Map<Id, String>();
        List<Opportunity> OppUpdateList = new List<Opportunity>();
        try
        {
            for(ForecastingSrcRecJudgment rec: newOpps){
                //OppIdSet.add(rec.ReferenceObjectId);
                if(rec.ReferenceObjectId != null) OppIdMap.put(rec.ReferenceObjectId, rec.JudgmentValue);
            }
            /*for(Opportunity opp: newOpps){
                OppIdSet.add(opp.Id);
                OppIdMap.put(opp.Id, opp);
            }*/
            if(OppIdMap.size() > 0){
                //List<ForecastingSrcRecJudgment> judgmentValueList= [select JudgmentValue,ReferenceObjectId from ForecastingSrcRecJudgment where ReferenceObjectId In: OppIdSet];
                List<Opportunity> judgmentValueList= [Select Id, Name, Manager_Judgement__c From Opportunity Where isClosed = false and id In: OppIdMap.keySet()];
                
                //for(ForecastingSrcRecJudgment fsj : judgmentValueList){
                for(Opportunity fsj : judgmentValueList){
                    //if(OppIdMap.containsKey(fsj.ReferenceObjectId)){
                    if(OppIdMap.containsKey(fsj.Id) && fsj.Manager_Judgement__c != OppIdMap.get(fsj.Id)){
                        //Opportunity opp = new Opportunity(Id=fsj.ReferenceObjectId, Manager_Judgement__c=fsj.JudgmentValue);
                        Opportunity opp = new Opportunity(Id=fsj.Id, Manager_Judgement__c=OppIdMap.get(fsj.Id));
                        OppUpdateList.add(opp);
                    }
                }
                if(OppUpdateList.size() > 0){
                    update OppUpdateList;
                }
            }
        }catch(exception ex){Log.get().add(ex, 'Batch_UpdateOppManagerJugment.execute');exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            for(ForecastingSrcRecJudgment rec: newOpps){if(rec.ReferenceObjectId != null) oppIdfail.add(rec.ReferenceObjectId);}
        }
    }
    
    global void finish(Database.BatchableContext BC){
        if(oppIdfail.size() == 0){
            rec.FieldValue__c = System.Now().format('yyyy-MM-dd HH:mm:ss', tz.getID());
            update rec;
        }else{
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateOppManagerJugment', String.join(exception_List,'\n'));  
        }
        
    }
}