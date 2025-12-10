global class Batch_CreateDCORCases implements Database.Batchable<sObject>, Database.Stateful {
    
    public String query{get;set;}
    public String casesubquery{get;set;}
    public List<String> exception_List = new List<String>();
    public Integer DCORCriteria;
    public date DCORdate;
    
    
    public Batch_CreateDCORCases(){
        casesubquery = '(Select id from cases where ';
        casesubquery=BatchProcessUtil.initQuery(casesubquery,'DCORChildCase','Query');
        query = 'SELECT Id,account.onboard_rep__c,account.cc_rep__r.isactive,account.cc_rep__c,contactid,Account.Industry,nps_score__c,Survey_Type__c,Account_Segment__c,AccountId,Account.ACV__c,Owner.email,casenumber,'+casesubquery+') FROM case WHERE ';        
        query=BatchProcessUtil.initQuery(query,'DCORCase','Query');
        DCORCriteria = Integer.valueof(Master_config__c.getinstance('DCOR Criteria').fieldvalue__c);
        DCORdate=datetime.now().dategmt().adddays(-DCORCriteria);        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        try
        {
            system.debug(query);
            return Database.getQueryLocator( query ); 
        }
        catch(Exception e)
        {
            System.debug(e.getMessage()); 
            batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateDCORCases', 'Exception is :'+e.getMessage()+'-'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_CreateDCORCases.start');
            return null;
        } 
    }

    global void execute(Database.BatchableContext BC, List<Case> scope)
    {
        map<Id,Detractor_followup_config__c> mapcaseDFC = new map<Id,Detractor_followup_config__c>();
        map<string,Detractor_followup_config__c> mapDFC = Detractor_followup_config__c.getall();
        Set<Id> ownerIds = new Set<Id>();
        List<Case> lstCasestoCreate = new List<Case>();
        Map<Id,user> mapIdToUsers = new Map<Id,User>();
        Map<id,List<String>>  mapIdTorecipients=new Map<id,List<String>>(); 
        
        mapCaseDFC= CaseTriggerHandler.retrieveFilter(mapDFC,scope);
        
        
        for(detractor_followup_config__c objDFC: mapcaseDFC.values())            
        {
            if(objDFC.case_owner__c<>null)
            ownerIds.add(objDFC.case_owner__c);
            if(objDFC.default_case_owner__c<>null)
            ownerIds.add(objDFC.default_case_owner__c);
        }
        
        mapIdToUsers = new map<Id,User>([select id,email,manager.email from user where id in:ownerids and isactive=true]);         
        
        
        for(Case CaseObj : scope)
        {    
            if(caseObj.cases.size()==0)
            {
                
                Detractor_followup_Config__c  detractObj=mapcaseDFC.get(caseObj.id);                
                
                
                if(detractObj!=null )
                {
                    id caseownerid; 
                    
                    if(detractobj.case_owner__c<>'cc rep')
                    { 
                        if(detractObj.case_owner__c<>null && mapIdToUsers.get(detractObj.case_owner__c)<>null)                   
                        caseownerid= detractObj.case_owner__c;
                        else if(detractObj.default_case_owner__c<>null && mapIdToUsers.get(detractObj.default_case_owner__c)<>null)                   
                        caseownerid = detractObj.default_case_owner__c;
                    }
                    else if(detractobj.case_owner__c=='cc rep')
                    {
                        if(caseobj.accountid<>null && caseobj.account.cc_rep__r.isactive)
                        caseownerid=caseobj.account.cc_rep__c;
                        else if(detractObj.default_case_owner__c<>null && mapIdToUsers.get(detractObj.default_case_owner__c)<>null)                   
                        caseownerid = detractObj.default_case_owner__c;
                    }
                    
                    
                    Case newCase = new Case(subject=Label.DCOR30_Subject.replace('<casenumber>',caseObj.casenumber),contactid=caseobj.contactid,ownerid=caseownerid,accountid=caseobj.accountid,parentid=caseobj.id,Description='');
                    newCase.type='Support';
                    newCase.Priority= 'Medium';
                    newCase.Case_Reason_dependent__c='Task';
                    newCase.Modules__c='Account';
                    newCase.Survey_Type__c='DCOR';
                    newCase.Origin='System generated';                    
                    lstCasestoCreate.add(newCase);
                    
                    mapIdTorecipients.put(caseObj.id,new list<String>{mapIdToUsers.get(caseownerid).email});
                    
                    if(detractObj.Send_to_Manager__c && mapIdToUsers.get(caseownerid)!=null && mapIdToUsers.get(caseownerid).managerid<>null)
                    {
                        mapIdTorecipients.get(caseObj.id).add(mapIdToUsers.get(caseownerid).Manager.email);
                    }
                    
                    if(detractObj.Additional_Recipient__c!=null)
                    {
                        
                        if(mapIdTorecipients.get(caseObj.id)<>null)
                        mapIdTorecipients.get(caseObj.id).add(detractObj.Additional_Recipient__c);
                        else
                        mapIdTorecipients.put(caseObj.id,new list<String>{detractObj.Additional_Recipient__c});
                    }
                }
                
                
            } 
            
        }
             
    if(!lstCasestoCreate.isempty())
    {
        insert lstCasestoCreate; 
    }
    
    if(!mapIdTorecipients.isempty())
    {
        caseTriggerHandler.sendEmails(mapIdTorecipients,'Case_Assignment_VF_Template');
    }        
    
}     

global void finish(Database.BatchableContext BC) {    
    // execute any post-processing operations
    batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateDCORCases', String.join(exception_List,'\n'));               
}
}