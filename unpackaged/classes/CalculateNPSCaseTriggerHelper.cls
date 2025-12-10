public class CalculateNPSCaseTriggerHelper {
    
    public static void runCaseTrigger(List<Case> listCase, map<Id,Case> oldMap,string objName){
        System.debug(':: listCase :: '+listCase);
        Set<Id> setContactIds = new Set<Id>();
        if(listCase != null && !listCase.isEmpty()){
            for(Case objCase : listCase){
                if(objCase.ContactId!=null && objCase.NPS_Score__c!=null && objCase.NPS_Score__c >=0 && (oldMap==null || (oldMap!=null && objCase.NPS_Score__c!=oldMap.get(objCase.id).NPS_Score__c )))
                { 
                    setContactIds.add(objCase.ContactId);
                }
            }
        }
        if(!setContactIds.isEmpty()){
            calculateNPS(setContactIds, objName);
        }
        
    }
    
    public static void runNPSReqTrigger(List<NPS_Survey_Request__c> listNPSReq, String objName){
        
        Set<Id> setContactIds = new Set<Id>();
        Set<Id> accIdSet = new Set<id>();
        if(listNPSReq != null && listNPSReq.size() >0){
            for(NPS_Survey_Request__c objNPSReq : listNPSReq){
                setContactIds.add(objNPSReq.Contact__c );
                if(objNPSReq.account__c != null){
                    accIdSet.add(objNPSReq.account__c);
                }   
            }
        }
        calculateNPS(setContactIds, objName);
        AverageNPSaccount(accIdSet);
        
    }
    private static void AverageNPSaccount(Set<Id> accIdSet){
        // List<Account> accListToUpdate=new List<Account>();
        map<id,Account> accMapToUpdate =new map<id,Account>(); 
        map<id,Account> accMapToUpdate2 =new map<id,Account>();
        for(AggregateResult res : [SELECT account__c,Avg(nps_score__c) can FROM NPS_Survey_Request__c WHERE isDeleted = false AND nps_score__c != null AND  account__c IN :accIdSet GROUP BY account__c ]) {
            
            
            
            accMapToUpdate.put((Id)res.get('account__c'),new Account(Id=(Id)res.get('account__c'),NPS_SCore__c=(Double)res.get('can')));
            
            
        }
        for(AggregateResult res : [SELECT account__c,Avg(nps_score__c) can FROM NPS_Survey_Request__c WHERE isDeleted = false AND nps_score__c != null AND survey_status__c = 'Sent' AND  account__c IN :accIdSet GROUP BY account__c ]) {
            
            
            
            accMapToUpdate2.put((Id)res.get('account__c'),new Account(Id=(Id)res.get('account__c'),Average_Auto_NPS_Score__c=(Double)res.get('can')));
            
            
        }
        
        try{
            if(accMapToUpdate !=null && accMapToUpdate.size()>0){
                update accMapToUpdate.values(); 
            }
            if(accMapToUpdate2 !=null && accMapToUpdate2.size()>0){
                update accMapToUpdate2.values();
            }
        }
        catch(DmlException de){
            System.debug(de);
            Log.get().add(de, 'CalculateNPSCaseTriggerHelper.AverageNPSaccount');
        }
    }
    
    
    
    private static void calculateNPS(Set<Id> setContactIds, String objName){
        System.debug(':: setContactIds :: '+setContactIds);
        Integer lastNPS = 0;
        Decimal avgNPS = 0;
        Decimal npsReqScore = 0;
        Integer countNPSReq = 0;
        Decimal npsReqSCase = 0;
        Integer countNPSCase = 0;
        Map<Id, Integer> mapConIdToLastNPSScore = new Map<Id, Integer>();
        Map<Id, Decimal> mapConIdToAvgNPSScore = new Map<Id, Decimal>();
        
        if(setContactIds != null && setContactIds.size() >0){
            List<Contact> listContact = [SELECT Id, (Select Id, NPS_Score__c, NPS_Score_Date_Time__c FROM Cases WHERE NPS_Score__c != null ORDER By NPS_Score_Date_Time__c DESC), (Select Id, NPS_Score__c, Survey_Received_Date_Time__c FROM NPS_Survey_Requests__r Where NPS_Score__c != null) FROM Contact WHERE Id IN: setContactIds];
            System.debug(':: listContact :: '+listContact);
            if(listContact!= null && listContact.size() >0){
                for(Contact objCon : listContact){
                    
                    for(Case objCase : objCon.Cases){
                        npsReqSCase +=Integer.valueOf(objCase.NPS_Score__c);
                        countNPSCase++;
                    }
                    System.debug(':: npsReqSCase :: '+npsReqSCase);
                    System.debug(':: countNPSCase :: '+countNPSCase);
                    for(NPS_Survey_Request__c objNPS : objCon.NPS_Survey_Requests__r){
                        npsReqScore +=Integer.valueOf(objNPS.NPS_Score__c);
                        countNPSReq++;
                    }
                    
                    System.debug(':: npsReqScore :: '+npsReqScore);
                    System.debug(':: countNPSReq :: '+countNPSReq);
                    if(objName == 'Case'){
                        if(objCon.Cases != null && objCon.Cases.size() >0){
                            lastNPS = Integer.valueOf(objCon.Cases[0].NPS_Score__c);
                        }
                    }else {
                        if(objCon.NPS_Survey_Requests__r != null && objCon.NPS_Survey_Requests__r.size() >0){
                            lastNPS = Integer.valueOf(objCon.NPS_Survey_Requests__r[0].NPS_Score__c);
                        }
                    }
                    
                    System.debug(':: countNPSReq :: '+countNPSReq);
                    System.debug(':: countNPSCase :: '+countNPSCase);
                    
                    if(countNPSReq == 0 && countNPSCase != 0){
                        avgNPS = (npsReqScore+npsReqSCase)/(countNPSCase);
                    }else if(countNPSCase == 0 && countNPSReq != 0){
                        avgNPS = (npsReqScore+npsReqSCase)/(countNPSReq);
                    }else if(countNPSReq != 0 && countNPSCase != 0){
                        avgNPS = (npsReqScore+npsReqSCase)/(countNPSReq+countNPSCase);
                    }
                    Decimal avgNPSOnCase = 0;
                    Decimal avgNPSOnReq = 0;
                    Decimal avgNPSOnContact = 0;
                    if(countNPSCase > 0){
                        avgNPSOnCase = npsReqSCase/countNPSCase;
                    }
                    
                    if(countNPSReq > 0){
                        avgNPSOnReq = npsReqScore/countNPSReq;
                    }
                    
                    if(avgNPSOnCase >0 && avgNPSOnReq >0){
                        avgNPSOnContact = (avgNPSOnCase+avgNPSOnReq)/2;
                    }else if(avgNPSOnCase >0 && avgNPSOnReq <=0){
                        avgNPSOnContact = avgNPSOnCase;
                    }else if(avgNPSOnCase <=0 && avgNPSOnReq >0){
                        avgNPSOnContact = avgNPSOnReq;
                    }
                    
                    
                    System.debug(':: avgNPS :: '+avgNPS);
                    mapConIdToLastNPSScore.put(objCon.Id, lastNPS);
                    mapConIdToAvgNPSScore.put(objCon.Id, avgNPSOnContact);
                }
            }
            
            if(listContact!= null && listContact.size() >0){
                for(Contact objCon : listContact){
                    if(mapConIdToLastNPSScore.containsKey(objCon.Id)){
                        objCon.Last_NPS_Score__c = mapConIdToLastNPSScore.get(objCon.Id);
                    }
                    
                    if(mapConIdToAvgNPSScore.containsKey(objCon.Id)){
                        objCon.Average_NPS_Score__c = mapConIdToAvgNPSScore.get(objCon.Id);
                    }
                }
                Database.update(listContact,false);
            }
        }
    }

    public static void updateLastNpsScoreOnContact(List<NPS_Survey_Request__c> surveyRequests, Map<Id,NPS_Survey_Request__c> oldRequests){
        Set<Id> contactIds = new Set<Id>();
        for(NPS_Survey_Request__c surveyRequest:surveyRequests){
            if(surveyRequest.Survey_Status__c == 'Sent' && surveyRequest.NPS_Score__c != null && (oldRequests==null || (oldRequests != null && surveyRequest.Survey_Status__c != oldRequests.get(surveyRequest.Id).Survey_Status__c))){
                contactIds.add(surveyRequest.Contact__c);
            } 
        }
        List<Contact> toUpdateContacts = new List<Contact>();
        Map<Id,Contact> IdToContactMap = new Map<Id,Contact>([SELECT Id,Last_NPS_Score__c FROM Contact WHere Id IN:contactIds]);
        if(!IdToContactMap.isEmpty()){
            for(NPS_Survey_Request__c surveyRequest:surveyRequests){
                if(IdToContactMap.containsKey(surveyRequest.Contact__c)){
                    Contact con =IdToContactMap.get(surveyRequest.Contact__c);
                    con.Last_NPS_Score__c = surveyRequest.NPS_Score__c;
                    toUpdateContacts.add(con);
                }
            }
        }
        if(!toUpdateContacts.isEmpty()){
            update toUpdateContacts;
        }
    }
}