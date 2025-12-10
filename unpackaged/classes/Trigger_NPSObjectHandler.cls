public class Trigger_NPSObjectHandler{
    public static Boolean isAlreadyRun = true;
    
    Public static void AfterUpdate(Map<id,NPS_Survey_Request__c> triggerNewMap, Map<id,NPS_Survey_Request__c> triggerOldMap)
    {   
        AfterUpdateBusinessRules(triggernewMap,triggerOldMap); 
        
    }
    
    
    //method to send Referral Link to Promoter
    public static void sendReferralLink(List<NPS_Survey_Request__c> triggerNew, Map<id,NPS_Survey_Request__c> triggerOldMap){
        Set<Id> ContactId=new Set<id>();
        try{
            for(NPS_Survey_Request__c nps:triggerNew){
                if(nps.NPS_Score__c!=null && nps.NPS_Score__c>8 &&  nps.NPS_Score__c!=triggerOldMap.get(nps.Id).NPS_Score__c && nps.Contact__c!=null){
                    System.debug('Referral Tracking'+nps.Contact__c);
                    ContactId.add(nps.Contact__c);
                }
            }
            if(ContactId.size()>0){
                callReferralFuntion(ContactId);
            }
        }
        catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Trigger_NPSObjectHandler.sendReferralLink\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  
            Log.get().add(ex, 'Trigger_NPSObjectHandler.sendReferralLink');
        }
        
    }
    
    @future(callout=true)
    public static void callReferralFuntion(Set<Id> contactId){
        try{
            for(Id conId:contactId){
                //ReferralTracking.sendReferral(conId);
            }
        }
        catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Trigger_NPSObjectHandler.callReferralFuntion\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  
            Log.get().publish(ex, 'Trigger_NPSObjectHandler.callReferralFuntion');
        }
    }
    
    //fetch custom setting for detractor based on survey type
    /*
    private static Map<Id,Detractor_followup_Config__c>  retrieveFilters(List<NPS_Survey_Request__c> requests){
        try{
            
            Decimal accountACV;
            map<String,List<Detractor_followup_config__c>> mapDFC = new map<String,List<Detractor_followup_config__c>>();
            Detractor_followup_Config__c filter;
            Map<String,Detractor_followup_Config__c> cusSett= Detractor_followup_Config__c.getall();                        
            Map<Id,Detractor_followup_Config__c> mapFilters = new Map<Id,Detractor_followup_Config__c>();
            
            List<Detractor_followup_Config__c> lstDFC = cusSett.values();
            lstDFC.sort();
            
            for(Detractor_followup_Config__c objCus: lstDFC)
            {
                if(objCus.type__c=='Auto NPS')
                {
                    if(mapDFC.containskey(objCus.type__c))
                    {
                        mapDFC.get(objCus.type__c).add(objCus);
                    }
                    else
                        mapDFC.put(objCus.type__c, new List<Detractor_followup_config__c>{objCus} );    
                }        
            }
            
            for(NPS_Survey_Request__c objNPS : requests)
            {
                filter=null;
                
                if(mapDFC.size()>0)            
                {
                    for(Detractor_followup_config__c objCus: mapDFC.get('Auto NPS'))
                    {
                        if(ObjNPS.Account__r.Industry<>null && ( objCus.Industry__c=='All' || objCus.Industry__c==ObjNPS.Account__r.Industry))
                        {
                            accountACV = ObjNPS.Account__r.ACV__c; 
                            if (objCus.Max_ACV__c==null && objCus.Min_ACV__c==null)
                                filter = objCus;
                            else if(objCus.Max_ACV__c!=null && objCus.Min_ACV__c==null  && accountACV < objCus.Max_ACV__c )
                                filter=objCus;
                            else if(objCus.Max_ACV__c==null && objCus.Min_ACV__c!=null  && accountACV >= objCus.Min_ACV__c)
                                filter=objCus;
                            else if(objCus.Max_ACV__c!=null && objCus.Min_ACV__c!=null  && (accountACV >= objCus.Min_ACV__c && accountACV < objCus.Max_ACV__c))
                                filter= objCus;
                        }
                        if(filter<>null && !mapFilters.containsKey(objNPS.id))
                            mapFilters.put(objNPS.id,filter); 
                    }
                } 
                
            } 
            return mapFilters;            
        }
        catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Trigger_NPSObjectHandler.retrieveFilter\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'Trigger_NPSObjectHandler.retrieveFilters');
            return null;   
        }
    }
    */

    private static Map<Id,Detractor_Survey_Config__mdt>  retrieveFilters(List<NPS_Survey_Request__c> requests){
        Map<Id,Detractor_Survey_Config__mdt> detractorMetadata = new Map<Id,Detractor_Survey_Config__mdt>();
        for(NPS_Survey_Request__c eachNPS : requests){
            for(Detractor_Survey_Config__mdt eachDcor : [SELECT id,Type__c,Subject__c,Customer_Segment__c,Case_Owner__c,Birdeye_Entity__c FROM Detractor_Survey_Config__mdt WHERE Type__c = 'Auto NPS' ]){
                System.debug('eachNPS.Account__r.Customer_Segment__c --> '+eachNPS.Account__r.Customer_Segment__c);
                System.debug('eachDcor.Customer_Segment__c --> '+eachDcor.Customer_Segment__c);
                if(eachNPS.Account__r.Birdeye_Entity__c == eachDcor.Birdeye_Entity__c && eachDcor.Customer_Segment__c.containsIgnoreCase(eachNPS.Account__r.Customer_Segment__c)){
                    detractorMetadata.put(eachNPS.Id,eachDcor);
                    break;
                }
            }
        }
        return detractorMetadata;
    }
    
    public static void AfterUpdateBusinessRules(Map<id,NPS_Survey_Request__c> triggerNewMap, Map<id,NPS_Survey_Request__c> triggerOldMap){
        try{
            if(isAlreadyRun){
                System.debug('AfterUpdateBusinessRules --> ');
                Case caseObj;
                List<Case> lstCaseToInsert = new List <case>();                
                Map<id,Contact> mapIdOfContact = new Map<id,Contact>();
                set<Id> setContactIds = new set<Id>();
                set<id> setforCheckIn = new set<id>();
                Set<Id> setNPSIds = new Set<Id>();
                map<Id,NPS_Survey_Request__c> mapIdtoNPS = new map<Id,NPS_Survey_Request__c>();
                map<id,Detractor_Survey_Config__mdt> mapNPSDFC = new map<Id,Detractor_Survey_Config__mdt>();
                set<id> ownerIds;
                map<Id,user> mapIdtoUsers;
                
                for(String npsid : triggerNewMap.keySet()){               
                    
                    if(triggerNewMap.get(npsid).contact__c<>null && triggerNewMap.get(npsid).isDetractor__c == 1 &&  (triggerNewMap.get(npsid).Survey_Received_Date_Time__c != null && (triggerNewMap.get(npsid).Survey_Received_Date_Time__c != triggerOldMap.get(npsid).Survey_Received_Date_Time__c)))
                    {
                        setContactIds.add(triggerNewMap.get(npsid).contact__c);
                        setNPSIds.add(npsid);
                    } 
                    
                }
                
                if(!setNPSIds.isempty())
                {
                    
                    mapIdtoNPS = new map<Id,NPS_Survey_Request__c>([select account__r.industry,account__r.ACV__c,account__r.cc_rep__c,account__r.cc_rep__r.isactive,account__r.Birdeye_entity__c,Account__r.Customer_Segment__c from NPS_Survey_Request__c where id in:setNPSIds]);
                    
                    //create case for detractors
                    if(setContactIds.size()>0){
                        mapIdOfContact=new Map<id,Contact>([SELECT Id,Name,Email,Phone FROM CONTACT WHERE id IN :setContactIds]);
                    }
                    
                    if(mapIdtoNPS.size()>0 && mapIdOfContact.size()>0){
                        
                        mapNPSDFC = retrieveFilters(mapIdtoNPS.values()); 
                        ownerIds = new Set<Id>();
                        mapIdtoUsers = new map<Id,User>();
                        
                        if(mapNPSDFC.size()>0)
                        {
                            for(Detractor_Survey_Config__mdt objDFC: mapNPSDFC.values())            
                            {
                                ownerIds.add(objDFC.Case_Owner__c);
                                /*
                                if(objDFC.case_owner__c<>null && objDFC.case_owner__c<>'cc rep')
                                    ownerIds.add(objDFC.case_owner__c);
                                else if(objDFC.default_case_owner__c<>null)
                                    ownerIds.add(objDFC.default_case_owner__c);
                                */    
                            }
                            
                            if(!ownerIds.isempty())
                                mapIdtoUsers = new map<Id,User>([select id,isActive from user where id in:ownerids and isactive=true]);      
                            
                            for(String npsid : triggerNewMap.keyset()){
                                
                                id caseownerid;
                                caseObj = new case();                          
                                Detractor_Survey_Config__mdt detractObj = mapNPSDFC.get(npsid);  
                                
                                System.debug('detractObj --> '+detractObj);
                                if(detractObj!=null )
                                {  
                                    /*
                                    if(detractobj.case_owner__c<>'cc rep')
                                    { 
                                        if(detractObj.case_owner__c<>null && mapIdtoUsers.get(detractObj.case_owner__c)<>null)                   
                                            caseownerid = detractObj.case_owner__c;
                                        else if(detractObj.default_case_owner__c<>null && mapIdtoUsers.get(detractObj.default_case_owner__c)<>null)                   
                                            caseownerid = detractObj.default_case_owner__c;
                                    }
                                    else if(detractobj.case_owner__c=='cc rep')
                                    {
                                        if(mapIdtoNPS.get(npsid)<>null && mapIdtoNPS.get(npsid).account__r.cc_rep__r.isactive==true)
                                            caseownerid = mapIdtoNPS.get(npsid).account__r.cc_rep__c;
                                        else if(detractObj.default_case_owner__c<>null && mapIdtoUsers.get(detractObj.default_case_owner__c)<>null)                   
                                            caseownerid = detractObj.default_case_owner__c;
                                    }
                                    */
                                    caseownerid = mapIdtoUsers.containsKey(detractObj.case_owner__c) ? detractObj.case_owner__c : label.Marketing_User;
                                    System.debug('caseownerid --> '+caseownerid);
                                    // String tempSub=Label.Detractors_Case_Subject;
                                    // tempSub=tempSub.replace('<score>',string.valueof(Integer.valueOf(triggerNewMap.get(npsid).NPS_Score__c)));
                                    caseObj.subject=detractObj.Subject__c;
                                    caseObj.NPS_Survey_Request__c=npsid; 
                                    caseObj.AccountId=triggerNewMap.get(npsid).account__c;
                                    caseObj.contactid=triggerNewMap.get(npsid).contact__c;
                                    string name=mapIdOfContact.get(triggerNewMap.get(npsid).contact__c).Name!=null?mapIdOfContact.get(triggerNewMap.get(npsid).contact__c).Name:'';
                                    string email=mapIdOfContact.get(triggerNewMap.get(npsid).contact__c).Email!=null?mapIdOfContact.get(triggerNewMap.get(npsid).contact__c).Email :'' ;
                                    string phone=mapIdOfContact.get(triggerNewMap.get(npsid).contact__c).Phone!=null ? mapIdOfContact.get(triggerNewMap.get(npsid).contact__c).Phone: '';
                                    string surveyComment=triggerNewMap.get(npsid).Comments__c!=null ? triggerNewMap.get(npsid).Comments__c: '';
                                    caseObj.description=name+'\n'+email+'\n'+phone+'\n'+'Comments: '+'\n'+surveyComment;
                                    caseObj.Survey_Type__c='DCOR';
                                    caseObj.NPS_Score__c=triggerNewMap.get(npsid).NPS_Score__c;
                                    caseObj.type='Support';
                                    caseObj.Priority= 'Medium';
                                    caseObj.Case_Reason_dependent__c='Task';
                                    caseObj.Modules__c='Detractor';
                                    caseObj.Auto_assignment__c=true;
                                    caseObj.ownerid=caseownerid;
                                    caseObj.Origin='System generated';
                                    lstCaseToInsert.add(caseObj);                        
                                }                    
                            }
                        }
                    } 
                    if(lstCaseToInsert.size()>0)
                    {
                        insert lstCaseToInsert;
                    }
                    isAlreadyRun = false;
                }
            }
        }catch(Exception e){
            
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger_npsObjectHandler > Trigger_npsObjectHandler.afterupdatebusinessrules\n',  ( e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString() )  ); 
            Log.get().add(e, 'Trigger_NPSObjectHandler.AfterUpdateBusinessRules');
        }
    }
    
}