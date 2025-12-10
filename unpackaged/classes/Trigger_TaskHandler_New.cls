/*
Purpose of class: Trigger handler for Task Trigger
*/
public class Trigger_TaskHandler_New {
    
    public static List<String> listTypeString = new list<String>{'Email','InMail','Inbound Email','Outbound Email'};
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('Trigger_TaskHandler');
    public static boolean isRunTaskTestClass = true;
        
    //populate task type field
    public static void populateType(Task taskObj){
        try{
            //BIRDEYE-97776
            if(taskObj.Subject!=null && (taskObj.Subject.startswith('Email:') || taskObj.subject.contains('[Outreach] [Email]')|| taskObj.Subject.startswith('Sent Email:')|| taskObj.Subject.startswith('LinkedIn Sales Navigator: InMail'))){
                taskObj.Type='Email';
            }
            else if(taskObj.rcsfl__RC_Logging_Type__c!=null && taskObj.rcsfl__RC_Logging_Type__c.equalsignorecase('call')){
                taskObj.Type='Call';
            }
            else if( taskObj.SalesLoft1__Call_Disposition__c!=null && taskObj.SalesLoft1__Call_Disposition__c.contains('call')){
                taskObj.Type='Call'; 
                
            }
            else if(taskObj.Type==null){
                taskObj.Type='Other'; 
            }
            
            if( taskObj.Subject!=null && taskObj.Subject=='Lead Alert Api called'){
                taskObj.Status = 'Completed';
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_TaskHandler_New.populateType\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_TaskHandler_New.populateType');
        }
    }
    
    //Deprecated Active WF to code #BIRDEYE-112842, BIRDEYE-112716
    public static void updateChorusNotesAndEmailActivityAndCallObject(Task taskObj){
        try{
            if(listTypeString.contains(taskObj.type) && (taskObj.Email_Activity__c==null || taskObj.Email_Activity__c==0)){
                taskObj.Email_Activity__c = 1;
            }
            if(string.isNotBlank(taskObj.Subject) && taskObj.Subject.toLowerCase().contains('chorus')){
                taskObj.Type = 'Chorus Notes';
            }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Error -> Trigger -> Trigger_TaskHandler_New.updateChorusNotesAndEmailActivityAndCallObject \n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'Trigger_TaskHandler_New.updateChorusNotesAndEmailActivityAndCallObject');
        }
    }
    
    //Deprecated Active PB to code #
    public static void updatePBTOCodeFieldUpdates(List<Task> taskList, Map<Id, Task> oldTaskMap){
        try{
            if(taskList.size()>0){
                String contact_prefix = Schema.SObjectType.Contact.getKeyPrefix();
                List<Id> taskIds = new List<Id>();
                List<Id> contactIds = new List<Id>();
                List<Id> ownerIds = new List<Id>();
                for(Task tsk:taskList){
                    if((string.isNotBlank(tsk.WhoId) && string.isNotBlank(tsk.Assigned_To_Owner_Department__c) && tsk.Assigned_To_Owner_Department__c.toLowerCase().contains('customer happiness') && string.isNotBlank(tsk.Subject) && tsk.Subject.toLowerCase().contains('outbound') && string.isBlank(tsk.WhatId) && ((String)tsk.WhoId).startsWith(contact_prefix))
                       && (oldTaskMap==null || (oldTaskMap!=null && tsk.WhoId!=oldTaskMap.get(tsk.id).whoId))){
                           contactIds.add(tsk.WhoId);
                       }
                    if(oldTaskMap==null || (oldTaskMap!=null && tsk.OwnerId!=oldTaskMap.get(tsk.Id).OwnerId)){
                        if(oldTaskMap==null){
                            ownerIds.add(userInfo.getUserId());
                        }
                        else{
                            ownerIds.add(tsk.OwnerId);
                        }
                    }
                }
                if(contactIds.size()>0){
                    movePBUpdatesToCode(contactIds);
                }
                if(ownerIds.size()>0){
                    List<User> usrList = [Select Id, Name, UserRoleId, UserRole.Name, UserRole.DeveloperName from User where Id in:ownerIds];
                    if(usrList.size()>0){
                        for(User usr:usrList){
                            if(string.isNotBlank(usr.UserRoleId)){
                                for(Task tsk:taskList){
                                    if(string.isBlank(tsk.OwnerId) && usr.Id==UserInfo.getUserId()){
                                        tsk.Activity_Owner_Role__c = usr.UserRole.Name;
                                    }
                                    if(string.isNotBlank(tsk.OwnerId) && usr.Id==tsk.OwnerId){
                                        tsk.Activity_Owner_Role__c = usr.UserRole.Name;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Error -> Trigger -> Trigger_TaskHandler_New.updateChorusNotesAndEmailActivityAndCallObject \n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'Trigger_TaskHandler_New.updatePBTOCodeFieldUpdates');
        }        
    }
    
    public static void movePBUpdatesToCode(List<Id> contactIds){
        List<Contact> caseRelatedContactList = [Select Id, Name, AccountId, (Select Id, WhoId, WhatId from Tasks where whoId in : contactIds) from Contact where Id in: contactIds];
        if(caseRelatedContactList.size()>0){
            for(Contact cnt:caseRelatedContactList){
                for(Task tsk:cnt.Tasks){
                    if(string.isBlank(tsk.whatId)){
                        tsk.WhatId = cnt.AccountId;
                    }
                }   
            }
        }
    }
    
    //update call counter,email counter and auto activity counter on Lead
    public static void updateCounters(List<Task> taskNew, map<id,task> mapoldtasks){
        Set<Id> settaskId = new Set<Id>();
        Set<Id> setCaseId = new Set<Id>();
        try{
            for(task t : taskNew){
                if(t.subject!=null && t.subject.startswith('Outbound:')){
                    if(t.WhatId<>null && ((String)t.whatId).startswith('500')){                
                        setCaseid.add(t.whatid);
                        settaskId.add(t.id);
                    }
                }
            }
            if(!setCaseId.isempty()){
                updateLeadcase(settaskId,setCaseId); 
            }       
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_TaskHandler_New.updateCounters\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_TaskHandler_New.updateCounters');
        }
    }
    
    Public static void updateLeadcase(Set<id>settaskId, Set<Id>setCaseid){
        map<id,Case> mapCasetoUpdate = new map<id,Case>();
        Case objCase;
        Map<Id,Case> mapCase;
        List<task> taskNew=new List<task>();
        try{ 
            if(!setCaseid.isempty()){
                taskNew = [select whatid from task where id in: setTaskId and whatid in : setcaseid];
                mapCase = new Map<Id,Case>([Select id,last_activity_date_time__c from case where id in: setCaseId]);
                
                for(Task objTask: taskNew){
                    if(mapCase.get(objTask.whatid)<>null){
                        objCase=mapCase.get(objTask.whatid);
                        objCase.last_activity_date_time__c=datetime.now();
                        if(mapCasetoUpdate.get(objCase.Id)!=null ){
                            if(mapCasetoUpdate.get(objCase.Id).last_activity_date_time__c!=null && mapCasetoUpdate.get(objCase.Id).last_activity_date_time__c > objCase.last_activity_date_time__c){
                                objCase.last_activity_date_time__c=mapCasetoUpdate.get(objCase.Id).last_activity_date_time__c;
                                mapCasetoUpdate.put(objCase.id,objCase);
                            }
                        }
                        else{
                            mapCasetoUpdate.put(objCase.id,objCase);
                        }
                    }        
                }
                
                if(!mapCasetoUpdate.isempty()){
                    update mapCasetoUpdate.values();
                } 
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_TaskHandler_New.updateLeadcase\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_TaskHandler_New.updateLeadcase');
        } 
    }
    
    //Changes start here BIRDEYE-53681. Change owner:Om Shankar
    public static void updateStatusOnAccountsLeads(List<Task> NewList, map<id,task> newMap,map<id,task> oldMap){
        Map<Id,id> mapObjectToTaskId = new Map<Id,Id>();
        Set<Id> setleadId = new Set<Id>();
        Set<Id> setConId = new Set<Id>();
        Set<Id> setAccId = new Set<Id>();
        set<Id> setOfOptyId=new Set<Id>();
        set<Id> setOfCreatedIdsCons=new set<Id>();
        set<Id> setOfCreatedIdsLeads=new set<Id>();
        set<Id> setOfCreatedIdsAccs=new set<Id>();
        set<Id> setOfCreatedIdsOpty=new set<Id>();
        List<Lead> leadsToUpdate=new List<Lead>();
        List<Account> accountsToUpdate=new List<Account>();
        try{
            for(task t : NewList){
                if((!(t.subject!=null && t.subject.contains('[Outreach] [Email]')) && ((t.Is_Out_Bound_Call__c==true) || (t.rcsfl__RC_Logging_Type__c==null))) && (oldMap==null || (oldMap!=null && ((t.Whoid!=null && t.WhoId!=oldmap.get(t.Id).Whoid && (oldmap.get(t.Id).Whoid==null || ( oldmap.get(t.Id).Whoid !=null && !(String.valueOf(oldmap.get(t.Id).Whoid).startswith('00Q'))))) || (t.Whatid!=null && t.Whatid!=oldmap.get(t.Id).Whatid))))){
                    if(t.whoid<>null){
                        if(((string)t.whoid).startswith('003')){
                            setConId.add(t.whoid);
                            mapObjectToTaskId.put(t.whoid,t.Id);
                            if(t.Is_Out_Bound_Call__c)
                                setOfCreatedIdsCons.add(t.OwnerId);
                            else
                                setOfCreatedIdsCons.add(t.CreatedById);
                        }                        
                    }
                    
                    if(t.whatid<>null && t.whoid==null){
                        if(((string)t.whatid).startswith('001')){                
                            setAccId.add(t.whatid);
                            mapObjectToTaskId.put(t.whatid,t.Id);
                            if(t.Is_Out_Bound_Call__c)
                                setOfCreatedIdsAccs.add(t.OwnerId);
                            else
                                setOfCreatedIdsAccs.add(t.CreatedById);
                        } 
                        else if(((string)t.whatid).startswith('006')){
                            setOfOptyId.add(t.whatid);
                            mapObjectToTaskId.put(t.whatid,t.Id);
                            if(t.Is_Out_Bound_Call__c)
                                setOfCreatedIdsOpty.add(t.OwnerId);
                            else
                                setOfCreatedIdsOpty.add(t.CreatedById);
                        }                   
                    }                             
                }  
            }
            if(setConId.size()>0 || setAccId.size()>0 || setOfOptyId.size()>0){
                for(Contact con:[select id,Accountid,ACCOUNT.ownerid,ACCOUNT.Engagement_status__c from contact where Id in:setConId AND ACCOUNT.Engagement_status__c='New' AND ACCOUNT.Type='Prospect'  AND ACCOUNT.ownerid IN :setOfCreatedIdsCons AND ACCOUNT.Segment__c IN ('Small Business','Mid Market')]){
                    setAccId.add(con.Accountid);
                    setOfCreatedIdsAccs.add(con.ACCOUNT.ownerid);
                    if(mapObjectToTaskId.get(con.id)!=null){
                        mapObjectToTaskId.put(con.Accountid,mapObjectToTaskId.get(con.id));
                    }
                }
                
                for(Opportunity opp:[select id,Accountid,ACCOUNT.ownerid,ACCOUNT.Engagement_status__c from Opportunity where Id in:setOfOptyId AND ACCOUNT.Engagement_status__c='New' AND ACCOUNT.Type='Prospect'  AND ACCOUNT.ownerid IN :setOfCreatedIdsOpty AND ACCOUNT.Segment__c IN ('Small Business','Mid Market')]){
                    setAccId.add(opp.Accountid);
                    setOfCreatedIdsAccs.add(opp.ACCOUNT.ownerid);
                    if(mapObjectToTaskId.get(opp.id)!=null){
                        mapObjectToTaskId.put(opp.Accountid,mapObjectToTaskId.get(opp.id));
                    }
                }
                
                for(Account accObj:[SELECT Id,Engagement_status__c,Downgrade_Reason__c,Started_Working__c,OwnerId FROM ACCOUNT WHERE ID IN :setAccId AND Engagement_status__c='New' AND Type='Prospect'  AND OwnerId IN :setOfCreatedIdsAccs AND Segment__c IN ('Small Business','Mid Market')]){
                    if(accObj.OwnerId==newMap.get(mapObjectToTaskId.get(accObj.id)).OwnerId){
                        accObj.Engagement_status__c='Working';
                        accObj.Downgrade_Reason__c ='';
                        accObj.Started_Working__c=newMap.get(mapObjectToTaskId.get(accObj.id)).Call_Start_Time__c!=null?newMap.get(mapObjectToTaskId.get(accObj.id)).Call_Start_Time__c:system.now();
                        accountsToUpdate.add(accObj);
                    }
                }
                
            } 
            if(!leadsToUpdate.isempty() || !accountsToUpdate.isempty()){
                if(!accountsToUpdate.isempty()){
                    update accountsToUpdate;
                }
                //isStatusUpdate=false;
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_TaskHandler_New.updateStatusOnAccountsLeads\n',e.getlinenumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_TaskHandler_New.updateStatusOnAccountsLeads');
        } 
    }
    
    /*public static void UpdateLeadAttakTime(List<Task> newList, map<id,task> newMap,map<id,task> oldMap){
        System.debug('UpdateLeadAttakTime');
        Map<Id,id> mapleadToTaskId = new Map<Id,Id>();
        Set<Id> setleadId;
        set<Id> setleadsWithEmail=new set<Id>();
        set<Id> setleadsWithCall=new set<Id>();
        Map<id,Lead> mapOfLeads=new Map<id,Lead>();
        map<Id,datetime> finalmapToSend=new map<Id,datetime>();
        List<Lead> lstLeadToUpdate=new List<Lead>();
        //Set<String> eligibleOwnerUserRole = rolesUsed!=null?GetEligibleRoleNames.returnLikeRoleList(rolesUsed.get('TaskTrig-LAT')):null;
        //the above statement returns - eligibleOwnerUserRole - {'%BDR%', '%CSM%', '%RETENTION%', '%SDR%', '%Sales-Channel-IC%', '%Sales-Commercial-IC%', '%Sales-Enterprise-IC%', '%Sales-MidMarket-IC%', '%Sales-SmallBusiness-IC%'}
        
        try{
            for(task t : newList){   
                //logic to set LAT values based on the task created
                /*if(t.subject!=null && t.type=='Email' && t.whoid!=null && ((string)t.whoid).startswith('00Q') && !(t.CreatedById==System.Label.Marketing_User && t.CreatedById==System.Label.Integration_User 
                && t.CreatedById==System.Label.Marketo_Integration && t.CreatedById==System.Label.Leandata_Integration && t.CreatedById==System.Label.Qualified_Integration)){
                    //setleadId.add(t.whoid);
                    mapleadToTaskId.put(t.whoid,t.Id);
                    setleadsWithEmail.add(t.whoid);
                }
                //logic to set LAT values based on outbound call connected
                else if(t.subject!=null && t.Call_Start_Time__c!=null && t.CallDurationFormula__c!=null 
                        && ((t.SalesLoft1__SalesLoft_Type__c!=null && t.SalesLoft1__SalesLoft_Type__c.equalsignorecase('call') && !(t.CreatedById==System.Label.Marketo_Integration && t.CreatedById==System.Label.Leandata_Integration && t.CreatedById==System.Label.Qualified_Integration)) || (t.rcsfl__RC_Logging_Type__c != null && t.rcsfl__RC_Logging_Type__c.equalsignorecase('call') && t.Is_Out_Bound_Call__c == true)) 
                        && (t.CallType!=null && t.CallType.equalsignorecase('outbound'))&& (oldMap==null||(oldMap!=null && (t.Call_Start_Time__c!=null && t.Call_Start_Time__c!=oldMap.get(t.id).Call_Start_Time__c ))) && t.whoid<>null && (((string)t.whoid).startswith('00Q'))){
                    //setleadId.add(t.whoid);
                    mapleadToTaskId.put(t.whoid,t.Id);
                    setleadsWithCall.add(t.whoId);
                }
                if(Test.isRunningTest() || (t.subject!=null && t.Call_Start_Time__c!=null && t.CallDurationFormula__c!=null && ((t.rcsfl__RC_Logging_Type__c != null && t.rcsfl__RC_Logging_Type__c.equalsignorecase('call') && t.Is_Out_Bound_Call__c == true)) 
                   && (t.CallType!=null && t.CallType.equalsignorecase('outbound'))&& (oldMap==null||(oldMap!=null && (t.Call_Start_Time__c!=null && t.Call_Start_Time__c!=oldMap.get(t.id).Call_Start_Time__c ))) && t.whoid<>null && (((string)t.whoid).startswith('00Q')))){
                    //setleadId.add(t.whoid);
                    mapleadToTaskId.put(t.whoid,t.Id);
                    setleadsWithCall.add(t.whoId);
                }
            }
            System.debug('mapleadToTaskId -> '+mapleadToTaskId);
            System.debug('setleadsWithEmail -> '+setleadsWithEmail);
            
            if(!setleadsWithEmail.isEmpty()|| !setleadsWithCall.isEmpty()){	
                setleadId= new Set<Id>();
                setleadId.addAll(setleadsWithEmail);
                setleadId.addAll(setleadsWithCall);
                //mapOfLeads=new map<Id,LEAD>([Select id,Lead_URL__c,LT_Lead_URL__c,Country,MQL_DateTime__c,Phone,MobilePhone,LeadSource,OwnerId,Started_Working__c,status,Assigned_Date_Time__c,Web_Submit_Date_Time__c,LeadAttackedTime__c,LeadAttackedTimeInHour__c,LeadAttackedTimeInMin__c,Description,Email FROM LEAD WHERE id IN :setleadId  AND (LeadSource='Web Lead' OR Lead_Campaign__c ='tradeshow'  ) AND (Phone!=null OR MobilePhone!=null OR Email!=null) and MQL_DateTime__c!=null and (owner.userrole.name like '%sales rep%' OR owner.userrole.name like '%SDR%' OR owner.userrole.name like '%BDR%'  OR owner.userrole.name like '%CSM%' ) ]);
                mapOfLeads=new map<Id,LEAD>([Select id,Lead_URL__c,LT_Lead_URL__c,Country,MQL_DateTime__c,Phone,MobilePhone,LeadSource,OwnerId,Started_Working__c,status,Assigned_Date_Time__c,Web_Submit_Date_Time__c,LeadAttackedTime__c,LeadAttackedTimeInHour__c,LeadAttackedTimeInMin__c,Description,Email FROM LEAD WHERE id IN :setleadId  AND LeadSource='Web Lead' AND (Phone!=null OR MobilePhone!=null OR Email!=null) and owner.userrole.name != 'Executive']);
            }
            
            if(mapOfLeads!=null && !mapOfLeads.isEmpty()){
                Lead tempLdObj;
                Task tempTaskObj;
                for(id tempId:mapleadToTaskId.keyset()){
                    if(mapOfLeads.get(tempId)!=null){
                        tempTaskObj=newMap.get(mapleadToTaskId.get(tempId));
                        tempLdObj=mapOfLeads.get(tempId);                        
                        if(tempTaskObj.ownerId==tempLdObj.ownerId && ((tempLdObj.Email!=null && setleadsWithEmail.contains(tempLdObj.Id)) || (setleadsWithCall.contains(tempLdObj.Id) && (tempLdObj.Phone!=null || tempLdObj.MobilePhone!=null))))
                        {
                            datetime dt=tempTaskObj.Call_Start_Time__c!=null?tempTaskObj.Call_Start_Time__c:tempTaskObj.createdDate;
                        //    tempLdObj.LeadAttacked__c=true;
                            finalmapToSend.put(tempLdObj.Id,dt);
                            tempLdObj.LeadAttackedTime__c=dt;
                            if(tempLdObj.status=='New'){
                                tempLdObj.status='Working';
                                tempLdObj.Started_Working__c=tempTaskObj.Call_Start_Time__c!=null ? tempTaskObj.Call_Start_Time__c : system.now();
                            }
                            
                            lstLeadToUpdate.add(tempLdObj);
                        }
                    }
                }
            }
            System.debug('CalculationLeadAttack -> '+finalmapToSend);
            if(finalmapToSend!=null &&!finalmapToSend.isempty()){
                CalculationLeadAttack(finalmapToSend);
            }
            if(!lstLeadToUpdate.isEmpty()){
                update lstLeadToUpdate;
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_TaskHandler_New.UpdateLeadAttakTime\n',e.getlinenumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_TaskHandler_New.UpdateLeadAttakTime');
        } 
    }
    
    public static void CalculationLeadAttack(Map<id,datetime> mapLeadAttackTime)
    {
        LeadAttackCalculation.CallLeadAttackCalculation(mapLeadAttackTime);
    }*/
    
    //BIRD-74361
    public static void updateMQLDate(List<Task> newList){
        try{
            List<String> leadIds = new List<String>();
            List<String> contactIds = new List<String>();
            Map<String, Lead> leadMap ;
            Map<String, Contact> ContactMap ;
            List<Task> tasksToUpdate = new List<Task>();
            for(Task rec : newList){
                if(rec.whoId != null){
                    String who = String.ValueOf(rec.whoId);
                    if(who.startsWith('003') || who.startsWith('00Q')){
                        if(who.startsWith('003')){
                            contactIds.add(rec.whoId);
                        }
                        else{
                            leadIds.add(rec.whoId);
                        }
                        tasksToUpdate.add(rec);
                    }
                }
            }
            if(contactIds.size() > 0){
                ContactMap = new Map<String, Contact>([Select Id, Open_Date__c from Contact where Id in : contactIds AND Open_Date__c != null]);
            }
            if(leadIds.size() > 0){
                leadMap = new Map<String, Lead>([Select Id, Open_Date__c from Lead where Id in : leadIds AND Open_Date__c != null]);
            }
            
            if(tasksToUpdate.size() > 0){
                for(Task rec : tasksToUpdate){
                    String who = String.ValueOf(rec.whoId);
                    if(who.startsWith('003') || who.startsWith('00Q')){
                        if(who.startsWith('003') && ContactMap != null && ContactMap.containsKey(who) && ContactMap.get(who).Open_Date__c != null){
                            rec.MQL_Date__c = ContactMap.get(who).Open_Date__c;
                        }
                        else if(who.startsWith('00Q') && leadMap != null && leadMap.containsKey(who) && leadMap.get(who).Open_Date__c != null){
                            rec.MQL_Date__c = leadMap.get(who).Open_Date__c;
                        }
                    }
                }
            }
            
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_TaskHandler_New.updateMQLDate\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_TaskHandler_New.updateMQLDate');
        }
    }
    
}