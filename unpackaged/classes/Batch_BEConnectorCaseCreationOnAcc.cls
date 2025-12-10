public class Batch_BEConnectorCaseCreationOnAcc implements Database.Batchable<sObject>,Database.stateful{
    
    Set<Id> processedParentIds = new Set<Id>();
    String errors;
    Date dtValue;
    String businesshourId;
    String Query;
    //String marketingUserId;
    List<String> exception_List = new List<String>();
    Map<Id, Case> CaseMap =new Map <Id , Case> (); //Parent id , Case
    
    
    public Batch_BEConnectorCaseCreationOnAcc(){
        errors='Errors';
        dtValue = datetime.now().dategmt().addDays(-10); 
        businesshourId=[Select id from BusinessHours where name='Support Team'].id;
        /*List<User> defaultUser = new List<User>();
        defaultUser = [Select Id, Name, Profile.Name from User where name = 'Marketing User' LIMIT 1];
        marketingUserId = defaultUser[0].Id;*/
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator([SELECT Id,name,parentid,AccountNumber,Integration_Type__c,Integration_Status__c,Latest_Checkin_Date__c,(Select Id, Status, Comments From cases where isclosed = false And Origin = 'System generated') FROM Account where Integration_Type__c='BirdEye - VA Team' And Integration_Status__c = 'Working' and DAY_ONLY(Latest_Checkin_Date__c) =:dtValue]);
    }
    
    public void execute(Database.BatchableContext BC, List<Account> listAccDetail){
        Set<Id> setAccid=new Set<Id>();
        Set<Case> updateCaseSet = new Set<Case>();
        Map <id, Case> MapCaseupdate = New Map<Id, Case>();
        List<Account> accountsToUpdate = new List<Account>();
        Set<String> accountIdsToUpdate = new Set<String>();
        
        
        if(listAccDetail != null && listAccDetail.size()>0){
            List<Case> listCases = new List<Case>();
            List<Case> listNewCases = new List<Case>();
            Set<id> parentidrecord  = New Set<id>();
            Map <id, List<Case>> MapAccountCase = New Map <id, List<Case>>();
            for(Account objTrig : listAccDetail){
                if(objTrig.parentid  !=null){
                    parentidrecord.add(objTrig.parentid);
                }
            }
            if (parentidrecord !=null && parentidrecord.size()>0){
                List<Case> listCase = [Select id, status ,Description,accountid  from case where accountid in :parentidrecord and  isclosed = false  and  Origin = 'System generated' ];
                for (Case c: listCase){
                    if (!MapAccountCase.containsKey(c.AccountId)) {// If not, create a new list and add the case to it
                        MapAccountCase.put(c.AccountId, new List<Case>{c});
                    } else {// If yes, add the case to the existing list
                        MapAccountCase.get(c.AccountId).add(c);
                    }
                }
            }
            for(Account objTrig : listAccDetail){
                if(objTrig.cases.size() > 0 && (objTrig.parentid == null)){
                    listNewCases = updateOpenCases(objTrig);
                    if(listNewCases != null && listNewCases.size() >0)
                        listCases.addAll(listNewCases);
                    
                }else{
                    if (objTrig.parentid != null){
                        if (!processedParentIds.contains(objTrig.parentid )){
                            Case caserec =new Case();
                            boolean checkchildaccountduplicate =checklocationidOpenCase(objTrig.parentid, objTrig.Id ,MapAccountCase);
                            if (checkchildaccountduplicate ){
                                caserec = createBECaseParentAccount(objTrig);
                                CaseMap.put(objTrig.parentid, Caserec);
                                if(objTrig.parentid != null) processedParentIds.add(objTrig.parentid );
                            }
                        }else if(processedParentIds.contains(objTrig.parentid)){
                            if ( CaseMap != null && CaseMap.get(objTrig.parentid) !=null){
                                Case caserec =new Case();
                                boolean checkchildaccountduplicate =checklocationidOpenCase(objTrig.parentid, objTrig.Id ,MapAccountCase);
                                if (checkchildaccountduplicate ){
                                    caserec=  updateBECaseParentAccount(ObjTrig,CaseMap.get(objTrig.parentid) );
                                    CaseMap.put(objTrig.parentid, Caserec);
                                }
                            }
                        }
                        
                    }
                    else{
                        listNewCases = createBECase(objTrig);
                        if(listNewCases != null && listNewCases.size() >0)
                            listCases.addAll(listNewCases);
                    }
                }
            }
            //update
            If (CaseMap !=null && CaseMap.size()>0){
                for ( Case casevalue : CaseMap.values() ){
                    listCases.add(casevalue);
                }
            }
            if(listCases != null && listCases.size() >0){
                for ( Case  c :listCases ) {
                    updateCaseSet.add(c);
                }
                CaseTriggerHandler.batchVAteamCase = true;
                Database.upsert(listCases);
            }
        }
    }
    
    public void finish(Database.BatchableContext BC){}
    
    private List<Case> createBECase(Account objAcc){
        
        List<Case> listCaseCreate = new List<Case>();
        Case objCase = new Case();
        Integer noOfDaysToCreateCase=0;
        try{
            if(objAcc != null){
                
                objCase.AccountId = objAcc.Id;
                objCase.Status = 'New';
                objCase.Origin = 'System generated';
                objCase.Type = 'Support';
                objCase.Case_Reason_dependent__c = 'Product';
                objCase.Modules__c = 'Integrations';
                objCase.ownerId = system.Label.VA_Team_Account_Setup;
                
                if(objAcc.Integration_Type__c == 'Birdeye - VA team' &&  objAcc.Integration_Status__c =='Working'){
                    String exceptionReason=''; String locationId =''; String triggerid ='';    DateTime lastCheckIn;  String lastCheckIn2='';   datetime ExceptionStartDateTime2 ;
                    if (objAcc.AccountNumber !=null){
                        locationId = objAcc.AccountNumber;
                    }
                    String  locationName  = objAcc.name;
                    triggerid = objAcc.Id;
                    if (objAcc.Latest_Checkin_Date__c !=null){
                        lastCheckIn =objAcc.Latest_Checkin_Date__c; lastCheckIn2 =lastCheckIn.format();
                    }
                    objCase.Description = 'No checkins detected for last 10 days.';
                    objCase.Sub_module__c = 'Native';
                    objCase.Subject = 'Issue encountered with '+ objAcc.Integration_Type__c +' based Integration';
                    
                    String description =  'Location ID: ' + locationId + '\n' +  'Location Name: ' + locationName + '\n' +  'Exception Reason: ' + exceptionReason + '\n' +     'Trigger ID: ' + triggerid + '\n'+   'Exception Start Date/Time: ' + ExceptionStartDateTime2 + '\n'+'Last check-in: ' + lastCheckIn2 + '\n';
                    objCase.Description = description;
                }                
                //BIRDEYE-123110
                Database.DMLOptions dmo = new Database.DMLOptions();
                dmo.AssignmentRuleHeader.useDefaultRule = true;
                objCase.setOptions(dmo);
                
                if(objCase != null)
                    listCaseCreate.add(objCase);
            }
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());  Log.get().add(ex, 'Batch_BEConnectorCaseCreationOnAcc.createBECase');
        }
        
        return listCaseCreate;
    }
    
    private Case createBECaseParentAccount(Account objAcc){
        List<Case> listCaseCreate = new List<Case>();
        Case objCase = new Case();
        try{
            if(objAcc != null){
                
                objCase.AccountId = objAcc.parentid ;
                objCase.Status = 'New';
                objCase.Origin = 'System generated';
                objCase.Type = 'Support';
                objCase.Case_Reason_dependent__c = 'Product';
                objCase.Modules__c = 'Integrations';
                objCase.ownerId = system.Label.VA_Team_Account_Setup;
                
                String exceptionReason='';
                String locationId ='';
                String triggerid ='';
                DateTime lastCheckIn;
                String lastCheckIn2='';
                if (objAcc.AccountNumber !=null){
                    locationId = objAcc.AccountNumber;
                }
                triggerid = objAcc.Id;
                String  locationName  = objAcc.name; 
                /*if (objTrig.Exception_Reason__c !=null){
exceptionReason =objTrig.Exception_Reason__c;
}
Datetime exceptionStartDateTime =ObjTrig.Exception_Start_Date_Time__c;
String  triggerName =Objtrig.Trigger_Name__c;
String integrationDetailName =objTrig.Integration_Detail__r.name;*/
                if (objAcc.Latest_Checkin_Date__c !=null){
                    lastCheckIn =objAcc.Latest_Checkin_Date__c;
                    lastCheckIn2 =lastCheckIn.format();
                }
                String possibleSolution ='';  
                String description =  'Location ID: ' + locationId + '\n' +
                    'Location Name: ' + locationName + '\n' +
                    'Exception Reason: ' + exceptionReason + '\n' +
                    //'Trigger Name: ' + triggerName + '\n' +
                    'Trigger ID: ' + triggerid + '\n'+
                    'Last check-in: ' + lastCheckIn2 + '\n' +
                    'Possible Solution: ' + possibleSolution + '\n';
                
                ObjCase.Description = description;
                objCase.Sub_module__c = 'Native';
                objCase.Subject = 'Issue encountered with '+ objAcc.Integration_Type__c +' based Integration';
                
                //BIRDEYE-123110
                Database.DMLOptions dmo = new Database.DMLOptions();
                dmo.AssignmentRuleHeader.useDefaultRule = true;
                objCase.setOptions(dmo);
                
                if(objCase != null)
                    listCaseCreate.add(objCase);
            }
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().add(ex, 'Batch_BEConnectorCaseCreationOnAcc.createBECaseParentAccount');
        }        
        return objCase;
    }
    
    private Case updateBECaseParentAccount(Account objAcc, Case casRec){
        List<Case> listCaseCreate = new List<Case>();
        Case objCase = casRec;
        try{
            String exceptionReason='';
            String locationId ='';
            String  triggerid ='';
            Datetime lastCheckIn ;
            String lastCheckIn2='';
            if (objAcc.AccountNumber !=null){locationId = objAcc.AccountNumber;}
            String  locationName  = objAcc.name;
            triggerid = objAcc.Id;
            //if (objTrig.Exception_Reason__c !=null){   exceptionReason =objTrig.Exception_Reason__c;    }
            /*Datetime exceptionStartDateTime =objAcc.Exception_Start_Date_Time__c;
if (objTrig.Id !=null){

triggerid =Objtrig.Id;
}
String  triggerName =Objtrig.Trigger_Name__c;
String integrationDetailName =objTrig.Integration_Detail__r.name;*/
            if (objAcc.Latest_Checkin_Date__c !=null){
                lastCheckIn =objAcc.Latest_Checkin_Date__c;
                lastCheckIn2 =lastCheckIn.format();
            }
            String possibleSolution ='';  
            String description = ObjCase.Description + '\n'+ 'Location ID: ' + locationId + '\n' +
                'Location Name: ' + locationName + '\n' +
                'Exception Reason: ' + exceptionReason + '\n' +
                //'Trigger Name: ' + triggerName + '\n' +
                'Trigger ID: ' + triggerid + '\n'+
                'Last check-in: ' + lastCheckIn2 + '\n' +
                'Possible Solution: ' + possibleSolution + '\n';
            
            
            ObjCase.Description = description;
            
            
            //BIRDEYE-123110
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.AssignmentRuleHeader.useDefaultRule = true;
            objCase.setOptions(dmo);
            
            if(objCase != null){
                listCaseCreate.add(objCase);
            }
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().add(ex, 'Batch_BEConnectorCaseCreation.updateBECaseParentAccount');
        }        
        return objCase;
    }
    
    private List<Case> updateOpenCases(Account objAcc){
        List<Case> listCase = new List<Case>();
        try{
            for(Case ca : objAcc.cases){
                if(ca.Status == 'Resolved'){
                    ca.Status = 'In Support'; ca.Comments = Label.Integration_Case_Move_Back; listCase.add(ca);
                }
            }
        }catch(Exception e){ Log.get().add(e, 'Batch_BEConnectorCaseCreation.updateOpenCases');}
        return listCase;
    }
    
    private boolean checklocationidOpenCase (id Parentacc,Id Locationidofchild, Map<id, List<Case> > CaseRecparentMap){
        boolean checkmutiplecase =false;
        List<id> locationIds = new List<Id>();
        try{
            if (CaseRecparentMap.get(parentacc) !=null){
                for(Case ca : CaseRecparentMap.get(parentacc)){
                    
                    String Description =ca.Description;
                    if (Description.contains('Trigger ID:')){
                        Pattern mypattern = Pattern.compile('Trigger ID: ([a-zA-Z0-9]+)'); Matcher matcher = mypattern.matcher(description);
                        while (matcher.find()) {
                            String locationId = matcher.group(1); locationIds.add(locationId);
                        }
                    }
                }
                if(!locationIds.contains(Locationidofchild)){  checkmutiplecase =true;  }
            }
            else if (CaseRecparentMap.get(parentacc) ==null) {
                checkmutiplecase =true;
            }
        }catch(Exception e){Log.get().add(e, 'Batch_BEConnectorCaseCreation.checklocationidOpenCase'); }
        
        return checkmutiplecase;
    }
    
}