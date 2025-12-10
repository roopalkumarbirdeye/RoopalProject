global class Batch_UpdateLeadCounter implements Database.Batchable<sObject> {
       
    global Database.QueryLocator start(Database.BatchableContext BC) {
        Integer batchLimit =Integer.valueOf(Label.Lead_Counter_Batch_Limit);
        return Database.getQueryLocator('SELECT ID,Lead_Key__c,Phone__c,ownerid FROM Task where processed__c=false AND whoid=null and whatid=null and subject like \'Outbound to +%\' and Phone__c<>null order by createddate desc Limit:batchLimit'); 
    }
   
    global void execute(Database.BatchableContext BC, List<sobject> scope) {
    
    Set<id> lownerid = new Set<id>();
    Set<string> setPhones = new Set<String>();
    List<Lead> lstLead;
    List<lead> lstLeadtoUpdate  = new List<lead>();
    Map<String,lead> mapKeyLead = new Map<String,lead>();
    Lead objLead;
    
    for(sobject s: scope)
    {
      task t = (task)s; 
      t.processed__c=true;
      setPhones.add(t.Phone__c);
      lownerid.add(t.ownerid);
    }  
     
   lstLead = [select id,mobilephone,createddate,phone,call_counter__c,phone__c,mobile_phone__c,ownerid from lead where (phone__c in :setphones or mobile_phone__c in: setphones) AND ownerid in : lownerid and createddate >= 2017-12-01T12:00:00z];
   
    for(lead l : lstlead)
    {
    
    string ownerid = (string)l.ownerid;
                ownerid=ownerid.Substring(0,15);
                if(mapKeyLead.get(l.phone__c+ownerid)<>null || mapKeyLead.get(l.mobile_phone__c+ownerid)<>null)
                {
                    Lead exL = mapKeyLead.get(l.phone__c+ownerid)<>null?mapKeyLead.get(l.phone__c+ownerid):mapKeyLead.get(l.mobile_phone__c+ownerid);
                    
                    if(l.createddate>exL.createddate)
                    {
                        
                        if(l.phone<>null)
                        {
                            mapKeyLead.put(l.phone__c+ownerid,l);
                        }
                        
                        if(l.mobilephone<>null)
                        {
                            mapKeyLead.put(l.mobile_phone__c+ownerid,l);
                        }               
                        
                    }
                }
                else
                {
                    if(l.phone<>null)
                    {
                        mapKeyLead.put(l.phone__c+ownerid,l);
                    }
                    
                    if(l.mobilephone<>null)
                    {
                        mapKeyLead.put(l.mobile_phone__c+ownerid,l);
                    }                    
                }
    
    }
    
       if(mapKeyLead.size()>0)
        {
            for(sobject s: scope)
            {
                task t = (task)s;
                system.debug(mapKeyLead+t.lead_key__c+mapKeyLead.get(t.lead_key__c));

               if(mapKeyLead.get(t.lead_key__c)<>null)
                {
                    objLead = mapKeyLead.get(t.lead_key__c);
                    t.whoid=objlead.id;
                    t.processed__c=true;
                    system.debug(objLead);
                    objLead.call_counter__c=(objLead.call_counter__c==null)?1:objLead.call_counter__c+1;
                    
                    if(!lstLeadtoUpdate.contains(objLead))
                    {
                    lstLeadtoUpdate.add(objLead);
                    }
                }
            }
        }
        
        if(!lstLeadtoUpdate.isempty())
        {
        update lstLeadtoUpdate;
        }
        
        update scope;     
   
    }   
    
    global void finish(Database.BatchableContext BC) {
    }
}