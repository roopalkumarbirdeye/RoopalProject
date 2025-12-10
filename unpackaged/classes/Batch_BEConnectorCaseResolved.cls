/*
* @Created Date:- 26th June 2018
* @Author : Naresh Kr. Saini
* @Description : This is Batch class is used to mark cases as resolved
* @Company : BirdEye
* @Name : Batch_BEConnectorCaseResolved
*/
public class Batch_BEConnectorCaseResolved implements Database.Batchable<sObject>,Database.stateful{
    
    String errors;
    Date checkDt;
    String Query;
    String caseSubquery;
    List<String> exception_List = new List<String>();
    
    public Batch_BEConnectorCaseResolved(){
        errors='Errors';    
        checkDt=datetime.now().date().adddays(-7); 
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        String subQuery = 'Select id, Description, Status, Comments, Trigger_Detail__r.Trigger_Status__c, Trigger_Detail__r.Integration_Detail_Status__c from cases__r where ';
        subQuery = BatchProcessUtil.initQuery(subQuery, 'BECaseResolved', 'SubQuery');
        System.debug(':: subQuery :: '+subQuery);
        String query = 'SELECT Id,Exception_Start_Date_Time__c, Integration_Detail__c, Integration_Detail_Status__c, Last_Load_Date_Time__c, Trigger_Key__c, Trigger_Name__c, Trigger_Status__c, Trigger_Type__c, Integration_Detail__r.Authorized__c, Integration_Detail__r.Account__c, Integration_Detail__r.Account__r.Integration_Status__c, Integration_Detail__r.Status__c, (' + subQuery + ') FROM Trigger_Detail__c';
        //String query = 'SELECT Exception_Start_Date_Time__c, Integration_Detail__c, Integration_Detail_Status__c, Last_Load_Date_Time__c, Trigger_Key__c, Trigger_Name__c, Trigger_Status__c, Trigger_Type__c, Integration_Detail__r.Authorized__c, Integration_Detail__r.Account__c, Integration_Detail__r.Status__c, (Select id, Status, Comments  from cases__r where  isclosed = false and  Type=\'Support\' and  Status !=\'Resolved\') FROM Trigger_Detail__c ';
        System.debug(':: query :: '+query);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Trigger_Detail__c> listTrigDetail){
        
        try
        {
            
            System.debug(':: listTrigDetail :: '+listTrigDetail);
            
            
            if(listTrigDetail != null && listTrigDetail.size()>0){
                List<Case> listCases = new List<Case>();
                List<Case> listAddCase = new List<Case>();
                Set<Id> setAccountIds = new Set<Id>();
                List<String> childLocationTriggerIds = new List<String>();
                List<String> allChildLocationTriggerIds = new List<String>();
                Map<String, Trigger_Detail__c> mapTriggerDetail = new Map<String, Trigger_Detail__c>();
                
                for(Trigger_Detail__c objTrig : listTrigDetail){
                    
                    for(Case ca : objTrig.cases__r){
                        childLocationTriggerIds.clear();
                		String Description = ca.Description;
                        if (Description != null && Description.contains('Trigger ID:')){
                            Pattern mypattern = Pattern.compile('Trigger ID: ([a-zA-Z0-9]+)'); 
                            Matcher matcher = mypattern.matcher(description);
                            while (matcher.find()) {
                                String locationId = matcher.group(1); 
                                childLocationTriggerIds.add(locationId);
                            }
                            allChildLocationTriggerIds.addAll(childLocationTriggerIds);
                        }
                     }
                }
                if(allChildLocationTriggerIds.size() > 0){
                    mapTriggerDetail = new Map<String, Trigger_Detail__c>([SELECT Id, Exception_Start_Date_Time__c, Integration_Detail__c, Integration_Detail_Status__c, Last_Load_Date_Time__c, Trigger_Key__c, Trigger_Name__c, Trigger_Status__c, 
                                                                          Trigger_Type__c, Integration_Detail__r.Authorized__c, Integration_Detail__r.Account__c, Integration_Detail__r.Account__r.Integration_Status__c, Integration_Detail__r.Status__c,
                                                                          (Select id, Description, Status, Comments, Trigger_Detail__r.Trigger_Status__c, Trigger_Detail__r.Integration_Detail_Status__c from cases__r where  isclosed = false  and  Origin = 'System generated'  and  Status != 'Resolved' ) FROM Trigger_Detail__c where Id in : allChildLocationTriggerIds]);
                }                
                for(Trigger_Detail__c objTrig : listTrigDetail){
                    System.debug(':: objTrig.Trigger_Type__c :: '+objTrig.Trigger_Type__c);

                    if(objTrig.Integration_Detail__r.Account__r.Integration_Status__c == 'Opted Out'){
                        setAccountIds.add(objTrig.Integration_Detail__r.Account__c);
                    }       
                    
                    
                    //Case Creation Logic
                    if(objTrig.Trigger_Type__c == 'Pull' || objTrig.Trigger_Type__c == 'Push' ){
                    /*    if(((objTrig.Integration_Detail__r.Authorized__c == 'NA' || objTrig.Integration_Detail__r.Authorized__c == 'Yes') && 
                                (objTrig.Exception_Start_Date_Time__c == null || objTrig.Trigger_Status__c == 'Inactive' || objTrig.Integration_Detail_Status__c == 'Inactive'))||(objTrig.Integration_Detail__r.Authorized__c == 'No' &&(objTrig.Trigger_Status__c == 'Inactive' || objTrig.Integration_Detail_Status__c == 'Inactive'))){
                            if(objTrig.cases__r.size() > 0){
                                listAddCase = updateOpenCases(objTrig);
                                if(listAddCase != null && listAddCase.size() > 0)
                                listCases.addAll(listAddCase);
                            }
                            
                        } */  
                        if(isTriggerResolved(objTrig)){
                            if(objTrig.cases__r.size() > 0){
                                listAddCase = updateOpenCases(objTrig, mapTriggerDetail);
                                if(listAddCase != null && listAddCase.size() > 0)
                                listCases.addAll(listAddCase);
                            }
                            
                        }
                        
                    }
/*else if(objTrig.Trigger_Type__c == 'Push'){
                        System.debug(':: objTrig :: '+objTrig);
                        System.debug(':: objTrig Exception_Start_Date_Time__c :: '+objTrig.Exception_Start_Date_Time__c);
                        System.debug(':: objTrig Last_Load_Date_Time__c :: '+objTrig.Last_Load_Date_Time__c);
                        System.debug(':: objTrig Trigger_Status__c :: '+objTrig.Trigger_Status__c);
                        if((objTrig.Exception_Start_Date_Time__c == null && (objTrig.Last_Load_Date_Time__c != null && (objTrig.Last_Load_Date_Time__c.date() > checkDt && objTrig.Last_Load_Date_Time__c.date() <= datetime.now().date()))) || 
                                (objTrig.Trigger_Status__c == 'Inactive' || objTrig.Integration_Detail_Status__c == 'Inactive')){
                            if(objTrig.cases__r.size() > 0){
                                listAddCase = updateOpenCases(objTrig);
                                if(listAddCase != null && listAddCase.size() > 0)
                                listCases.addAll(listAddCase);
                            }
                        }
                    }*/
                    
                }
                //BIRDEYE-118496 - Fix the Too-Many Soql Query Issue.
                if(setAccountIds != null && setAccountIds.size() >0){
                    closeOptedOutCasesOnAccount(setAccountIds);
                }
                
                System.debug(':: listCases :: '+listCases);
                if(listCases != null && listCases.size() >0){
                    Database.upsert(listCases);
                }
            }
           Log.get().publish(); 
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_BEConnectorCaseResolved.execute');
        }
    }
    
    public void finish(Database.BatchableContext BC){
        
        // execute any post-processing operations
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_BEConnectorCaseResolved', String.join(exception_List,'\n'));    

        
    }
     
    public static boolean isTriggerResolved(Trigger_Detail__c objTrig){
        return ((objTrig.Integration_Detail__r.Authorized__c == 'NA' || objTrig.Integration_Detail__r.Authorized__c == 'Yes') && 
                                (objTrig.Exception_Start_Date_Time__c == null || objTrig.Trigger_Status__c == 'Inactive' || objTrig.Integration_Detail_Status__c == 'Inactive'))||(objTrig.Integration_Detail__r.Authorized__c == 'No' &&(objTrig.Trigger_Status__c == 'Inactive' || objTrig.Integration_Detail_Status__c == 'Inactive')) ? true : false;
    }
    private List<Case> updateOpenCases(Trigger_Detail__c objTrig, Map<String, Trigger_Detail__c> mapTriggerDetail){
        System.debug(':: objTrig updateOpenCases ::'+objTrig.cases__r);
    //    Case objCase = new Case();
        List<Case> listCaseUpdate = new List<Case>();
        boolean isAllLocationsResolved;
        try{
            for(Case ca : objTrig.cases__r){
                isAllLocationsResolved = true;
                String Description =ca.Description != null ? ca.Description:'';
                    if (Description != null && Description.contains('Trigger ID:')){
                        //check child location triggers are resolved
                        Pattern mypattern = Pattern.compile('Trigger ID: ([a-zA-Z0-9]+)'); 
                        Matcher matcher = mypattern.matcher(description);
                        while (matcher.find()) {
                            String locationId = matcher.group(1);
                            if(!mapTriggerDetail.isEmpty() && mapTriggerDetail.containsKey(locationId)){
                                if(!isTriggerResolved(mapTriggerDetail.get(locationId))){
                                    isAllLocationsResolved = false;
                                    break;
                                }
                            }
                        }
                        
                    }
                if(!isAllLocationsResolved){
                    continue;
                }
                if(ca.Trigger_Detail__r.Trigger_Status__c == 'Inactive' || ca.Trigger_Detail__r.Integration_Detail_Status__c == 'Inactive'){
                    ca.Comments = Label.Inactive_Integration_Case_Resolve;
                }else{
                    ca.Comments = Label.Integration_Case_Resolve;
                }
                ca.Status = 'Resolved';
            //    objCase = ca;
                listCaseUpdate.add(ca);
            }
        }
        catch(exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'Batch_BEConnectorCaseResolved.updateOpenCases');
        }
        
        return listCaseUpdate;
    }
    //Marking cases as closed which are Opted out on Account
    private void closeOptedOutCasesOnAccount(Set<Id> setAccountIds){
        
        if(setAccountIds != null && setAccountIds.size() >0){
            List<Case> listCases = [SELECT Id, Status FROM Case WHERE Integration_Detail__c != NULL AND Status != 'Closed' AND AccountId IN: setAccountIds];
            if(listCases != null && listCases.size() >0){
                for(Case objCase : listCases){
                    objCase.Status = 'Closed';
                }
                update listCases;
            }
        }
    }
}