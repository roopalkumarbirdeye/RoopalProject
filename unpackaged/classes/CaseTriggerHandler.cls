global with sharing class CaseTriggerHandler {
    
    public static Boolean haveIRunAlready = false;
    public static boolean isSelfOnboard = false; 
    public static boolean isEmailSent = false;
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('CaseTriggerHandler');
    public static boolean stopCaseReassignmentForDrocCase = false;
    public static boolean batchVAteamCase = false;
    
    public static UtilityClass uc = new UtilityClass();

    public static void retentionHistoryOfCustomer(List<Case> triggerNew,Map<Id,Case> oldMap){
        try{			
            Set<String> AccountIds= new Set<String>();
            for(Case caseObj : triggerNew){
               if(oldMap==null && caseObj.AccountId!=null && (caseObj.Refund_chargeback_request_amount__c!=null || (caseObj.Case_Reason_dependent__c=='Cancellation' && (caseObj.Status =='Closed' || caseObj.Status =='Closed Saved' || caseObj.Status =='Closed Lost')))){
				   AccountIds.add(caseObj.AccountId);
			   }else if(oldMap!=null && caseObj.AccountId!=null && ((caseObj.Refund_chargeback_request_amount__c!=null && caseObj.Refund_chargeback_request_amount__c!= oldMap.get(caseObj.Id).Refund_chargeback_request_amount__c) || (caseObj.Case_Reason_dependent__c == 'Cancellation' && caseObj.Status!= oldMap.get(caseObj.Id).Status && (caseObj.Status =='Closed' || caseObj.Status =='Closed Saved' || caseObj.Status =='Closed Lost')))){
				   
				   AccountIds.add(caseObj.AccountId);
			   }
            }
            if(AccountIds.size()>0 && Label.RetentionQueueableJobRun =='TRUE'){
                system.enqueueJob(new Queueable_RetentionHistoryData(AccountIds,'Case'));
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.assignCaseOwnerToTCSM\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'CaseTriggerHandler.assignCaseOwnerToTCSM');
        }  
    }

    /* BIRDEYE-98639 -Rollup Helper:NPS Score related changes to Code */
    public static void NPSaverage(List<Case> listCase, Map<Id,Case> oldMap){
        Set<Id> accIdSet = new Set<id>();
        //Set<Id> contactIdSet = new Set<id>();
        //Map<Id, Double> contactTotalScoreMap = new Map<Id, Double>();
        //Map<Id, Integer> contactCountMap = new Map<Id, Integer>();
        for(Case objCase : listCase){
            if(oldMap == null || (oldMap != null && objCase.nps_score__c !=  oldMap.get(objCase.Id).nps_score__c)){
                if(objCase.AccountId != null){
                    accIdSet.add(objCase.AccountId);
                    // contactIdSet.add(objCase.ContactId);
                }  
                /*if (objCase.ContactId != null) {
                    contactIdSet.add(objCase.ContactId);
                    contactTotalScoreMap.put(objCase.ContactId, 0.0);
                    contactCountMap.put(objCase.ContactId, 0);
                }*/
            }
        }    
        //List<Account> accListToUpdate=new List<Account>();
        Map<id, Account> accMapToUpdate = new Map<id, Account >();
        List<Contact> contactList = new List<Contact>();
        if(accIdSet.size() > 0){
            for(AggregateResult res : [SELECT Avg(nps_score__c) can ,accountid FROM Case WHERE isDeleted = false AND nps_score__c != null AND status = 'Closed'AND accountid IN :accIdSet GROUP BY accountid ]) {
                accMapToUpdate.put((Id)res.get('accountid'),new Account(Id=(Id)res.get('accountid'),Average_NPS_Score__c=(Double)res.get('can')));
            }
        }
        //BIRDEYE-153307 Changes Start  - Navy
        /*for(Case objCase :listCase){
            if(objCase.Status == 'Closed' && contactIdSet.contains(objCase.ContactId)){
                Id contactId = objCase.ContactId;
                Double score;
                //score = objCase.Customer_Effort_Score__c;
                contactTotalScoreMap.put(contactId, contactTotalScoreMap.get(contactId) + score);
                contactCountMap.put(contactId, contactCountMap.get(contactId) + 1);
            }
        }/*
        //BIRDEYE-153307 Changes End  - Navy
        /*for (Case objCase : [SELECT Customer_Effort_Score__c, ContactId
                             FROM Case
                             WHERE IsDeleted = false
                             AND Status = 'Closed'
                             AND ContactId IN :contactIdSet 
                             AND Customer_Effort_Score__c != null]) {
                                 
                                 Id contactId = objCase.ContactId;
                                 Double score;
								 score = objCase.Customer_Effort_Score__c;                                 
                                 
                                 contactTotalScoreMap.put(contactId, contactTotalScoreMap.get(contactId) + score);
                                 contactCountMap.put(contactId, contactCountMap.get(contactId) + 1);
                                 system.debug('contactCountMap.get(contactId)'+contactCountMap.get(contactId));
                                 
                             }*/
        /*for (Id contactId : contactTotalScoreMap.keySet()) {
            Double totalScore = contactTotalScoreMap.get(contactId);
            Integer count = contactCountMap.get(contactId);
            system.debug('totalScore'+totalScore+count+'count');
            Double avgScore = (count > 0) ? totalScore / count : 0.0;
            system.debug(avgScore+'avgScore');
            contactList.add(new Contact(Id = contactId, Average_Customer_Effort_Score__c = avgScore));
        }*/
      
       /* for(AggregateResult res : [SELECT ContactId, Avg(Customer_Effort_Score__c) ces FROM Case WHERE isDeleted = false  AND status = 'Closed'AND ContactId IN :contactIdSet GROUP BY ContactId ]) {                        
                Id contactId = (Id)res.get('ContactId');
    Double avgScore = (Double)res.get('ces');
    System.debug('ContactId: ' + contactId + ', Average Score: ' + avgScore);

            contactList.add(new Contact(Id = (Id)res.get('ContactId'), Average_Customer_Effort_Score__c=(Double)res.get('ces')));            
        }*/
        System.debug('contactList --> '+contactList);
        try{
            if(accMapToUpdate !=null && accMapToUpdate.size()>0){
                update accMapToUpdate.values();
            }
            //if(!contactList.isEmpty()){ Database.update(contactList); }
        }catch(DmlException de){System.debug(de);}
    }
    
    // Change for BIRD-1286 // Before Insert
    public static void clearCESAndNPSScoreOnCloneCase(List<case> newList) {
        for (Case caseobj :newList){
            if(caseobj.NPS_Score__c != null && caseobj.Modules__c != 'Detractor' ){
                //caseobj.Customer_Effort_Score__c =null; 
                caseobj.NPS_Score__c = null;   
                caseobj.NPS_Score_Date_Time__c = null;
            }
        }
    }
    
    //BeforeUpdate
    public static void updateautomationflag(List<case> newList,Map<Id,Case> oldMap) {
        for ( Case caseobj :newList){
            if(caseobj.OwnerId !=null && caseobj.OwnerId !=oldMap.get(caseobj.id).OwnerId && ((String)caseobj.OwnerId).startsWith('005') && oldMap.get(caseobj.id).OwnerId  !=null){
                if(caseobj.Auto_Assignment__c != true){
                    caseobj.Auto_Assignment__c=true;
                }
            }
        }
    }
    
    public static void setCaseTypeAndCategory(List<Case> triggerNew){
        for(Case caseObj : triggerNew){
            if(caseObj.Origin=='Email' && caseObj.SuppliedEmail!=null && !(caseObj.OwnerId==Label.Case_Owner_VA_Team_India || caseObj.OwnerId==Label.Label_Case_Owner_Bizz_App_Queue)){
                caseObj.Type='Support';
                caseObj.Case_Reason_dependent__c='Question';
                caseObj.Modules__c = 'Other';
            }
        }
    }
    
    public static void assignCaseOwnerToTCSM(List<Case> triggerNew,Map<Id,Case> oldMap){
        try{
            Set<String> AccountIds= new Set<String>();
            Set<String> UserIds= new Set<String>();
            Set<String> activeMembers= new Set<String>();
            for(Case caseObj : triggerNew){
                if(!batchVAteamCase && caseObj.Auto_Assignment__c != true && validForTCSM(caseObj) && validForReviewResponse(caseObj) && !(caseObj.subject != null && caseObj.subject.startsWith('Created New Location For') && caseObj.OwnerId == label.VA_Team_India)){
                    AccountIds.add(caseObj.AccountId);
                }
            }
            
            if(AccountIds.size()>0){
                MAP<Id,Account> accountMap= new MAP<Id,Account>([SELECT Id,TCSM_rep__c, TCSM_rep__r.IsActive,CC_Rep__c,CC_Rep__r.IsActive FROM Account WHERE Id =:AccountIds]);
                /*for(Account acc : accountMap.values()){
                    if(acc.TCSM_rep__c!=null){
                        UserIds.add(acc.TCSM_rep__c);
                    }
                }
                
                for(Assignment_Groups__c activeMember :[SELECT User__c,User__r.Name FROM Assignment_Groups__c WHERE User__c=:UserIds AND Active__c = 'True' AND User_Active__c = 'True' ORDER BY USER__c]){
                    activeMembers.add(activeMember.User__c);
                }*/
                
                for(Case caseObj : triggerNew){
                    
                    if(validForTCSM(caseObj) && validForReviewResponse(caseObj) && accountMap!=null && accountMap.containsKey(caseObj.AccountId) && 
                       accountMap.get(caseObj.AccountId).TCSM_rep__c !=null &&  accountMap.get(caseObj.AccountId).TCSM_rep__r.IsActive==true && 
                       /*activeMembers.contains(accountMap.get(caseObj.AccountId).TCSM_rep__c) &&*/ caseObj.Modules__c != 'Past Due'){
                           
                           if(!stopCaseReassignmentForDrocCase) caseObj.OwnerId = accountMap.get(caseObj.AccountId).TCSM_rep__c;    
                           caseObj.Auto_Assignment__c = true;
                       }          
                }
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.assignCaseOwnerToTCSM\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.assignCaseOwnerToTCSM');
        }  
    }
    
    public static Boolean validForTCSM(Case caseObj){
        Boolean isValidTCSM = false;
        if(CaseConstant.caseType.contains(caseObj.Type) && CaseConstant.caseCategory.contains(caseObj.Case_Reason_dependent__c) && caseObj.AccountId!=null && !caseObj.status.contains('Closed')){
            isValidTCSM = true;
        }
        return isValidTCSM;
    }
    
    public static Boolean validForReviewResponse(Case caseObj){
        Boolean isReviewResponse = true;
        if(((caseObj.Modules__c!=null && caseObj.Modules__c.equalsIgnoreCase('Review Response')) || (caseObj.Subject!=null && caseObj.Subject.containsIgnoreCase('Review Response'))) && caseObj.Origin!='Dashboard'){
            isReviewResponse = false;
        }
        return isReviewResponse;
    }
    
    public static void createDCORCase(List<Case> triggerNew,Map<Id,Case> oldMap,Map<Id,Case> newMap){
        try{
            Map<id,List<String>>  mapIdTorecipients=new Map<id,List<String>>();            
            set<Id> setOfcase = new  set<Id> ();            
            List<Case> lstCaseToUpdate = new List<Case>();
            map <id,Case> mapIdTcase ;
            Map<string,Detractor_followup_Config__c> cusSetDetractor  = Detractor_followup_Config__c.getall();
            List<Case> lstCasestoCreate = new List<Case>();
            
            for(Case ca : triggerNew){
                if( (ca.accountId !=null  && ca.Account_Status__c=='Active' && ca.nps_score__c<>null && ca.NPS_Score__c <= 7 && ca.nps_score__c!=oldMap.get(ca.id).nps_score__c )&&     
                    (ca.Survey_Type__c=='Implementation' || ca.Survey_Type__c=='Tech Support' || (ca.Survey_Type__c=='Training' && ca.Account_Customer_Segment__c!='Channel' ) ) ){
                    setOfcase.add(ca.Id);
                }
            }
            
            if(!setOfcase.isempty()){
                mapIdTcase = new Map <Id,Case>([SELECT Id,account.onboard_rep__c,account.cc_rep__r.isactive,account.cc_rep__c,contactid,Account.Industry,nps_score__c,Survey_Type__c,Account_Segment__c,AccountId,Account.ACV__c,Owner.email,Account.Birdeye_Entity__c,Account.Customer_Segment__c FROM CASE  Where Id IN :setOfcase ]);
                map<id,Detractor_Survey_Config__mdt> mapcaseDFC = retrieveDetractorFilter(mapIdTCase.values());
                set<id> ownerIds = new Set<Id>();
                map<Id,user> mapIdtoUsers = new map<Id,User>();
                
                for(Detractor_Survey_Config__mdt objDFC: mapcaseDFC.values()){
                    ownerIds.add(objDFC.Case_Owner__c);
                    /*
                    if(objDFC.case_owner__c<>null && objDFC.case_owner__c<>'cc rep')
                        ownerIds.add(objDFC.case_owner__c);
                    if(objDFC.default_case_owner__c<>null)
                        ownerIds.add(objDFC.default_case_owner__c);
                     */   
                }
                
                if(!ownerIds.isempty())
                    mapIdtoUsers = new map<Id,User>([select id,email,manager.email from user where id in:ownerIds and isactive=true]);                    
                
                for(Case caseObj : mapIdTcase.values()){
                    Detractor_Survey_Config__mdt  detractObj = mapcaseDFC.get(caseObj.id);  
                    if(detractObj!=null ){
                        id caseownerid = mapIdtoUsers.containsKey(detractObj.case_owner__c) ? detractObj.case_owner__c : label.Marketing_User;
                        /*
                        if(detractobj.case_owner__c<>'cc rep')
                        { 
                            if(detractObj.case_owner__c<>null && mapIdtoUsers.get(detractObj.case_owner__c)<>null)                   
                                caseownerid= detractObj.case_owner__c;
                            else if(detractObj.default_case_owner__c<>null && mapIdtoUsers.get(detractObj.default_case_owner__c)<>null)                   
                                caseownerid = detractObj.default_case_owner__c;
                        }
                        else if(detractobj.case_owner__c=='cc rep')
                        {
                            if(caseobj.accountid<>null && caseobj.account.cc_rep__r.isactive)
                                caseownerid=caseobj.account.cc_rep__c;
                            else if(detractObj.default_case_owner__c<>null && mapIdtoUsers.get(detractObj.default_case_owner__c)<>null)                   
                                caseownerid = detractObj.default_case_owner__c;
                        }                     
                        */
                        Case newCase = new Case(subject=detractObj.Subject__c);
                        if(caseobj.contactid<>null)
                            newCase.contactid=caseobj.contactid;
                        newCase.ownerid=caseownerid;
                        newCase.NPS_Score__c=caseObj.nps_score__c;
                        newCase.Auto_Assignment__c=(String.isNotBlank(caseownerid) && ((String)caseownerid).startsWith('005'))?true:false;
                        newCase.accountid=caseobj.accountid;
                        newCase.parentid=caseobj.id;
                        newcase.Origin='System generated';
                        newCase.Description='';
                        newCase.type='Support';
                        newCase.Priority= 'Medium';
                        newCase.Case_Reason_dependent__c='Task';
                        newCase.Modules__c='Detractor';     
                        newCase.Survey_Type__c='DCOR';                   
                        lstCasestoCreate.add(newCase);
                        
                        /*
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
                        */
                    }
                }
                
                if(!lstCasestoCreate.isempty()){
                    createDCORCaseQueuebleJOB jobdcor = new createDCORCaseQueuebleJOB(lstCasestoCreate);
                    Id jobId = System.enqueueJob(jobdcor);
                }
                
                if(!mapIdTorecipients.isempty()){
                    sendEmails(mapIdTorecipients,'Case_Assignment_VF_Template');
                }
            }
            
        }       
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.createDCORCase\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.createDCORCase');
        }
    }
    
    @TestVisible private static List<Detractor_Survey_Config__mdt> getDSCSetting(){
        //BIRDEYE-153307 Changes Start  - Navy
		List<Detractor_Survey_Config__mdt> dscList = Detractor_Survey_Config__mdt.getAll().values();        
        //List<Detractor_Survey_Config__mdt> dscList = [SELECT masterlabel,id,Type__c,Subject__c,Customer_Segment__c,Case_Owner__c,Birdeye_Entity__c FROM Detractor_Survey_Config__mdt];
        //BIRDEYE-153307 Changes End  - Navy
        return dscList;
    }
    
    public static Map<Id,Detractor_Survey_Config__mdt>  retrieveDetractorFilter(List<case> Cases){  
        Map<Id,Detractor_Survey_Config__mdt> detractorMetadata = new Map<Id,Detractor_Survey_Config__mdt>();
        //BIRDEYE-153307 Changes Start  - Navy    
        //List<Detractor_Survey_Config__mdt> dscData = [SELECT masterlabel,id,Type__c,Subject__c,Customer_Segment__c,Case_Owner__c,Birdeye_Entity__c FROM Detractor_Survey_Config__mdt WHERE Type__c != 'Auto NPS'];
        List<Detractor_Survey_Config__mdt> dscData = getDSCSetting();
        //BIRDEYE-153307 Changes End  - Navy
        for(Case eachCase : Cases){ 
            for(Detractor_Survey_Config__mdt eachDcor : dscData){
                system.debug('eachDcor.Type__c>>>>'+eachDcor.Type__c);
                if(eachDcor.Type__c != 'Auto NPS'){ //BIRDEYE-153307 Changes Start  - Navy
                    if(eachCase.Account.Birdeye_Entity__c == eachDcor.Birdeye_Entity__c){
                        if((eachCase.Survey_Type__c == 'Training' && eachCase.Survey_Type__c == eachDcor.Type__c )){
                            detractorMetadata.put(eachCase.Id,eachDcor);
                            break;
                        }
                        else if(((eachCase.Survey_Type__c == 'Implementation' && eachCase.Survey_Type__c == eachDcor.Type__c ))){
                            if(eachDcor.Customer_Segment__c.containsIgnoreCase(eachCase.Account.Customer_Segment__c )){
                                detractorMetadata.put(eachCase.Id,eachDcor);
                                break;  
                            }   
                        }
                        else if(eachCase.Survey_Type__c == 'Tech Support' && eachCase.Survey_Type__c == eachDcor.Type__c){
                            if(eachDcor.Customer_Segment__c.containsIgnoreCase(eachCase.Account.Customer_Segment__c )){
                                detractorMetadata.put(eachCase.Id,eachDcor);    
                                break;  
                            }   
                        }
                    }
            	}//BIRDEYE-153307 Changes End  - Navy
            }   
        }   
        System.debug('detractorMetadata --> '+detractorMetadata);   
        return detractorMetadata;   
    }
    
    public static void SyncJIRAwithSFDC(List<Case> TriggerNew,  Map<Id, Case> TriggerOldMap){
        // BIRDEYE-153307 Changes Start  - Navy
        List<Sync_JIRA_Fields__mdt> lstSyncFlds = [select field_name__c from Sync_JIRA_Fields__mdt];
        //List<Sync_JIRA_Fields__mdt> lstSyncFlds = Sync_JIRA_Fields__mdt.getAll().values(); 
        //BIRDEYE-153307 Changes End  - Navy
        List<case> lstEmpty = new List<case>();
        List<case> lstCasestoUpdate = new List<Case>();
        
        try{          
            for(case objCase : triggerNew){        
                for(Sync_JIRA_Fields__mdt sync: lstSyncFlds){
                    system.debug(sync.field_name__c);
                    if(objCase.JIRA_ticket_id__c<>null && objCase.get(sync.field_name__c)<>triggerOldmap.get(objCase.id).get(sync.field_name__c))
                    {
                        lstCasestoUpdate.add(objCase);
                        break;
                    }
                }        
            }
            
            if(!lstcasestoUpdate.isempty()){
                if(!Test.isRunningTest()){
                    JCFS.API.pushUpdatesToJira(lstcasestoUpdate,lstEmpty); // SFDC push to JIRA
                }
            } 
            
        }                     
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.SyncJIRAwithSFDC\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.SyncJIRAwithSFDC');
            system.debug(ex.getmessage());
        }
    }
    
    
    @future (callout = true)
    public static void onAfterUpdate(List<Id> contactIds){
        
        System.debug('--contactIds--'+contactIds);
        List<Contact> lstContact = [select id,FirstName,LastName,Email,Phone,Account.AccountNumber from Contact where id in : contactIds]; 
        
        for(Contact objContact:lstContact){
            HttpRequest  objReq = new HttpRequest();
            HttpResponse objRes = new HttpResponse();
            String result='';
            String requestBodyJson = '';
            
            System.debug('name--'+objContact.FirstName+' -- email -- '+objContact.email);
            
            if(objContact != null){
                JSONGenerator gen = JSON.createGenerator(true);
                gen.writeStartObject();
                
                gen.writeStringField('name', objContact.get('FirstName') != null ? (String)objContact.get('FirstName') : '');
                gen.writeStringField('firstName',objContact.get('FirstName') != null ? (String)objContact.get('FirstName') : '');
                gen.writeStringField('lastName', objContact.get('LastName') != null ? (String)objContact.get('LastName') : '');
                gen.writeStringField('emailId', objContact.get('Email') != null ? (String)objContact.get('Email') : '' ); 
                gen.writeStringField('phone',  objContact.get('Phone') != null ? (String)objContact.get('Phone') : '' ); 
                
                gen.writeEndObject();
                requestBodyJson = gen.getAsString();
            }
            
            System.debug('---requestBodyJson--- '+ requestBodyJson);
            
            /*objReq.setEndPoint(Master_Config__c.getInstance('CustomerCheckinAPIEndpoint').FieldValue__c);
            objReq.setMethod('POST');
            objReq.setHeader('Content-Type', 'application/json');
            objReq.setHeader('Accept','application/json');
            objReq.setBody(requestBodyJson);*/
            
            objReq = UtilityClass.createRequest('POST', Master_Config__c.getInstance('CustomerCheckinAPIEndpoint').FieldValue__c, objContact.Account.AccountNumber, null, requestBodyJson, null);
            
            String response;
            if(!Test.isRunningTest()){
                objRes = new Http().send(objReq); 
            }
            response = objRes.getBody();
            
            System.debug('Resp---' + response);
            System.debug('Status Code---'+objRes.getStatusCode());
            
            if(objRes.getStatusCode() == 200){
                result = 'Review request is successfully sent';                
            }else{
                JSONParser parser = JSON.createParser(response);
                while (parser.nextToken() != null) {
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'message')) {
                        // Get the value.
                        parser.nextToken();
                        // Get the text value from message json.
                        result += parser.getText();
                    }
                }
            }
            Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+response, 'CaseTriggerHandler.onAfterUpdate', objContact.Id);
            System.debug('result---' + result);
        }
        Log.get().publish();
    }  
    
    // Check closed case check in criteria : 26 OCT 2018 : for trigger invocation only
    public static void closedCaseCheckIn( List<Case> TriggerNew,  Map<Id, Case> TriggerOldMap){
        List<Id> caseIds = new List<Id>();
        Set<Id> contactIds = new Set<Id>();
        
        for(case cas : triggernew){               
            if(cas.Checkin_request_sent__c == false && ( cas.NPS_Score__c == 9 || cas.NPS_Score__c == 10) 
               && cas.NPS_Score__c != TriggerOldMap.get(cas.Id).NPS_Score__c
               && cas.isClosed && cas.Account_Status__c == 'Active' && cas.ContactId != null                
               && ( (cas.contactemail != null) || (caseCheckinConfig().Sms_enabled__c && (cas.contactphone != null || cas.contactmobile != null)) )
               && ((cas.Survey_Type__c == 'Training' || cas.Survey_Type__c == 'Tech Support'  || cas.Survey_Type__c == 'Implementation' ) && cas.Reopen_Case_Counter__c <= 2  )
              ){
                  caseIds.add(cas.Id); 
                  contactIds.add(cas.contactId);
              }  
        }
        
        if(caseIds.size() > 0){
            checkInAsync(caseIds);
            if(contactIds.size()>0){
                sendReferral(contactIds);
            }
        }           
    }
    
    @future(callout=true)
    public static void sendReferral(Set<Id> contactIds){
        try{
            for(Id conId:contactIds){
                //ReferralTracking.sendReferral(conId);
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.callReferralFuntion\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  Log.get().publish(ex, 'CaseTriggerHandler.sendReferral'); 
        }
    }
    
    @AuraEnabled
    public static wrapperClass getCase(Id caseId){
        
        wrapperClass wrap=new wrapperClass();
        Case caseObj=[SELECT ContactId,contact.MobilePhone,contact.Phone,contact.Email,Case_Reason_dependent__c,Modules__c,Account_Status__c,IsClosed,NPS_Score__c,Reopen_Case_Counter__c FROM Case Where Id=:caseId];
        wrap.caseObj=caseObj;
        
        String profileId = UserInfo.getProfileId();
        Profile prof=[Select Name from Profile where Id=:profileId];
        wrap.profileName=prof.Name;
        
        Case_checkin_config__c checkconfig=[SELECT Id,Case_CheckIn__c,Sms_enabled__c FROM Case_checkin_config__c];
        wrap.smsconfig = checkconfig.Sms_enabled__c;
        return wrap;
        
    }
    
    public class wrapperClass{
        @AuraEnabled
        public Case caseObj;
        @AuraEnabled
        public string profileName;
        @AuraEnabled
        public boolean smsconfig;
        
        
        public wrapperClass(){
            smsconfig=false;
        }
    }
    
    // Case check in: detail Js button manual action
    @AuraEnabled
    webservice static string closedCaseCheckInAction(String[] caseIds) {
        return CheckInApiCall(caseIds, true);
    }
    
    // @future call form trigger 
    @future (callout = true)
    public static void checkInAsync(List<Id> caseIds){
        CheckInApiCall(caseIds, false);        
    }
    
    // Added closed case check in API call : 26 OCT 2018, Invoking after update case.
    public static String CheckInApiCall(List<Id> caseIds, Boolean buttonAction){
        String APICallMessage = '';
        try{
            // Get custom setting configuration            
            Case_checkin_config__c checkinconfig = caseCheckinConfig();
            
            List<Case> ClosedCases = new List<Case>();
            List<Task> Activities = new List<Task>();
            
            for(Case objcase :[SELECT Id, CaseNumber, Checkin_request_datetime__c, Checkin_request_sent__c, ContactId, Contact.FirstName, Contact.LastName, ContactEmail, ContactPhone, ContactMobile,Check_IN_API_Status_Code__c, Account.AccountNumber FROM Case WHERE Id IN : caseIds]){
                
                HttpRequest  objReq = new HttpRequest();
                HttpResponse objRes = new HttpResponse();
                String requestBodyJson = '';
                
                System.debug('## name--'+objcase.Contact.Lastname+' -- email -- '+objcase.ContactEmail);
                Map<String, Object> postData = new Map<String, Object>{
                    'additionalParams'=> new Map<String, Object>{
                        'contactType'=> checkinconfig.Tag__c
                            }                                    
                }; 
                postData.put('smsEnabled', ((checkinconfig.Sms_enabled__c) ? 1 : 0) );
                
                if(String.isNotBlank(objcase.ContactPhone) || String.isNotBlank(objcase.ContactMobile)){
                    postData.put('phone', (String.isNotBlank(objcase.ContactPhone) ? objcase.ContactPhone : objcase.ContactMobile) );
                }
                if(String.isNotBlank(objcase.ContactEmail)){
                    postData.put('emailId', objcase.ContactEmail);
                }
                
                postData.put('name', ((String.isNotBlank(objcase.Contact.FirstName) ? objcase.Contact.FirstName : '')+' '+objcase.Contact.LastName) );
                
                requestBodyJson = JSON.serialize( postData );
                
                System.debug('##---requestBodyJson--- '+ requestBodyJson);
                String apiEndPoint = checkinconfig.Api_url__c+'?api_key='+ checkinconfig.Api_key__c +'&bid='+checkinconfig.BusinessId__c;
                /*objReq.setEndPoint(apiEndPoint);
                
                if(checkinconfig.Api_timeout__c != null)
                    objReq.setTimeout((Integer)checkinconfig.Api_timeout__c);
                
                objReq.setMethod('POST');
                objReq.setHeader('Content-Type', 'application/json');
                objReq.setHeader('Accept','application/json');
                objReq.setBody(requestBodyJson);*/
                
                objReq = UtilityClass.createRequest('POST', apiEndPoint, objcase.Account.AccountNumber, (Integer)checkinconfig.Api_timeout__c, requestBodyJson, null);
                
                String response;
                Integer status = null;
                String apiStatus = 'Failed';
                
                if(!Test.isRunningTest()){
                    objRes = new Http().send(objReq); 
                    response = objRes.getBody();     
                    status = objRes.getStatusCode(); 
                }else{
                    status = 200;
                    response = '{ \"customerId\": \"50841179\", \"checkinUrl\" : null }';
                }                                
                System.debug('## Resp---' + response);
                Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                objcase.Check_IN_API_Status_Code__c = String.valueOf(status);
                if(status == 200){
                    apiStatus = 'Success';                      
                    objcase.Checkin_request_sent__c = true;
                    objCase.Checkin_request_datetime__c=datetime.now();
                    //ClosedCases.add(objcase);
                //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+status+'\n'+'Response body : '+response, 'CaseTriggerHandler.CheckInApiCall', objcase.Id);
                	Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'CaseTriggerHandler.CheckInApiCall', objcase.Id);
                }else{
                    APICallMessage = 'Checked In Failed: \n';
                    if(reponseData.containsKey('message')){
                        APICallMessage += String.valueOf( reponseData.get('message') );
                    }
                    batchProcessUtil.sendErrorNotificationEmail ('CheckinOnCaseClosed (Case Trigger) > CaseTriggerHandler.closedCaseCheckIn \n', APICallMessage );
                //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message : '+APICallMessage, 'CaseTriggerHandler.CheckInApiCall', objcase.Id);
                	Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message : '+APICallMessage, 'CaseTriggerHandler.CheckInApiCall', objcase.Id);
                }                   
                ClosedCases.add(objcase);
                Activities.add(new task(
                    Subject = ('Case: '+objcase.casenumber+' | Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                    Description = (apiStatus+'\n\n Endpoint: \n'+ apiEndPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+status ),
                    WhatId = objcase.Id
                ));                       
            }
            
            if(Activities.size() > 0){
                //insert Activities;
                system.enqueuejob(new CaseQueueableJob(Activities));
            }
            
            if(ClosedCases.size() > 0){
                update ClosedCases;
            }
            Log.get().publish();
            
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: CheckinOnCaseClosed (Case Trigger) > CaseTriggerHandler.closedCaseCheckIn \n',  ( e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString() )  );
            Log.get().publish(e, 'CaseTriggerHandler.CheckInApiCall'); 
            APICallMessage = 'Checked In Failed: \n'+e.getMessage();
            System.debug('CheckinOnCaseClosed Case Trigger > CaseTriggerHandler.closedCaseCheckIn Error Message: ' + e.getMessage());    
            System.debug('CheckinOnCaseClosed Case Trigger > CaseTriggerHandler.closedCaseCheckIn Error Cause: ' + e.getCause());    
            System.debug('CheckinOnCaseClosed Case Trigger > CaseTriggerHandler.closedCaseCheckIn Error Line number: ' + e.getLineNumber());    
            System.debug('CheckinOnCaseClosed Case Trigger > CaseTriggerHandler.closedCaseCheckIn Error Stack trace: ' + e.getStackTraceString());  
        }
        
        if(buttonAction){
            return APICallMessage;
        }else{
            return '';
        } 
    }
    
    // Case check in config settings
    public static Case_checkin_config__c caseCheckinConfig(){
        Case_checkin_config__c caseCheckinConfig = new Case_checkin_config__c();
        if(Case_checkin_config__c.getInstance('Closed Case check-in') != null){
            caseCheckinConfig = Case_checkin_config__c.getInstance('Closed Case check-in');
        }
        return caseCheckinConfig;
    }
    
    public static void changeOwnerFromRetentionTeam(list<Case> lstNewCases, map<Id, Case> mapOldCases){
        Set<Id> accIdSet = new Set<Id>();
        //Map<Id, Id> caseIdToAccIdSet = new Map<Id, Id>();
        List<Case> updateCase = new List<Case>();
        for (Case caseObj : lstNewCases ){
            if(String.valueOf( caseObj.OwnerId ).startsWith('00G') && case.AccountId != null && (String.valueOf(caseObj.OwnerId) == label.Retention_Team_Queue_ID || String.valueOf(caseObj.OwnerId) == label.Retention_Team_AU_UK_QueueId)){
                //caseIdToAccIdSet.put(caseObj.Id, caseObj.AccountId);
                accIdSet.add(caseObj.AccountId);
                updateCase.add(caseObj);
            }
        }
        if(updateCase.size() > 0){
            Map<Id, Account> accMap = new Map<Id, Account>([Select Id, Name,CurrencyIsoCode,Birdeye_Entity__c, ACV__c From Account Where Id In: accIdSet]);
            Decimal acvUSD = 0;
            for( Case caseObj : updateCase){
                Account acc = accMap.get(caseObj.AccountId);
                acvUSD = uc.convertToUSD(acc.CurrencyIsoCode ,acc.ACV__c);
                if(String.valueOf(caseObj.OwnerId) == label.Retention_Team_Queue_ID  && acvUSD >= 5000.00){
                    caseObj.OwnerId = label.Retention_Team_5K_ARR_Queue_Id;
                }else if(String.valueOf(caseObj.OwnerId) == label.Retention_Team_AU_UK_QueueId  && acvUSD < 3500.00){
                    caseObj.OwnerId = label.Retention_Team_AU_3_5_K_ARR;
                }
            }
        }
    }
    
    // Added  By Govind Thathera - 05/02/2017
    public static void assignCaseUsingRoundRobin( list<Case> lstNewCases, map<Id, Case> mapNewCases, list<Case> lstOldCases, map<Id, Case> mapOldCases ){
        Map<Id, Id> caseOwners = new Map<Id, Id>();
        
        for (Case caseObj : lstNewCases ){
            if( !caseObj.Auto_Assignment__c ){
                if (Trigger.isUpdate) {
                    if (caseObj.OwnerId != mapOldCases.get(caseObj.id).OwnerId) {
                        caseOwners.put(caseObj.Id, caseObj.OwnerId);
                    }
                } else {
                    caseOwners.put(caseObj.Id, caseObj.OwnerId);
                }
            }
            else if( Trigger.isUpdate && String.valueOf( caseObj.OwnerId ).startsWith('00G') && caseObj.OwnerId != mapOldCases.get(caseObj.id).OwnerId )
            {
                caseOwners.put(caseObj.Id, caseObj.OwnerId);
            }else if(Trigger.isInsert && String.valueOf( caseObj.OwnerId ).startsWith('00G')) {
                caseOwners.put(caseObj.Id, caseObj.OwnerId);
            }
            
        }
        
        if(!caseOwners.isEmpty()){
            CaseAssignmentGroupAssistant assistant = new CaseAssignmentGroupAssistant(caseOwners);
            Map<Id, Id> newAssignments = assistant.newOwnerAssignments();
            
            List<Case> CasesToUpdate = new List<Case>([
                SELECT Id,OwnerId,Type,Subject,Modules__c,Origin,Case_Reason_dependent__c,AccountId,status,Auto_Assignment__c,SuppliedName,ContactEmail FROM Case WHERE Id in :newAssignments.keySet()]
                                                     );
            for (Case caseObj : CasesToUpdate) {
                caseObj.OwnerId = newAssignments.get(caseObj.Id);
                caseObj.Auto_Assignment__c = true;
            }
            if (Trigger.isInsert) {
                assignCaseOwnerToTCSM(CasesToUpdate,null);
            }
            
            try {
                if (CasesToUpdate.size() > 0) {
                    haveIRunAlready = true;
                    update CasesToUpdate;
                    update assistant.groupMembersToUpdate();
                    notifyCancelRecords(CasesToUpdate,caseOwners, mapOldCases);
                }
            } catch (DMLException e) {System.debug('The following exception has occurred: ' + e.getMessage());}
        }
    }
    
    public static void notifyCancelRecords(List<Case> CasesToUpdate, Map<Id,Id> caseOwners, map<Id, Case> mapOldCases){
        try{
            SET<Id> userIds = new SET<Id>();
            for(Case caseVal : CasesToUpdate){
                // (mapOldCases == null || mapOldCases.get(caseVal.Id).Case_Reason_dependent__c!= 'Cancellation') && 
                if(caseVal.Case_Reason_dependent__c=='Cancellation' &&  caseOwners.containsKey(caseVal.Id) && (caseOwners.get(caseVal.Id) == System.label.Retention_Team_QueueId || caseOwners.get(caseVal.Id) == System.label.Retention_Team_AU_UK_QueueId)){
                    userIds.add(caseVal.OwnerId);
                }
            }
            MAP<Id,Assignment_Groups__c> mapAssignmentMembers = new MAP<Id,Assignment_Groups__c>();
            if(userIds.size()>0){
                LIST<Assignment_Groups__c> listRetentionMembers = new LIST<Assignment_Groups__c>([SELECT Id,Name, User__c, User__r.Name, User__r.Email,Calender_Link__c from Assignment_Groups__c WHERE Group_Name__r.Name in ('Retention Team','Retention Team AU UK') AND Active__c='True' AND User_Active__c='True']);
                for(Assignment_Groups__c member : listRetentionMembers){
                    mapAssignmentMembers.put(member.User__c, member);
                }
            }        
            List<Case> casesForVATeam = new List<Case>();
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            for(Case caseVal : CasesToUpdate){
                if(caseVal.Case_Reason_dependent__c=='Cancellation' &&  caseOwners.containsKey(caseVal.Id) && (caseOwners.get(caseVal.Id) == System.label.Retention_Team_QueueId || caseOwners.get(caseVal.Id) == System.label.Retention_Team_AU_UK_QueueId)){
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    if(caseVal.ContactEmail!=null){
                        caseVal.SuppliedName = (caseVal.SuppliedName==null) ? '' :caseVal.SuppliedName;
                        String emailBody = 'Dear '+caseVal.SuppliedName+'<br/><br/>';
                        //emailBody += 'I am sorry to hear you want to cancel your Birdeye subscription.I am a product specialist and will assist you with the cancelation process. Unfortunately, we are not able to cancel accounts like yours via email but I would be happy to discuss your options via phone. Please click here to book a brief call to discuss next steps ';
                        emailBody += System.label.Notify_Email_Cancellation;
                        if(mapAssignmentMembers.containsKey(caseVal.OwnerId) && mapAssignmentMembers.get(caseVal.OwnerId).User__c!=null ){
                            emailBody += '<a href="'+mapAssignmentMembers.get(caseVal.OwnerId).Calender_Link__c+'">click here</a><br/><br/>';
                            emailBody += 'Regards <br/>'+mapAssignmentMembers.get(caseVal.OwnerId).User__r.Name;
                            mail.setReplyTo( mapAssignmentMembers.get(caseVal.OwnerId).User__r.Email );
                        }                   
                        mail.setHtmlBody(emailBody);  
                        mail.setsubject('Birdeye acknowledgement');
                        mail.setUseSignature(false);
                        mail.setWhatId(caseVal.Id);
                        //mail.setOrgWideEmailAddressId(caseVal.Id);
                        mail.setToAddresses(new List<String>{caseVal.ContactEmail});    
                        system.debug('------------->'+Json.serialize(mail));   
                        //Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail});  
                        //system.debug('------------->'+Json.serialize(results));
                        emailList.add(mail);                  
                        //Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail}); 
                    //    casesForVATeam.add(caseVal);
                    }
                    casesForVATeam.add(caseVal);
                }
            }
            if(emailList.size() > 0){
                Messaging.sendEmail(emailList);
            }
            if(casesForVATeam.size()>0){
                system.enqueueJob(new Queueable_Case(casesForVATeam));
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.notifyCancelRecords\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.notifyCancelRecords'); system.debug(ex.getStackTraceString()+'------------->'+ex.getMessage());
        }
    }
    
    //Notify CCRep of Cancellation Case- Channel Account
    public static void notifyCCRep(List<Case> triggerNew, Map<Id,Case> oldMap){
        Set<Id> accIds = new Set<Id>();
        List<Case> lstCase = new List<Case>();
        Map<Id,Account> mapAcc;        
        
        for(Case c: triggerNew){
            if(c.Type=='Support' && c.Case_Reason_dependent__c=='Cancellation' && c.Account_Segment__c=='Channel'){
                accIds.add(c.accountid);
                lstCase.add(c);
            }    
        }
        
        if(!accIds.isempty()){
            Messaging.SingleEmailMessage mail;
            List<Messaging.SingleEmailMessage> allmsg;
            List<String> recipients;
            allmsg = new List<Messaging.SingleEmailMessage>();
            EmailTemplate Etemp = [Select id from emailtemplate where developername='Cancellation_C']; 
            mapAcc =  new Map<id,Account>([Select cc_rep__c from account where id in : accIds and cc_rep__c<>null ]);
            
            for(case c : lstcase){
                Account objAcc = mapAcc.get(c.Accountid);
                if(objAcc<>null){
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateID(Etemp.id);                     
                    mail.setToAddresses(recipients);                
                    mail.setTargetObjectId(objAcc.cc_rep__c);
                    mail.setWhatId(c.id);
                    mail.setsaveasActivity(false);                
                    system.debug(mail);
                    allmsg.add(mail);
                }    
                
            }
            
            if(!allmsg.isempty()){   
                system.debug('sending');
                Messaging.sendEmail(allmsg,false); 
            } 
            
        }
        
    }
    //Update cancellation case date/reason on account
    public static void updateAccountCancellationFlds(List<Case> triggerNew, Map<Id,Case> oldMap){
        Set<id> setAccIds = new Set<Id>();
        Map<Id,Account> mapAcc;
        List<Case> lstCase = new List<Case>();
        
        for(case objCase: triggernew){
            if(objCase.Case_Reason_dependent__c=='Cancellation' && (oldMap==null || objCase.isClosed<>oldmap.get(objCase.id).isClosed ||  objCase.Modules__c<>oldmap.get(objCase.id).Modules__c || objCase.Case_Reason_dependent__c<>oldmap.get(objCase.id).Case_Reason_dependent__c))
            {
                setAccIds.add(objCase.accountid);
                lstCase.add(objCase);
            }
        }
        
        if(!setAccIds.isempty()){
            mapAcc = new Map<Id,Account>([Select Cancellation_Requested_On__c,Cancellation_Description__c from Account where id in : setAccIds]);
            
            for(Case objCase: lstCase){
                Account objAcc = mapAcc.get(objCase.accountid);
                Date crDate = (objCase.createddate).date();
                system.debug(objAcc);
                
                if(objAcc<>null){
                    if(objAcc.Cancellation_Requested_On__c==null){
                        objAcc.Cancellation_Requested_On__c=crDate;
                        
                        if(objCase.modules__c<>null){
                            objAcc.Cancellation_Description__c=objCase.modules__c;
                        }
                        else{
                            objAcc.Cancellation_Description__c='';
                        }
                    }
                    else if(objAcc.Cancellation_Requested_On__c<=crDate){
                        objAcc.Cancellation_Requested_On__c=crDate;
                        if(objCase.modules__c<>null){
                            objAcc.Cancellation_Description__c=objCase.modules__c;
                        }
                        else{
                            objAcc.Cancellation_Description__c='';
                        }
                    }
                }
            }
            update mapAcc.values();
        }
        
    } 
    // update integration status as working if all integration cases closed 
    public static void updateAccIntegrationStatus(List<Case> triggerNew, Map<Id,Case> oldMap){
        set<id> setaccIds = new Set<id>();
        List<Account> lstAcc;
        List<Account> lstAcctoUpdate = new List<Account>();
        
        for(case objCase : triggerNew){
            if(objCase.isclosed==true && objcase.accountid<>null && objCase.isclosed<>oldMap.get(objCase.id).isclosed && objCase.Integration_detail__c<>null && objCase.integration_status__c=='Active')
            {
                setaccIds.add(objCase.AccountId);
            }    
        }
        
        if(!setaccIds.isempty()){
            lstAcc = new List<Account>([Select id,Integration_Status__c,(select id,integration_detail__r.status__c from cases where isclosed=false and integration_detail__c<>null and Integration_detail__r.Integration_type__c='3rd Patry - Sikka') from Account where id in : setaccIds and account_status__c='Active']);
            
            for(Account objAcc : lstAcc){
                // have active integrations and zero open integration cases
                if(objAcc.cases.size()==0)
                {
                    objAcc.Integration_Status__c='Working';    
                    lstAcctoUpdate.add(objAcc);
                }    
            }  
            
            if(!lstAcctoUpdate.isempty()){
                update lstAcctoUpdate;    
            }
            
        }            
    } 
    
    // Set Cc Rep Email field : 26 Sept 2018
    public static void setCcRepEmail(List<Case> NewCase){
        Set<Id> accountIds = new Set<Id>();
        Map<Id, Account> parentAccounts = new Map<Id, Account>();
        
        for(Case ca : NewCase){
            if(ca.accountid<>null)        
                accountIds.add(ca.AccountId);
        }      
        
        parentAccounts = new Map<Id, Account>([SELECT Id, CC_Rep__r.Email FROM Account WHERE Id IN : accountIds AND CC_Rep__c != null AND CC_Rep__r.isActive=true ]);
        
        if(!parentAccounts.values().isempty()){          
            for(Case ca : NewCase){
                if(parentAccounts.get(ca.AccountId)<>null)
                    ca.cc_rep_email__c = parentAccounts.get(ca.AccountId).CC_Rep__r.Email;            
            }
        }
    }
    
    //method to set ccrep and onboardrep for Self Onboarded accounts
    public static void setCCRepForSelfOnboarded(List<Case> NewCase,Map<Id,Case> oldMap){
        try{
            if(!isSelfOnboard){
                List<account> lstAccountToUpdate = new List<account>();
                Map<id,Id> mapAccIdToOwnerId= new map<Id,id>();
                
                for(Case ca : NewCase){
                    string groupIdCase=oldMap.get(ca.id).OwnerId;
                    string ownerIdCase=ca.OwnerId;
                    if(ca.accountid<>null && groupIdCase.startsWith('00G') && ownerIdCase.startsWith('005') && ca.Auto_Assignment__c==true &&  ca.Case_Reason_dependent__c=='Onboard' && ca.Modules__c=='New Onboard' && ca.Type=='Support' && ca.Sub_module__c=='Self-Onboarded'){
                        
                        mapAccIdToOwnerId.put(ca.AccountId,ca.OwnerId);
                    }
                }
                
                if(!mapAccIdToOwnerId.isempty()){          
                    for(Id accId : mapAccIdToOwnerId.keyset()){
                        
                        Id ownerid = mapAccIdToOwnerId.get(accId);  
                        system.debug(ownerid);
                        Account accObj= new Account(Id=accId,CC_Rep__c=ownerid,Onboard_Rep__c=ownerid); 
                        
                        if(!lstAccountToUpdate.contains(accobj))
                            lstAccountToUpdate.add(accObj);
                    } 
                    
                    
                    if(lstAccountToUpdate.size()>0){
                        update lstAccountToUpdate;
                        isSelfOnboard=true;
                    }
                    
                }
                
            }  
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('setCCRepOnPartner(Case Trigger) > CaseTriggerHandler.setCCRepForSelfOnboarded\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.setCCRepForSelfOnboarded');
        }
    }
    
    // method to send survey using checkin API for training,tech support and onboard cases
    public static void onUpdatesendSurvey(List<Case> triggerNew, Map<Id,Case> oldMap){
        List<Id> caseIds = new List<Id>();
        for(case objCase : triggerNew){
            if(objCase.SendNPSSurvey__c!=null && !(objCase.SendNPSSurvey__c.contains('Failed')) && objCase.SendNPSSurvey__c<>oldMap.get(objCase.id).SendNPSSurvey__c)
            {
                caseIds.add(objCase.id);
            }    
        }
        
        if(!caseIds.isempty()){
            sendSurveyNPS(caseIds);
        }            
    } 
    
    //@future(callout=true)
    public static void sendSurveyNPS(List<Id> caseIds){
        System.enqueueJob(new Queueable_SendNPSSurvey (caseIds));
    }
    
    //to Send email to owner and its manager for Auto NPS where we get detractor
    public static void EmailToOwnerManager(List<Case> NewCase,Map<Id,Case> newMap,Map<Id,Case> oldMap){
        try{
            if(!isEmailSent){
                
                Map<id,List<String>>  mapIdTorecipients=new Map<id,List<String>>();                
                set<Id> setOfcase =new  set<Id> ();
                set<Id> setOfOwners = new set<Id>();
                map <id,Case> mapIdTcase ;
                map<Id,User> mapIdToUser;
                Map<string,Detractor_followup_Config__c> cusSetDetractor  = Detractor_followup_Config__c.getall();
                
                for(Case ca : NewCase){
                    string groupIdCase=oldMap.get(ca.id).OwnerId;
                    string ownerIdCase=ca.OwnerId;
                    if((ca.status=='Reopen' && ca.accountid<>null && ca.NPS_Score__c <= 7 && ca.Account_Status__c=='Active' && groupIdCase.startsWith('00G') && ownerIdCase.startsWith('005') && ca.Auto_Assignment__c==true  && ca.Survey_Type__c=='Tech Support') || (test.isRunningTest() && ca.Survey_Type__c=='Tech Support'))
                    {
                        setOfcase.add(ca.Id);
                        setOfOwners.add(ca.OwnerId);
                    }
                }
                
                if(!setOfcase.isempty()){   
                    mapIdToUser = new Map<Id,User>([SELECT id,isactive,Name,Manager.email FROM USER WHERE Id in :setOfOwners]);
                    mapIdTcase = new Map <Id,Case>([SELECT Id,nps_score__c,Survey_Type__c,Account_Segment__c,AccountId,Account.Industry,account.cc_rep__r.isactive,account.cc_rep__c,Account.ACV__c,Owner.email FROM CASE  Where Id IN :setOfcase ]);
                    map<id,detractor_followup_config__c> mapcaseDFC = retrieveFilter(cusSetDetractor,mapIdTCase.values());
                    
                    for(Case caseObj : mapIdTcase.values()){ 
                        
                        Detractor_followup_Config__c detractObj= mapcaseDFC.get(caseObj.id);
                        if(detractObj!=null ){
                            
                            if(mapIdToUser<>null && mapIdToUser.get(caseObj.OwnerId)<>null && mapIdToUser.get(caseObj.OwnerId).isactive)
                            {
                                mapIdTorecipients.put(caseObj.id,new list<String>{caseObj.Owner.email});
                                if(detractObj.Send_to_Manager__c && mapIdToUser.get(caseObj.OwnerId)!=null && mapIdToUser.get(caseObj.OwnerId).managerid<>null){
                                    mapIdTorecipients.get(caseObj.id).add(mapIdToUser.get(caseObj.OwnerId).Manager.email);
                                }
                            }
                            
                            if(detractObj.Additional_Recipient__c!=null){
                                if(mapIdTorecipients.get(caseObj.id)<>null)
                                    mapIdTorecipients.get(caseObj.id).add(detractObj.Additional_Recipient__c);
                                else
                                    mapIdTorecipients.put(caseObj.id,new list<String>{detractObj.Additional_Recipient__c});
                                
                            }
                            
                        }
                        
                    } 
                    
                    if(!mapIdTorecipients.isempty()){
                        sendEmails(mapIdTorecipients,'Detractor_Case_Alert');
                        isEmailSent=true;
                    }     
                    
                } 
            }    
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('EmailToOwnerManager(Case Trigger) > CaseTriggerHandler.EmailToOwnerManagerAutoNPS\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.EmailToOwnerManager');
        }
    }
    
    //To reopen the case after getting nps score of 7 or less
    /*public static void reopenCaseAndSendEmail(List<Case> NewCase,Map<Id,Case> oldMap,Map<Id,Case> newMap){
        try
        {
            
            Map<id,List<String>>  mapIdTorecipients=new Map<id,List<String>>();            
            set<Id> setOfcase =new  set<Id> ();
            set<Id> setOfOwners = new set<Id>();
            
            List<Case> lstCaseToUpdate = new List<Case>();
            map <id,Case> mapIdTcase ;
            map<Id,User> mapIdToUser;
            Map<string,Detractor_followup_Config__c> cusSetDetractor  = Detractor_followup_Config__c.getall();
            
            for(Case ca : NewCase)
            {
                
                if(ca.accountId !=null && ca.Account_Status__c=='Active' && ca.nps_score__c<>null && ca.Detractor__c==1 && ca.nps_score__c!=oldMap.get(ca.id).nps_score__c && (ca.Survey_Type__c=='Tech Support') ){
                    setOfcase.add(ca.Id);
                    setOfOwners.add(ca.OwnerId);
                }
            }
            
            system.debug(setOfcase);
            
            if(!setOfcase.isempty())
            {   
                mapIdToUser = new Map<Id,User>([SELECT id,isactive,Name,Manager.email FROM USER WHERE Id in :setOfOwners]);
                mapIdTcase = new Map <Id,Case>([SELECT Id,Account.Industry,nps_score__c,Survey_Type__c,Account_Segment__c,AccountId,Account.ACV__c,Owner.email FROM CASE  Where Id IN :setOfcase ]);
                map<id,detractor_followup_config__c> mapcaseDFC = retrieveFilter(cusSetDetractor,mapIdTCase.values());
                
                for(Case caseObj : mapIdTcase.values())
                { 
                    
                    Detractor_followup_Config__c  detractObj=mapcaseDFC.get(caseObj.id);
                    
                    
                    if(detractObj!=null ){
                        if(mapIdToUser<>null && mapIdToUser.get(caseObj.OwnerId)<>null && mapIdToUser.get(caseObj.OwnerId).isactive)
                        {
                            mapIdTorecipients.put(caseObj.id,new list<String>{caseObj.Owner.email});
                            if(detractObj.Send_to_Manager__c && mapIdToUser.get(caseObj.OwnerId)!=null){
                                mapIdTorecipients.get(caseObj.id).add(mapIdToUser.get(caseObj.OwnerId).Manager.email);
                            }
                            
                            if(detractObj.Additional_Recipient__c!=null){
                                
                                if(mapIdTorecipients.get(caseObj.id)<>null)
                                    mapIdTorecipients.get(caseObj.id).add(detractObj.Additional_Recipient__c);
                                else
                                    mapIdTorecipients.put(caseObj.id,new list<String>{detractObj.Additional_Recipient__c});
                            }
                            
                        }
                        
                        
                        
                    }
                    
                    if(newMap.get(caseObj.id).isClosed )
                    {
                        newMap.get(caseObj.id).status='Reopen';                        
                    } 
                    
                    if(mapIdToUser<>null && mapIdToUser.get(newMap.get(caseObj.id).ownerid)<>null && mapIdToUser.get(newMap.get(caseObj.id).ownerid).isactive==false)
                    {
                        newMap.get(caseObj.id).ownerid=Label.CSQ_ID;
                    }               
                } 
                
                if(!mapIdTorecipients.isempty()){
                    sendEmails(mapIdTorecipients,'Detractor_Case_Alert');
                }                              
                
            }  
            
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('reopenCaseAndSendEmail(Case Trigger) > CaseTriggerHandler.reopenCaseAndSendEmail\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.reopenCaseAndSendEmail');
        }
    }*/
    
    //fetch custom setting for detractor based on survey type
    public static Map<Id,Detractor_followup_Config__c>  retrieveFilter(Map<string,Detractor_followup_Config__c> cusSett,List<case> Cases){
        try{
            Decimal accountACV;
            map<String,List<Detractor_followup_config__c>> mapDFC = new map<String,List<Detractor_followup_config__c>>();
            Detractor_followup_Config__c filter;
            
            Map<Id,Detractor_followup_Config__c> mapFilters = new Map<Id,Detractor_followup_Config__c>();
            
            List<Detractor_followup_Config__c> lstDFC = cusSett.values();
            lstDFC.sort();
            
            for(Detractor_followup_Config__c objCus: lstDFC){
                if(mapDFC.containskey(objCus.type__c)){
                    mapDFC.get(objCus.type__c).add(objCus);
                }
                else
                    mapDFC.put(objCus.type__c, new List<Detractor_followup_config__c>{objCus} );            
            }
            
            for(case objCase : cases){
                filter=null;
                
                if(mapDFC.get(ObjCase.Survey_Type__c)<>null){
                    for(Detractor_followup_config__c objCus: mapDFC.get(ObjCase.Survey_Type__c)){
                        system.debug(objCus.Type__c+'`'+ObjCase.Survey_Type__c);
                        if(Objcase.Account.Industry<>null && ( objCus.Industry__c=='All' || objCus.Industry__c==Objcase.Account.Industry))
                        {
                            accountACV = ObjCase.Account.ACV__c; 
                            if (objCus.Max_ACV__c==null && objCus.Min_ACV__c==null)
                                filter = objCus;
                            else if(objCus.Max_ACV__c!=null && objCus.Min_ACV__c==null  && accountACV < objCus.Max_ACV__c )
                                filter=objCus;
                            else if(objCus.Max_ACV__c==null && objCus.Min_ACV__c!=null  && accountACV >= objCus.Min_ACV__c)
                                filter=objCus;
                            else if(objCus.Max_ACV__c!=null && objCus.Min_ACV__c!=null  && (accountACV >= objCus.Min_ACV__c && accountACV < objCus.Max_ACV__c))
                                filter= objCus;
                        }
                        if(filter<>null && !mapFilters.containskey(objcase.id))
                            mapFilters.put(objCase.id,filter); 
                    }
                } 
                
            } 
            return mapFilters;
            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.retrieveFilter\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().publish(ex, 'CaseTriggerHandler.retrieveFilter'); 
            return null;   
        }
    }
    
    //send email to case owner and their manager
    public static void sendEmails (Map<id,List<String>>  mapIdTorecipients,string templateName ){
        try{
            if(!mapIdTorecipients.isempty()){
                Messaging.SingleEmailMessage mail;
                List<Messaging.SingleEmailMessage> allmsg;
                
                allmsg = new List<Messaging.SingleEmailMessage>();
                List<String> bccRecipients = new List<String>();
                
                EmailTemplate Etemp = [Select id from emailtemplate where developername=:templateName];  
                for(String caseId : mapIdTorecipients.keySet()){
                    
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateID(Etemp.id);                     
                    mail.setToAddresses(mapIdTorecipients.get(caseId));                
                    mail.setTargetObjectId(userinfo.getuserid());
                    mail.setTreatTargetObjectAsRecipient(false);
                    mail.setWhatId(caseId);
                    mail.setBccAddresses(bccRecipients); 
                    mail.setsaveasActivity(true);                
                    system.debug(mail);
                    allmsg.add(mail);                   
                    
                }
                
                if(!allmsg.isempty()){   
                    Messaging.sendEmail(allmsg,false);                    
                } 
            }
        } catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('setCCRepForSelfOnboarded(Case Trigger) > CaseTriggerHandler.setCCRepForSelfOnboarded\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().publish(ex, 'CaseTriggerHandler.sendEmails');
        }
    }
    
    //Flag duplicate case for no auto response  
    public static void setAutoResponseFlag(List<case> newCases){
        
        Set<String> caseNums = new Set<String>();
        map<String,Case> mapCase = new map<String,Case>();
        String caseIdentifier = Label.Duplicate_Case_Identifier;
        
        for(case objCase : newCases){
            if(objCase.origin<>null && objCase.subject<>null && objCase.subject.contains(caseIdentifier) && objCase.origin=='Email')
            {
                caseNums.add((objCase.subject.substringAfter(caseIdentifier)).left(8));
            }
        }
        
        if(!caseNums.isempty()){
            // BIRDEYE-153307 Changes Start  - Navy
            /*for(Case objCase : [Select casenumber,subject from case where casenumber in: caseNums])
            {
                mapCase.put(objCase.casenumber,objCase);
            } */
            for(case objCase :newCases){
                if(caseNums.contains(objCase.casenumber)){
                    mapCase.put(objCase.casenumber,objCase);
                }
            }
            // BIRDEYE-153307 Changes End  - Navy
            system.debug(mapCase);
            
            if(mapCase.size()>0){
                for(Case objCase : newCases){
                    if(mapCase.get((objCase.subject.substringAfter(caseIdentifier)).left(8))<>null){
                        objCase.auto_response__c=false;    
                    }    
                }        
            }
            
        }
        
    }  
    //Changes start here as part of BIRDEYE-47233
    //reassign the case if case owner is inactive after reopening of case
    public static void assignCaseToActiveUserIfReopened(List<Case> NewCase,Map<Id,Case> oldMap,Map<Id,Case> newMap){
        try{
            set<Id> setOfcases =new  set<Id> ();
            map<Id,Case> mapIdToCase;
            Set<String> eligibleCaseOwnerRoles = GetEligibleRoleNames.returnLikeRoleList(rolesUsed.get('CaseTrig-CSMTech'));
            
            for(Case ca : NewCase){
                if(ca.accountId !=null && ca.status=='Reopen' && ca.Account_Status__c=='Active' && oldmap.get(ca.id).isClosed && ca.status!=oldMap.get(ca.id).status){
                    setOfcases.add(ca.Id);
                }
            }
            
            if(setOfcases.size()>0){
                mapIdToCase= new Map <Id,Case>([SELECT Id,OwnerId,Owner.IsActive,Survey_Type__c,Auto_Assignment__c,Owner_Role__c FROM CASE  Where Id IN :setOfcases AND Owner.IsActive=false AND Owner_Role__c like :eligibleCaseOwnerRoles]);
                
                if(mapIdToCase.size()>0){
                    for(Case tempObj: mapIdToCase.Values() ){
                        if(newMap.get(tempObj.Id)!=null){
                            if(rolesUsed!=null && rolesUsed.get('CaseTrig-TechSupport') != null && GetEligibleRoleNames.roleNameContains(tempObj.Owner_Role__c, rolesUsed.get('CaseTrig-TechSupport'))){
                                newMap.get(tempObj.Id).ownerId= Label.Customer_Success_Queue;
                            }
                            if(rolesUsed!=null && rolesUsed.get('CaseTrig-ChannelCSM') != null && GetEligibleRoleNames.roleNameContains(tempObj.Owner_Role__c, rolesUsed.get('CaseTrig-ChannelCSM'))){
                                newMap.get(tempObj.Id).ownerId= Label.Partner_support_Queue;
                            }
                        }
                    }
                }
            } 
            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('assignCaseToActiveUserIfReopened(Case Trigger) > CaseTriggerHandler.assignCaseToActiveUserIfReopened\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.assignCaseToActiveUserIfReopened');
        }
    }
    //Changes End here as part of BIRDEYE-47233
    
    // Activate Autoresponse Rule to send email to customers when Cases are being created from Dashboard
    public static void activateAutoRespRule(List<case> newObjects){
        List<Case> newlyInsertedCases=new List<Case>();
        set<Id> setOfIds=new set<Id>();
        // Database.DMLOptions autoResponseOptions;
        System.debug(':: newObjects :: '+newObjects);
        
        for(Case cObj:newObjects){
            if((cObj.Origin=='Dashboard' || cObj.Origin=='Chat' || cObj.Origin=='Phone') && cObj.ContactId != null){
                setOfIds.add(cObj.id);
            }
        }
        System.debug(':: setOfIds :: '+setOfIds);
        if(!setOfIds.isempty()){
            /*for (Case objCase : [Select id,Origin,BusinessHoursId FROM Case Where Id IN :setOfIds]){
                Database.DMLOptions autoResponseOptions = new Database.DMLOptions(); 
                autoResponseOptions.EmailHeader.triggerAutoResponseEmail = true;
                autoResponseOptions.EmailHeader.triggerOtherEmail = true;
                objCase.BusinessHoursId= Label.Business_Hours; 
                objCase.setoptions(autoResponseOptions);
                
                newlyInsertedCases.add(objCase);
            }
            if(!newlyInsertedCases.isEmpty()){
                update newlyInsertedCases;
            }*/ 
            AutoResponseEmailQueueable caseJob = new AutoResponseEmailQueueable(setOfIds);
            System.enqueueJob(caseJob);
        }
    }
    
    public static void AwaitingCustomersNotification(List<case> newList,Map<Id,Case>oldMap) {
        List<Case> lstCases=new list<Case>();
        for(Case cObj:newList){
            if(cObj.Status!=null && cObj.Status=='Awaiting Customer' && (cobj.ContactEmail!=null && !cobj.ContactEmail.containsIgnoreCase('birdeye.com')) && cObj.Status!=oldMap.get(cObj.Id).Status){
                cObj.Case_Strike__c=null;
                cObj.Next_schedule_date_for_Email_Sent__c=null;
                lstCases.add(cObj);
            }
            if(cObj.Status!=null && cObj.Status!='Closed' && oldMap.get(cObj.Id).Status=='Closed' && cObj.Status!=oldMap.get(cObj.Id).Status && (cObj.Reason_c__c!=null && cObj.Reason_c__c=='Closed After 3 Strikes')){
                cObj.Case_Strike__c=null;
                cObj.Next_schedule_date_for_Email_Sent__c=null;
                cObj.Reason_c__c=null;
            }
        }
        if(!lstCases.isEmpty()){
            ReCalculateNextScheduleDate(lstCases);
        }
    }
    
    /*
    @Name: Ritesh
    @Change:New
    @User Stroy : BIRDEYE-103306
    @Created Date:- 07/13/2022
    @Description : Will update Adoption score on Case based on conditions checks
    */
    public static void OnCaseCloseUpdateAdoptionScore(List<case> newList,Map<Id,Case>oldMap) {
        System.debug('In OnCaseCloseUpdateAdoptionScore');
        Set<Id> lstAccount = new Set<Id>();
        //List<String> lstPicklistValues = new List<String>{'Prime Onboard','New Onboard','Upsell Onboard','OB Pendency Follow-up', 'Reonboard'};
        //List<String> lstPicklistValueAdoption = new List<String>{'Account','Aggregation','Benchmarking','Campaign', 'Competitors', 'Google Seller Ratings', 'Messenger', 'Insights', 'Integrations', 'Listings', 'Mobile App', 'Other', 'Overview', 'Payments', 'Profile', 'Referrals', 'Reports', 'Reviews', 'Settings', 'Social', 'Surveys', 'Ticketing', 'Web Chat', 'Website', 'API', 'Freemium', 'Mass Texting', 'Dashboard', 'Appointments', 'Adoption Score Drop'};
        for(Case cObj:newList){
            if(((oldMap != null && (((cObj.Status == 'Closed' || cObj.Status == 'Closed - Failed OB') &&  cObj.Status!=oldMap.get(cObj.Id).Status) /*|| (cObj.Beginning_Adoption_Score__c == null && (cObj.Case_Reason_dependent__c!=oldMap.get(cObj.Id).Case_Reason_dependent__c || cObj.Modules__c!=oldMap.get(cObj.Id).Modules__c))*/  )))
               && String.isNotBlank(cObj.Modules__c) && (cObj.Case_Reason_dependent__c == 'Adoption' || cObj.Case_Reason_dependent__c == 'Onboard')
               && (cObj.Type == 'Support' || cObj.Type == 'Adoption') ){
                   lstAccount.add(cObj.AccountId);
               }
        }
        if(lstAccount.size() > 0){
            Map<id, Account> mapAccounts = new Map<id, Account>([SELECT ID,Health_Score_Reporting__c FROM Account WHERE id IN: lstAccount]);
            System.debug(':: mapAccounts :: '+mapAccounts);
            for(Case objC : newList){//before update we will not have id and case might have same account.
                if(mapAccounts.containsKey(objC.AccountId)){
                    /*if(oldMap == null || (oldMap != null && objC.Beginning_Adoption_Score__c == null)){
                        objC.Beginning_Adoption_Score__c = mapAccounts.get(objC.AccountId).Health_Score_Reporting__c == NULL ? 0.0 :mapAccounts.get(objC.AccountId).Health_Score_Reporting__c;
                    }else */
                    if((objC.Status == 'Closed' || objC.Status == 'Closed - Failed OB') &&  objC.Status!=oldMap.get(objC.Id).Status){
                        objC.Adoption_Score__c = mapAccounts.get(objC.AccountId).Health_Score_Reporting__c == NULL ? 0.0 :mapAccounts.get(objC.AccountId).Health_Score_Reporting__c;
                    }
                }
            }
        }
    }
    
    public  static void OnChangeCaseStrikeValue(List<case> newList,Map<Id,Case>oldMap) {
        List<Case> lstCases=new List<Case>();
        for(Case cObj:newList){
            if((cObj.Status!=null && cObj.Status=='Awaiting Customer') &&( cobj.ContactEmail!=null && !cobj.ContactEmail.containsIgnoreCase('birdeye.com') ) && (cObj.Case_Strike__c!=null && cObj.Case_Strike__c!=oldMap.get(cObj.Id).Case_Strike__c)){
                lstCases.add(cObj);
            }
        }
        if(!lstCases.isEmpty()){
            ReCalculateNextScheduleDate(lstCases);
        }
        
    }
    
    @TestVisible  
    private static void ReCalculateNextScheduleDate( List<Case> lstCases){
        Set<Id> lstAccount = new Set<Id>();
        Master_Config__c mConfig=Master_Config__c.getInstance('CaseBusinessHours');
        Master_Config__c mConfigAus=Master_Config__c.getInstance('CaseBusinessHoursAUS');
        BusinessHours bHour;
        Id bhours;
        map<Id,BusinessHours> mapOfbusinesHour = new Map<id, BusinessHours>([Select Id,TimeZoneSidKey,SundayStartTime, MondayStartTime, TuesdayStartTime,WednesdayStartTime, ThursdayStartTime, FridayStartTime,SaturdayStartTime, SundayEndTime, MondayEndTime,TuesdayEndTime,WednesdayEndTime, ThursdayEndTime, FridayEndTime,SaturdayEndTime From BusinessHours]);
        if(!lstCases.isEmpty() && mConfig!=null && mConfigAus!=null){
            for(Case cObj:lstCases){
                lstAccount.add(cObj.AccountId);
            }
            Map<id, Account> mapAccounts = new Map<id, Account>([SELECT ID, BillingCountry FROM Account WHERE id IN: lstAccount]);
            System.debug(':: mapAccounts ReCalculateNextScheduleDate :: '+mapAccounts);
            //bhours=mConfig.FieldValue__c;
            Datetime nextStart;
            //DateTime dt = Datetime.now();
            BusinessHours tempBHour;
            for (case cVar : lstCases) {
                if(mapAccounts.containsKey(cVar.AccountId))bhours = String.isNotBlank(mapAccounts.get(cVar.AccountId).BillingCountry) &&  
                    (mapAccounts.get(cVar.AccountId).BillingCountry.toLowerCase() == 'australia' ||
                     mapAccounts.get(cVar.AccountId).BillingCountry.toLowerCase() == 'aus' ||
                     mapAccounts.get(cVar.AccountId).BillingCountry.toLowerCase() == 'au')? mConfigAus.FieldValue__c: mConfig.FieldValue__c;
                System.debug(':: bhours :: '+bhours);
                if(cVar.Case_Strike__c==null){
                    nextStart=CalculateNextBusinessDay(mapOfbusinesHour.get(bhours),cVar.Case_Strike__c);
                    //dt=dt.addDays(2);
                    //dt=dt.addhours(1);
                    //dt=dt.addminutes(-55);
                    //nextStart=BusinessHours.nextStartDate(bhours, dt);
                    cVar.Next_schedule_date_for_Email_Sent__c=nextStart;
                    cVar.case_Strike__c='First Email Alert';
                }else if(cVar.Case_Strike__c!=null&& cVar.Case_Strike__c=='Second Email Alert'){
                    nextStart=CalculateNextBusinessDay(mapOfbusinesHour.get(bhours),cVar.Case_Strike__c);
                    //dt=cVar.Next_schedule_date_for_Email_Sent__c;
                    //dt=dt.addDays(2);
                    //dt=dt.addhours(1);
                    //dt=dt.addminutes(5);
                    //nextStart=BusinessHours.nextStartDate(bhours, dt);
                    cVar.Next_schedule_date_for_Email_Sent__c=nextStart;
                    //cVar.case_Strike__c='Second Email Alert';
                }
                else if(cVar.Case_Strike__c!=null&& cVar.Case_Strike__c=='Third Email Alert'){
                    nextStart=CalculateNextBusinessDay(mapOfbusinesHour.get(bhours),cVar.Case_Strike__c);
                    //dt=cVar.Next_schedule_date_for_Email_Sent__c;
                    //dt=dt.addDays(2);
                    //dt=dt.addhours(1);
                    //dt=dt.addminutes(5);
                    //nextStart=BusinessHours.nextStartDate(bhours, dt);
                    cVar.Next_schedule_date_for_Email_Sent__c=nextStart;
                    //cVar.case_Strike__c='Third Email Alert';
                }
                else if(cVar.Case_Strike__c!=null&& cVar.Case_Strike__c=='Final Email Alert'){
                    nextStart=CalculateNextBusinessDay(mapOfbusinesHour.get(bhours),cVar.Case_Strike__c);
                    //dt=cVar.Next_schedule_date_for_Email_Sent__c;
                    //dt=dt.addDays(2);
                    //dt=dt.addhours(1);
                    //dt=dt.addminutes(5);
                    //nextStart=BusinessHours.nextStartDate(bhours, dt);
                    cVar.Next_schedule_date_for_Email_Sent__c=nextStart;
                    //cVar.case_Strike__c='Third Email Alert';
                }
            }
        }
    }
    
    @TestVisible
    private static DateTime CalculateNextBusinessDay(BusinessHours bh, String cStrike){
        try{
            map<string,time> startHours=new map<string,time>();
            map<string,time> endHours=new map<string,time>();
            Datetime nowGMT = Datetime.now();
            Id bhours = bh.Id;
            Long hours;
            //BusinessHours bh =[Select TimeZoneSidKey,SundayStartTime, MondayStartTime, TuesdayStartTime,WednesdayStartTime, ThursdayStartTime, FridayStartTime,SaturdayStartTime, SundayEndTime, MondayEndTime,TuesdayEndTime,WednesdayEndTime, ThursdayEndTime, FridayEndTime,SaturdayEndTime From BusinessHours Where id=:bhours];
            if(bh!=null){
            //    startHours.put('sunday',bh.SundayStartTime); 
            //    endHours.put('sunday',bh.SundayEndTime); 
        	if(bh.SundayStartTime!=null){
                startHours.put('sunday',bh.SundayStartTime);
            }
            else{
                startHours.put('sunday',bh.MondayStartTime);
            }
            if(bh.SundayEndTime != null){
                endHours.put('sunday',bh.SundayEndTime);
            }
            else{
                endHours.put('sunday',bh.MondayEndTime);
            }
            startHours.put('monday',bh.MondayStartTime); 
            endHours.put('monday',bh.MondayEndTime); 
            startHours.put('tuesday',bh.TuesdayStartTime); 
            endHours.put('tuesday',bh.TuesdayEndTime);
            startHours.put('wednesday',bh.WednesdayStartTime); 
            endHours.put('wednesday',bh.WednesdayEndTime);
            startHours.put('thursday',bh.ThursdayStartTime); 
            endHours.put('thursday',bh.ThursdayEndTime); 
            startHours.put('friday',bh.FridayStartTime); 
            endHours.put('friday',bh.FridayEndTime); 
       //     startHours.put('saturday',bh.SaturdayStartTime); 
       //     endHours.put('saturday',bh.SaturdayEndTime);    
       		if(bh.SaturdayStartTime!=null){
                startHours.put('saturday',bh.SaturdayStartTime);
            }
            else{
                startHours.put('saturday',bh.MondayStartTime);
            }
            if(bh.SaturdayEndTime != null){
                endHours.put('saturday',bh.SaturdayEndTime);
            }
            else{
                endHours.put('saturday',bh.MondayEndTime);
            }        
            Long milliseconds = Datetime.newInstanceGMT(nowGMT.dateGMT(), bh.MondayEndTime).getTime()-Datetime.newInstanceGMT(nowGMT.dateGMT(), bh.MondayStartTime).getTime();
            Long seconds = milliseconds / 1000;
            Long minutes = seconds / 60;
            hours = minutes / 60;
        }
        Datetime nextStart;
        System.debug('hours ' + hours);
        Long add2ndDay = (60*60*1000*1*hours)+(60*1000);
        Long add1Days = (60*60*1000*1*hours);
        Long add2Days = (60*60*1000*2*hours);
        Long add3rdDay = (60*60*1000*2*hours)+(60*1000);
        System.debug('nowGMT  :: '+ nowGMT);
        Integer offsetByUser = UserInfo.getTimezone().getOffset(nowGMT);
        Datetime dtByUser = nowGMT.addSeconds(offsetByUser/1000);
        System.debug('dtByUser  :: '+ dtByUser);
        Integer offsetBybh = TimeZone.getTimezone(bh.TimeZoneSidKey).getOffset(nowGMT);
        Datetime dtBybh = nowGMT.addSeconds(offsetBybh/1000);
        System.debug('dtBybh  :: '+ dtBybh);//Business hours Time
        Integer enseconds = offsetBybh / 1000;
        Integer enminutes = enseconds / 60;
        System.debug('TimeDiff ' + enminutes);
        Boolean isWithin= BusinessHours.isWithin(bhours,nowGMT);
        System.debug('Within Business Hours by bhid  :: '+ isWithin);
        if(isWithin){
            System.debug('nowGMT  :: '+nowGMT);
            if(String.isBlank(cStrike)){
                nextStart=BusinessHours.addGMT(bhours, nowGMT, add1Days);
            }else{
                nextStart=BusinessHours.addGMT(bhours, nowGMT, add2Days);
            }
            System.debug('nextStart within bhours-->'+ nextStart);
        }
        else{
            String dayOfWeek=nowGMT.formatGMT('EEEE').toLowerCase();
            System.debug('Day : ' + dayOfWeek);
            if(startHours.get(dayOfWeek) != NULL && endHours.get(dayOfWeek) != NULL){
                Datetime startDateTime=Datetime.newInstanceGMT(nowGMT.dateGMT(),startHours.get(dayOfWeek)).addminutes(-enminutes);
                System.debug('startDateTime  :: '+startDateTime);
                Datetime endDateTime=Datetime.newInstanceGMT(nowGMT.dateGMT(),endHours.get(dayOfWeek)).addminutes(-enminutes);
                System.debug('endDateTime  :: '+endDateTime);
                System.debug(nowGMT + ' > '+startDateTime +' && '+ nowGMT + ' > '+endDateTime);
                boolean timeFoundForWeekend = false;
                if(nowGMT > startDateTime && nowGMT > endDateTime){
                    //add3rdDay = add3rdDay-(60*60*1000*1*hours);
                    if(String.isBlank(cStrike)){
                        nextStart=BusinessHours.addGMT(bhours, endDateTime, add2ndDay);
                    }else{
                        nextStart=BusinessHours.addGMT(bhours, endDateTime, add3rdDay);
                    }
                    System.debug('in if :: nextStart outside endDateTime bhours-->'+ nextStart);
                    timeFoundForWeekend = true;
                }
                System.debug(nowGMT + ' < '+endDateTime +' && '+ nowGMT + ' < '+startDateTime);
                if(nowGMT < endDateTime && nowGMT < startDateTime){
                    if(String.isBlank(cStrike)){
                        nextStart=BusinessHours.addGMT(bhours, startDateTime, add2ndDay);
                    }else{
                        nextStart=BusinessHours.addGMT(bhours, startDateTime, add3rdDay);
                    }
                    System.debug('in else if :: nextStart outside startDateTime bhours-->'+ nextStart);
                    timeFoundForWeekend = true;
                }
                
                //Added
                if(!timeFoundForWeekend && (dayOfWeek=='saturday' || dayOfWeek == 'sunday')){
                    if(String.isBlank(cStrike)){
                        nextStart=BusinessHours.addGMT(bhours, startDateTime, add2ndDay);
                    }else{
                        nextStart=BusinessHours.addGMT(bhours, startDateTime, add3rdDay);
                    }
                    
                }
            }
        }
        if(nextStart != null)System.debug('final date in Business user time zone ' + nextStart.addSeconds(TimeZone.getTimezone(bh.TimeZoneSidKey).getOffset(nextStart)/1000));
        //nextStart = nextStart.addSeconds(UserInfo.getTimezone().getOffset(nextStart)/1000);
        System.debug('final nextStart-->'+ nextStart);
        return nextStart;
    }
    catch(Exception ex){Log.get().publish(ex, 'CaseTriggerHandler.CalculateNextBusinessDay');} return null;
        
    }
    
    /*
    @Name: Ritesh
    @Change:New
    @User Stroy : BIRDEYE-103686
    @Created Date:- 08/09/2022
    @Description : Account QBR update on Business review Case closer
    */
    /*
    public static void updateAccountQBRDates(List<Case> triggerNew,Map<Id,Case> oldMap){
        Map<id, datetime> mapAccIds = new Map<id, datetime>();
        List<Account> lstAccUpdate = new List<Account>();
        
        for(case objCase: triggerNew){
            if(objCase.Status=='Closed' && objCase.Case_Reason_dependent__c=='Business review' 
               && objCase.Status != oldmap.get(objCase.id).Status){
                   mapAccIds.put(objCase.accountid,objCase.ClosedDate);
               }
        }
        if(!mapAccIds.isEmpty()){
            // BIRD-9706 Change Customer Segmnet to Segmnet Field
            for(Account objAcc : [SELECT Next_QBR_Date__c,Last_QBR_Date__c FROM Account WHERE id IN : mapAccIds.keySet() 
                                  AND Customer_Segment__c ='Small Business' AND ACV__c <= 8000 AND ACV__c >= 5500]){//update to 5.5 with BIRDEYE-109456
                                      objAcc.Last_QBR_Date__c = mapAccIds.get(objAcc.id).date();
                                      objAcc.Next_QBR_Date__c = mapAccIds.get(objAcc.id).date().addDays(90);
                                      lstAccUpdate.add(objAcc);
                                  }
        }
        System.debug('lstAccUpdate ' + lstAccUpdate.size());
        if(!lstAccUpdate.isEmpty())update lstAccUpdate;
    }*/  //Commented for BIRDEYE-125918 same logic exists in UpdateAccountLastQBRDate 
    
    public static void reOpenCaseCounter(List<Case> caseList,Map<Id,Case> oldCaseMap){
        List<Case> casestoupdate = new List<Case>();
        for(Case ca: caseList){
            if(ca.isClosed == false && oldCaseMap.get(ca.Id).isClosed==true && ca.isClosed!= oldCaseMap.get(ca.Id).isClosed){
                Case cas = new Case(Reopen_Case_Counter__c=ca.Reopen_Case_Counter__c+1,id=ca.id,Checkin_request_sent__c = false);
                casestoupdate.add(cas);
            }     
        }
        update casestoupdate;
    }
    
    public static void updateCaseInfoAsInvalid(List<Case> caseList){ 
        Case oldCaseValue;
        if(!caseList.isEmpty()){
            for(Case ca: caseList){
                if(trigger.oldMap != null){
                    oldCaseValue   = (Case)trigger.oldMap.get(ca.Id);
                }
                if(ca.OwnerId != null && ca.ownerId == '00G3600000261YQ' && ca.Status != 'Invalid'){
                    if(oldCaseValue == null || (oldCaseValue != null && oldCaseValue.OwnerId != '00G3600000261YQ' && oldCaseValue.Status != 'Invalid')){
                        ca.Status ='Invalid';
                    }                    
                } 
            }
        }
    }
    
    public static void updateResolvedDateTime(List<Case> caseList,Map<Id,Case> oldMap){
        for(Case ca:caseList){
            if(ca.Status == 'Resolved' && ( oldMap==null ||(oldMap != null && oldMap.get(ca.Id).Status != ca.Status ))){
                ca.Resolved_Date_Time__c = System.now();
            }
        }
    }
    
    public static void AssignCasesUsingAsgnmentRules(List<Case> caseList,Map<Id,Case> oldMap){
        List<Id> caseIds = new List<Id>();
        for(Case ca:caseList){
            if(ca.Origin == 'Dashboard'){
                caseIds.add(ca.Id);
            }
        }
        if(!caseIds.isEmpty()){
            AssignCasesUsingAssignmentRules.CaseAssign(caseIds);
        }
    }
    
    // PB Update Account When Onboard Case is Close
    public static void updateAccountOnboardStatus(List<Case> newCase, List<Case> oldCase){
        List<String> accountIds = new List<String>();
        List<Account> parentAccounts = new List<Account>();
        List<String> accountOnboardStatus = new List<String>{'Implemented', 'Could not Onboard', 'Failed', 'Self-onboarded'};
            
        Integer i = 0;
        for(i = 0 ; i < newCase.size();i++){
            if(newCase[i].Case_Reason_dependent__c == 'Onboard' && newCase[i].Status == 'Implementation Complete' && newCase[i].Onboard_Case_Email_Sent__c == false &&
               newCase[i].Type == 'Support' && (newCase[i].Modules__c == 'New Onboard' || newCase[i].Modules__c == 'Prime Onboard') && newCase[i].Status != oldCase[i].Status && newCase[i].AccountId != null ){
                   accountIds.add(newCase[i].AccountId);
               }    
        }
        if(accountIds.size() > 0){
            Map<Id, Account> parentAccountMap = new Map<Id, Account>([SELECT Id, Account_Status__c, Onboard_Status__c, Onboard_Implemented_O__c FROM Account where Id in : accountIds AND Account_Status__c = 'Active' AND Onboard_Status__c NOT IN:accountOnboardStatus]);
            for(Case cs: newCase){
                if(cs.AccountId != null && parentAccountMap.containsKey(cs.AccountId)){
                    Account acc = parentAccountMap.get(cs.AccountId);
                    acc.Onboard_Implemented_O__c = System.today();
                    acc.Onboard_Status__c = 'Implemented';
                    parentAccounts.add(acc);
                }
            }
            
            if(parentAccounts.size() > 0){
                update parentAccounts;
            }
        }
    }
    
    //Added as part of BIRDEYE-112037
    public static void updateAccOpenChargeBackField(List<Case> TriggerNew,  Map<Id, Case> TriggerOldMap, String stOperation){
        List<Account> lstAccUpdate = new List<Account>(); 
        Set<Id> setAccIds = new Set<Id>();
        try{ //Only one chargeback case is expected on an account. 
            List<Case> lstCase = (stOperation == 'undelete' || stOperation == 'Insert' || stOperation == 'Update') ? TriggerNew : TriggerOldMap.values();
            for(Case objCase : lstCase){         
                System.debug(objCase.Status);
                if(objCase.Case_Reason_dependent__c == 'Billing' && objCase.Modules__c == 'Chargeback' &&
                   (TriggerNew == NULL || TriggerOldMap == NULL || (TriggerOldMap != NULL && TriggerOldMap.get(objCase.id).Status != objCase.Status))){
                       if(!objCase.IsClosed && stOperation =='Insert'){
                           lstAccUpdate.add(new Account(id = objCase.AccountId,OpenChargeback__c = true));
                       }else{
                           setAccIds.add(objCase.AccountId);
                       }
                   }       
            }
            if(setAccIds != NULL && setAccIds.size() > 0){
                for(Account acc : [SELECT id,(SELECT id from Cases where Case_Reason_dependent__c = 'Billing' and Modules__c = 'Chargeback' and IsClosed = false) 
                                   from Account where id IN: setAccIds]){
                                       if(acc.Cases != NULL && acc.Cases.size() > 0){
                                           lstAccUpdate.add(new Account(id = acc.id,OpenChargeback__c = true));
                                       }else{
                                           lstAccUpdate.add(new Account(id = acc.id,OpenChargeback__c = false));
                                       }
                                       
                                   }
            }
            if(lstAccUpdate.size() > 0) update lstAccUpdate;
        }                     
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.updateAccOpenChargeBackField\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.updateAccOpenChargeBackField');
            System.debug(ex.getmessage());
        }
    }
    
    public static void UpdateAccountLastQBRDate(List<Case> caseList,Map<Id,Case> oldMap){
        Set<Id> accIds = new Set<Id>();
        for(Case ca:caseList){
            if(ca.isClosed && ca.Case_Reason_dependent__c == 'Business review' && (oldMap==null || (oldmap != null && Ca.isClosed!=oldmap.get(ca.id).isclosed)) && ca.Modules__c == 'QBR - Yes'){
                accIds.add(ca.AccountId);
            }
        }
        if(accIds.size() > 0){
            // BIRDEYE-153307 Changes Start  - Navy
            /*Map<Id,Account> accIdToAccountMap = new Map<Id,Account>([SELECT Id,Last_QBR_Date__c FROM Account Where Id IN:accIds]);
            Set<Account> accToUpdate = new Set<Account>();
            if(!accIdToAccountMap.isEmpty()){
                for(Case ca:caseList){
                    if(accIdToAccountMap.containsKey(ca.AccountId) && accIdToAccountMap.get(ca.AccountId) != null){
                        Account acc = accIdToAccountMap.get(ca.AccountId);
                        acc.Last_QBR_Date__c = System.today();
                        accToUpdate.add(acc);
                    }
                } 
            }*/
            
            Set<Account> accToUpdate = new Set<Account>();
                for(Case ca:caseList){
                    if(accIds.contains(ca.AccountId)){
                        Account acc = new Account(id = ca.AccountId);
                        acc.Last_QBR_Date__c = System.today();
                        accToUpdate.add(acc);
                    }
                }
            // BIRDEYE-153307 Changes End  - Navy
            List<Account> accountList = new List<Account>(accToUpdate);
            If(!accountList.isEmpty()){
                update accountList;
            }
        }
    }
    
    public static void updateSetBusinesHours(List<Case> caseList,Map<Id,Case> oldMap, boolean isBefore){
        Set<Id> accIds = new Set<Id>();
        List<Case> caseListToUpdate = new List<Case>();
        for(Case ca:caseList){
            if(isBefore && (oldMap == null || oldMap != null && ( oldMap.get(ca.Id).AccountId != ca.AccountId  || oldMap.get(ca.Id).Status != ca.Status))){
                if(ca.AccountId != null)
                	accIds.add(ca.AccountId);
                caseListToUpdate.add(ca);
            }else if(ca.SuppliedEmail != null && oldMap == null && !isBefore){
                if(ca.AccountId != null)
                	accIds.add(ca.AccountId);
                caseListToUpdate.add(ca);
            }
        }
        if(caseListToUpdate.size() > 0){
            // BIRDEYE-153307 Changes Start  - Navy
            //List<Case> caseToUpdate = setBusinesHourId(accIds, caseListToUpdate, oldMap);
            setBusinesHourId(accIds, caseListToUpdate, oldMap);
            // BIRDEYE-153307 Changes End  - Navy
        }
    }
    
    private Static void /*List<Case> BIRDEYE-153307 Changes - Navy*/ setBusinesHourId(Set<Id> accIds, List<Case> caseList, Map<Id,Case> oldMap){
        Set<String> countrySet = new Set<String>{'Australia', 'AU', 'AUS', 'NZ', 'New Zealand'};
            system.debug('method called');
        Map<Id,Account> idToAccountMap = new Map<Id,Account>([SELECT Id,BillingCountry FROM Account WHERE Id IN:accIds and BillingCountry IN:countrySet]);
        List<Case> caseToUpdate = new List<Case>();
        id tempBusinessHoursId;
        for(Case ca:caseList){
            tempBusinessHoursId = ca.BusinessHoursId;
            if(!idToAccountMap.isEmpty() && idToAccountMap.containsKey(ca.AccountId) && idToAccountMap.get(ca.AccountId) != null){
                Account acc = idToAccountMap.get(ca.AccountId);
                if(ca.Status != 'In Development' && ca.BusinessHoursId != System.Label.SupportTeamAustralia && acc!=null && countrySet.contains(acc.BillingCountry)){
                    system.debug('inside if>>>>>>');
                    tempBusinessHoursId =System.Label.SupportTeamAustralia;  
                }else if(ca.Status != 'In Development' && ca.BusinessHoursId != System.Label.SupportTeamAustralia && acc!=null && !countrySet.contains(acc.BillingCountry)){
                    tempBusinessHoursId =System.Label.Support_Team;
                }
            }
            /*if(ca.Status != 'In Development' && ca.BusinessHoursId != System.Label.Support_Team){
                    tempBusinessHoursId =System.Label.Support_Team;
            } */
            if(ca.Status == 'In Development' && ca.BusinessHoursId != System.Label.EngineeringTeam){
                tempBusinessHoursId = System.Label.EngineeringTeam;  
            }
            if(ca.SuppliedEmail != null && oldMap == null){
                Case temp = new Case(id = ca.Id);
                temp.BusinessHoursId = tempBusinessHoursId;
                caseToUpdate.add(temp);
            }else{
                ca.BusinessHoursId = tempBusinessHoursId;
            }
        }
        //return caseToUpdate.size() >0 ? caseToUpdate : caseList; // BIRDEYE-153307 Changes - Navy
    }
    
    public static void UpdateContactLastNPSScore(List<Case> caseList,Map<Id,Case> oldMap){
        Set<Id> contactIds = new Set<Id>();
        for(Case ca:caseList){
            if(ca.isClosed && ca.NPS_Score__c != null && (oldMap == null || ( oldMap != null &&  oldMap.get(ca.Id).NPS_Score__c != ca.NPS_Score__c))){
                contactIds.add(ca.ContactId);
            }
        }
        List<Contact> toUpdateContacts = new List<Contact>();
        // BIRDEYE-153307 Changes Start  - Navy
        /*Map<Id,Contact> idToContactMap =new Map<id,Contact>();
        
        if( contactIds !=null && contactIds.size()>0){
         idToContactMap = new Map<Id,Contact>([SELECT Id,Last_NPS_Score__c FROM Contact WHERE Id IN:contactIds]);
        }
        if(!idToContactMap.isEmpty()){
            for(Case ca:caseList){
                if(idToContactMap.containsKey(ca.ContactID) && idToContactMap.get(ca.ContactID) != null){
                    Contact con = idToContactMap.get(ca.ContactID);
                    con.Last_NPS_Score__c = ca.NPS_Score__c;
                    toUpdateContacts.add(con);
                }
            }
        }*/
        
        if(!contactIds.isEmpty()){
            for(Case ca:caseList){
                if(contactIds.contains(ca.ContactID)){
                    Contact con = new Contact(id = ca.ContactID);
                    con.Last_NPS_Score__c = ca.NPS_Score__c;
                    toUpdateContacts.add(con);
                }
            }
        }
        // BIRDEYE-153307 Changes End  - Navy
        if(!toUpdateContacts.isEMpty()){
            try{
                update toUpdateContacts;
            }catch(Exception e){
                System.debug('Exception:'+e.getMessage());
            }
        }
    }
    
   public static Boolean isValidForUpdateCancellation(Case newCase, Case oldCase){
        if(newCase.Past_Due__c != oldCase.Past_Due__c || newCase.ACV_At_Risk__c != oldCase.ACV_At_Risk__c || newCase.Debook__c != oldCase.Debook__c){
            return true;
        }
        
        if(!(oldCase.Case_Reason_dependent__c=='At Risk' || oldCase.Case_Reason_dependent__c=='Cancellation' || oldCase.Case_Reason_dependent__c=='Downsell')){
            return true;
        }
        return false;
    }

    public static void updateChurnData(List<Case> triggerNew,Map<Id,Case> oldMap){
         try{
             
            MAP<STRING,DECIMAL> mapConversion = new MAP<STRING,DECIMAL>();
            for(DatedConversionRate dCR : [SELECT Id, IsoCode, ConversionRate from DatedConversionRate where NextStartDate >:date.today()]){
                mapConversion.put(dCR.IsoCode, dCR.ConversionRate);
            }
            Set<String> accountIds= new Set<String>();
            for(case caseObj : triggerNew){
                if(caseObj.AccountId!=null && (caseObj.Case_Reason_dependent__c=='At Risk' || caseObj.Case_Reason_dependent__c=='Cancellation' || caseObj.Case_Reason_dependent__c=='Downsell')){
                    if(oldMap==null || isValidForUpdateCancellation(caseObj,oldMap.get(caseObj.Id))){
                        accountIds.add(caseObj.AccountId);
                    }
                }
            }
            if(AccountIds.size()>0){
                // BIRD-9706 Change Customer Segmnet to Segmnet Field
                MAP<Id,Account> accountMap = new MAP<Id,Account>([SELECT Id,CurrencyIsoCode, Segment__c,Original_Contract_Start_Date__c, Current_Contract_Start_Date__c, Current_Contract_End_Date__c, ACV__c FROM Account WHERE Id =:accountIds]);
                for(case caseObj : triggerNew){
                    if(caseObj.AccountId!=null  && (caseObj.Case_Reason_dependent__c=='At Risk' || caseObj.Case_Reason_dependent__c=='Cancellation' || caseObj.Case_Reason_dependent__c=='Downsell')){
                        if(accountMap!=null && accountMap.containsKey(caseObj.AccountId)){
                            Account acc = accountMap.get(caseObj.AccountId);
                            Decimal conversionRate = 1;
                            if(mapConversion!=null && mapConversion.containsKey(acc.CurrencyIsoCode)){
                                conversionRate = mapConversion.get(acc.CurrencyIsoCode);
                            }
                            if(acc.Segment__c=='Channel'){
                                if(oldMap==null && caseObj.ACV_At_Risk__c!=null && caseObj.ACV_At_Risk__c>0){
                                    caseObj.ACV_At_Risk__c = (caseObj.ACV_At_Risk__c / conversionRate).setScale(2, RoundingMode.HALF_UP);
                                }
                            }
                            if(acc.Segment__c!='Channel'){
                                //ACV_At_Risk__c
                                if(oldMap==null || (caseObj.ACV_At_Risk__c != oldMap.get(caseObj.Id).ACV_At_Risk__c)){
                                    if(caseObj.ACV_At_Risk__c!=null && acc.ACV__c!=null && caseObj.ACV_At_Risk__c > (acc.ACV__c/conversionRate) ){
                                        caseObj.addError('ACV at Risk can not be more than Account ACV');
                                    }else if((caseObj.ACV_At_Risk__c==0 || caseObj.ACV_At_Risk__c==null) && accountMap.get(caseObj.AccountId).ACV__c!=null){
                                        caseObj.ACV_At_Risk__c = (accountMap.get(caseObj.AccountId).ACV__c / conversionRate).setScale(2, RoundingMode.HALF_UP);
                                    }
                                }

                                //Debook__c
                                caseObj.Debook__c='';
                                if(acc.Original_Contract_Start_Date__c!=null && acc.Segment__c!=''){
                                    Integer totalDebookDays =  (Date.valueOf(acc.Original_Contract_Start_Date__c)).daysBetween(system.today());
                                    Integer daysCheck = 0;
                                    if(acc.Segment__c=='Small Business'){
                                        daysCheck = 90;
                                    }else{
                                        daysCheck = 240;
                                    }
                                    Integer contractMonth = Date.valueOf(acc.Original_Contract_Start_Date__c).month();
                                    Integer contractYear = Date.valueOf(acc.Original_Contract_Start_Date__c).year();
                                    Integer systemMonth = system.today().month();
                                    Integer systemYear = system.today().year();
                                    //caseObj.Debook__c='Cross-quarter Debook';
                                    //
                                    if(contractyear==systemYear && getQuarter(contractMonth) == getQuarter(systemMonth)){
                                        caseObj.Debook__c='In-quarter Debook';
                                    }
                                    if(caseObj.Debook__c!='In-quarter Debook' && daysCheck >= totalDebookDays){
                                        caseObj.Debook__c='Cross-quarter Debook';
                                    }
                                }
                            }
                            //Past_Due__c
                            if(acc.Current_Contract_End_Date__c!=null && system.today()>acc.Current_Contract_End_Date__c){
                                Integer totalDays =  (Date.valueOf(acc.Current_Contract_End_Date__c)).daysBetween(system.today());
                                if(totalDays>0 && totalDays<=30){
                                    caseObj.Past_Due__c='1 - 30 Days';
                                }else if(totalDays>30 && totalDays<=90){
                                    caseObj.Past_Due__c='31 - 90 Days';
                                }else if(totalDays>90 && totalDays<=180){
                                    caseObj.Past_Due__c='91 - 180 Days';
                                }else if(totalDays>180 && totalDays<=365){
                                    caseObj.Past_Due__c='181 - 365 Days';
                                }else if(totalDays>365){
                                    caseObj.Past_Due__c='365+ Days';
                                }
                            }else{
                                caseObj.Past_Due__c='';
                            }
                        }
                    }
                }
            }
             
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.updateChurnData\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.updateChurnData');}
    }
    
    public static String getQuarter(Integer month){
        String qtr ='';
        if(month<=3){
            qtr ='Q1';
        }else if(month<=6){
            qtr ='Q2';
        }else if(month<=9){
            qtr ='Q3';
        }else if(month<=12){
            qtr ='Q4';
        }
        return qtr;
    }

    public static void updateCaseOnTalkDeskActivity(List<Case> caseList,Map<Id,Case> oldMap){
        try{
            MAP<STRING,STRING> mapInteraction = new MAP<STRING,STRING>();
            for(case cse : caseList){
                if(String.isNotBlank(cse.TD_Interaction_ID__c) && UserInfo.getUserName()==Label.TalkdeskUsername){
                    mapInteraction.put(cse.TD_Interaction_ID__c,cse.Id);
                }
            }            
            if(mapInteraction.KeySet().size()>0){
                LIST<talkdesk__Talkdesk_Activity__c>  tdActivity = new LIST<talkdesk__Talkdesk_Activity__c>([Select Id,talkdesk__Case__c,talkdesk__Interaction_Id__c from talkdesk__Talkdesk_Activity__c where talkdesk__Interaction_Id__c =:mapInteraction.keySet()]);
                for(talkdesk__Talkdesk_Activity__c tda : tdActivity){
                    if(mapInteraction.containsKey(tda.talkdesk__Interaction_Id__c)){
                        tda.talkdesk__Case__c = mapInteraction.get(tda.talkdesk__Interaction_Id__c);
                    }
                } 
                update tdActivity;
            }
            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.updateCaseOnTalkDeskActivity\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'CaseTriggerHandler.updateCaseOwnerFromTalkDesk');
                            }
    }

    public static void removeJIRAId(List<Case> newCases){
        try{
            for(Case rec : newCases){
                if(rec.JIRA_ticket_id__c != null){
                    rec.JIRA_ticket_id__c = null;
                    rec.JIRA_Ticket_Created__c = false;
                    rec.Jira_Assignee__c = null;
                    rec.Jira_Labels__c = null;
                    rec.Jira_Ticket_creation_date__c = null;
                    rec.Jira_ticket_status__c = null;
                }
                if(rec.Reason_c__c != null && rec.Reason_c__c.contains('Closed After 3 Strikes')){
                    rec.Reason_c__c = null;
                }
        	}
        }    
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CaseTriggerHandler.removeJIRAId\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CaseTriggerHandler.removeJIRAId');}
    }

    public static void updateAccCustomerType(List<Case> caseList,Map<Id,Case> oldMap){
        try{
            Set<Id> accIdCloseCaseSet = new Set<Id>();
            List<Account> accList = new List<Account>();
            Date accOldDate = Date.valueof(label.Account_Old_Probationary_Date);
            for(case cse : caseList){
                if(cse.Case_Reason_dependent__c == 'Cancellation' && cse.Account_Segment__c == 'Channel' && cse.AccountId != null && oldMap != null && cse.IsClosed && oldMap.get(cse.Id).IsClosed != cse.IsClosed){
                    //if(!cse.IsClosed && (oldMap == null || (oldMap != null && (oldMap.get(cse.Id).AccountId != cse.AccountId || oldMap.get(cse.Id).IsClosed != cse.IsClosed)))) accIdSet.add(cse.AccountId);
                    accIdCloseCaseSet.add(cse.AccountId);
                }
            }
            /*if(accIdSet.size() > 0 ){
                for(Account acc : [Select Id, Customer_Type__c From Account Where id IN: accIdSet And Birdeye_Entity__c = 'Birdeye AU' And Active_locations_in_Dashboard__c > 10 And Total_Past_Due__c = 0]){
                    acc.Customer_Type__c = 'Probationary';
                    accList.add(acc);
                }
            }*/
            if(accIdCloseCaseSet.size() > 0 ){
                for(Account acc : [Select Id, Customer_Type__c, (Select id From Cases Where isclosed = false and Case_Reason_dependent__c = 'Cancellation' ) From Account Where id IN: accIdCloseCaseSet And Birdeye_Entity__c = 'Birdeye AU' And Active_locations_in_Dashboard__c > 10 And (Total_Past_Due__c = 0 OR Total_Past_Due__c = null) And Customer_Type__c = 'Probationary' AND Original_Contract_Start_Date__c >=: accOldDate AND Current_Contract_Start_Date__c >=:accOldDate AND Account_Status__c = 'Active']){
                    If(acc.Cases.Size() == 0){
                        acc.Customer_Type__c = 'Recurring';
                        accList.add(acc);
                    }
                }
            }
            
            if(accList.size() > 0){
                TAF_Account_BeforeUpdate.isAccountTriggerBypass = true;
                TAF_Account_AfterUpdate.isAccountTriggerBypass = true;
                update accList;
                TAF_Account_BeforeUpdate.isAccountTriggerBypass = false;
                TAF_Account_AfterUpdate.isAccountTriggerBypass = false;
            }
        }catch(Exception ex){Log.get().add(ex, 'CaseTriggerHandler.updateAccCustomerType');}
    }
    
    public static void onSuccesPortalURLInsert(List<Case> caseList,Map<Id,Case> oldMap){
        try{
            Set<Id> caseIdSet = new Set<Id>();
            for(case cse : caseList){
                if(oldMap == null && cse.Support_Portal_Attachment__c != null){
                    caseIdSet.add(cse.Id);
                }
            }
            if(caseIdSet.size() > 0){
                
                sendEmailWithAttachment(caseIdSet);
            }
        }catch(Exception ex){Log.get().add(ex, 'CaseTriggerHandler.onSuccesPortalURLInsert');}
    }
    
    @future (callout=true)
    public static void sendEmailWithAttachment(Set<Id> caseIdSet){
        try{
            if(caseIdSet.size() > 0){
                String etId = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Case_Create_Email' Limit 1].Id;
                List<Case> caseList = [SELECT Id, Owner.Email, OwnerId, Account.CC_Rep__r.Email, Account.CC_Rep__c, Subject, Account.Name,Support_Portal_Attachment__c,ContactId, SuppliedEmail FROM Case WHERE Id IN :caseIdSet];
                List<ContentVersion> contentVersionList = new List<ContentVersion>();
                List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
                //List<Messaging.MassEmailMessage> emailsToSend = new List<Messaging.MassEmailMessage>();
                
                for( Case cse : caseList ){
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(cse.Support_Portal_Attachment__c);
                    req.setMethod('GET');
                    req.setTimeout(60000); // 60 seconds timeout for large files
                    req.setHeader('Content-Type', 'application/octet-stream');
                    
                    Http http = new Http();
                    HttpResponse res = http.send(req);
                    if (res.getStatusCode() == 200) {
                        String contentType = res.getHeader('Content-Type');
                        
                        Blob fileContent = res.getBodyAsBlob();
                        String fileName = Account.Name+' '+cse.Subject+'.xlsx';
                        
                        ContentVersion contentVersion = new ContentVersion();
                        contentVersion.Title = fileName;
                        contentVersion.PathOnClient = fileName;
                        contentVersion.VersionData = fileContent;
                        contentVersion.FirstPublishLocationId = cse.Id;
                        contentVersionList.add(contentVersion);
                        //insert contentVersion;
                        
                        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                        attachment.setFileName(fileName);
                        attachment.setBody(fileContent);
                        attachment.ContentType = contentType;
                        //attachment.ContentType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
                        
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        mail.setTemplateId(etId);
                        if(cse.ContactId != null){
                            mail.setTargetObjectId(cse.ContactId);
                            mail.setWhatId(cse.Id);
                        }else{
                            mail.setTargetObjectId(cse.OwnerId);
                        }
                        List<String> emailAddress = new List<String>();
                        mail.setsaveasActivity(false);
                        if(cse.Account.CC_Rep__c != null) emailAddress.add(cse.Account.CC_Rep__r.Email);
                        if(cse.SuppliedEmail != null) emailAddress.add(cse.SuppliedEmail);
                        if(emailAddress.size() > 0){
                            mail.setToAddresses(emailAddress);
                        }
                        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });
                        emailsToSend.add(mail);                        
                    }else{
                        Log.get().publish('Response : '+JSON.serialize(res)+'\n'+'Code : '+res.getStatusCode()+'\n'+'Message : '+'Email With Attachment Failed', 'sendEmailWithAttachment', cse.Id);
                    }
                }
                if(contentVersionList.size() > 0){
                    insert contentVersionList;
                    Messaging.sendEmail(emailsToSend);
                }
            }
        }catch(Exception ex){Log.get().add(ex, 'CaseTriggerHandler.sendEmailWithAttachment');}
    }
    
    public static void onCancelCaseCreationValidation(List<Case> caseList,Map<Id,Case> oldMap){
        try{
            Set<Id> accIdSet = new Set<Id>();
            list<case> caseLst = new list<case>();
            for(case cse : caseList){
                if(cse.Case_Reason_dependent__c =='Cancellation' && cse.AccountId != null && !cse.IsClosed && (oldMap == null || (oldMap != null && cse.Case_Reason_dependent__c != oldMap.get(cse.Id).Case_Reason_dependent__c))){
                    accIdSet.add(cse.AccountId);
                    caseLst.add(cse);
                }
            }
            if(accIdSet.size() > 0){
                MAP<Id, Account> accMap = new Map<Id, Account>([Select Id, (Select id From cases where isClosed = false And Case_Reason_dependent__c = 'Cancellation' limit 1) From Account Where Id IN: accIdSet]);
                for(case cse : caseLst){
                    if(accMap.get(cse.AccountId).cases.size() > 0){
                        cse.addError('An open Cancellation Case already exists. PLease update the case comment with new cancellation details.');
                    }
                }
            }
        }catch(Exception ex){Log.get().add(ex, 'CaseTriggerHandler.onCancelCaseCreationValidation');}
    }
    
    public static void onCancelCaseCreation(List<Case> caseList,Map<Id,Case> oldMap){
     //   try{
            Date createdPlus29;
            Set<Id> accIdSet = new Set<Id>();
            list<case> caseLst = new list<case>();
            list<Opportunity> updateOppList = new list<Opportunity>();
            Map<Id, Id> updateCaseMap = new Map<Id, Id>();
            for(case cse : caseList){
                if(cse.Case_Reason_dependent__c =='Cancellation' && cse.AccountId != null && !cse.IsClosed && (oldMap == null || (oldMap != null && (cse.Case_Reason_dependent__c != oldMap.get(cse.Id).Case_Reason_dependent__c || cse.AccountId != oldMap.get(cse.Id).AccountId)))){
                    accIdSet.add(cse.AccountId);
                    caseLst.add(cse);
                }
            }
            if(accIdSet.size() > 0){
                MAP<Id, Account> accMap = new Map<Id, Account>([Select Id, Current_Contract_End_Date__c, (Select id,CloseDate,StageName,Original_Contract_Start_Date__c,Opportunity_Sales_Segment__c,Past_ACV__c,CTP_Amount__c,Cancellation_Case_Type__c From opportunities where isClosed = false And Type = 'Renewal' limit 1) From Account Where Id IN: accIdSet]);
                for(case cse : caseLst){
                    createdPlus29 = cse.CreatedDate.date().addDays(29);
                    Account tempAccRec = accMap.get(cse.AccountId);
                    Opportunity tempRec;
                    if(tempAccRec.opportunities.size()>0){
                        tempRec =tempAccRec.opportunities[0];
                        if(tempAccRec.Current_Contract_End_Date__c != null ) {
                            tempRec.CloseDate = (tempAccRec.Current_Contract_End_Date__c.addDays(-2) > createdPlus29) ? createdPlus29 : tempAccRec.Current_Contract_End_Date__c.addDays(-2);
                        }
                        if(tempRec.Opportunity_Sales_Segment__c != null && tempRec.Opportunity_Sales_Segment__c != '' && tempRec.Opportunity_Sales_Segment__c == 'Small Business'){
                            tempRec.StageName = 'At Risk';
                            tempRec = CancellationCaseType(cse.Subject.toLowerCase(), tempRec.Original_Contract_Start_Date__c, cse.CreatedDate.date(), tempRec);
                        }
                        updateOppList.add(tempRec);
                        if(cse.Opportunity__c != tempRec.Id){
                            updateCaseMap.put(cse.Id, tempRec.Id);
                        }
                    }
                }
                if(updateOppList.size() > 0){
                    UtilityClass.runWithoutSharingLogicUpdateOpp(updateOppList);
                }
                if(updateCaseMap.size() > 0){
                    system.enqueueJob(new Queueable_UpdateCaseRecord(updateCaseMap));
                }
            }
    }
    
    private Static Opportunity CancellationCaseType(String subjectLower, Date origanlaContractStartDate, Date caseCreatedDate, Opportunity tempRec){
        if (subjectLower.contains('past due')) {
            tempRec.CTP_Amount__c = ((-0.885)*tempRec.Past_ACV__c).setScale(2);
            tempRec.Cancellation_Case_Type__c = 'Past Due';
            return tempRec;
        } else if (subjectLower.contains('eom dnr')) {
            tempRec.CTP_Amount__c = ((-0.728)*tempRec.Past_ACV__c).setScale(2);
            tempRec.Cancellation_Case_Type__c = 'EOM DNR';
            return tempRec;
        }
        if (origanlaContractStartDate != null && origanlaContractStartDate >= caseCreatedDate.addMonths(-6)) {
            tempRec.CTP_Amount__c = ((-0.95)*tempRec.Past_ACV__c).setScale(2);
            tempRec.Cancellation_Case_Type__c = 'Newly Sold';
            return tempRec;
        }
        tempRec.Cancellation_Case_Type__c = 'Direct Cancellation/Mid Term';
        tempRec.CTP_Amount__c = ((-0.792)*tempRec.Past_ACV__c).setScale(2);
        return tempRec;
    }
    
    public static void updateRetentionCategory(List<Case> caseList,Map<Id,Case> oldMap){
        try{
            Date createdPlus29;
            list<Opportunity> updateOppList = new list<Opportunity>();
            Set<Id> oppIdSet = new Set<Id>();
             for(case cse : caseList){
                 if(cse.Case_Reason_dependent__c =='Cancellation' && cse.Status =='Closed Saved' && cse.Opportunity__c != null && cse.Retention_Category__c != null && oldMap != null && cse.Status != oldMap.get(cse.Id).Status ){
                     oppIdSet.add(cse.Opportunity__c);
                 }
            }
            if(oppIdSet.size() > 0){
                MAP<Id, Opportunity> oppMap = new MAP<Id, Opportunity>([Select Id, CloseDate,Upsell_Type__c, Retention_Category__c,Opportunity_Sales_Segment__c,MRR__c,Contract_End_Date__c,Previous_MRR__c,Term__c, Account.Current_Contract_End_Date__c From Opportunity Where ID IN: oppIdSet]);
                for(case cse : caseList){
                    createdPlus29 = cse.CreatedDate.date().addDays(29);
                    Opportunity tempRec = oppMap.get(cse.Opportunity__c);
                    if(tempRec.Opportunity_Sales_Segment__c == 'Small Business'){
                        tempRec.CloseDate = tempRec.Account.Current_Contract_End_Date__c.addDays(-2);
                        tempRec.Retention_Category__c = cse.Retention_Category__c;
                        tempRec.Upsell_Type__c = 'AS IS';
                        tempRec.MRR__c = 0;
                        tempRec.Setup_Fees__c = 0;
                        tempRec.CPQ_Amount__c = tempRec.Previous_MRR__c * integer.valueof(tempRec.Term__c);
                        tempRec.Forecasted_ACV__c = tempRec.Previous_MRR__c * integer.valueof(tempRec.Term__c);
                        updateOppList.add(tempRec);
                    }
                }
                if(updateOppList.size() > 0){
                    UtilityClass.runWithoutSharingLogicUpdateOpp(updateOppList);
                }
            }
        }catch(Exception ex){Log.get().add(ex, 'CaseTriggerHandler.onCancelCaseCreation');}
        
    }

    public static void setInitialStatusStartTime(List<Case> triggerNew,Map<Id,Case> oldMap) {
        for (Case c : triggerNew) {
            c.Status_Start_Time__c = System.now();
            c.Total_Status_Time_in_Business_Hours__c = 0; 
        }
    }
    
    public static void calculateStatusDuration(List<Case> newCaseList, Map<Id, Case> oldCaseMap) {
        try{
            List<Case> casesToUpdate = new List<Case>();
            Map<String, BusinessHours> mapBusinessHours = new Map<String, BusinessHours>();
            
            for(BusinessHours bh : [SELECT Id, Name FROM BusinessHours WHERE Name IN ('Support Team', 'Support Team Australia')]){
                mapBusinessHours.put(bh.Name, bh);
            }
            
            
            Set<Id> accountIds = new Set<Id>();
            for (Case c : newCaseList) {
                if (c.AccountId != null) {
                    accountIds.add(c.AccountId);
                }
            }
            Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, BillingCountry FROM Account WHERE Id IN :accountIds]);
            
            
            for (Case newCase : newCaseList) {
                Case oldCase = oldCaseMap.get(newCase.Id);
                
                if (oldCase != null && newCase.Status != oldCase.Status && oldCase.Status_Start_Time__c != null) {
                    
                    Id businessHoursId;
                    if (newCase.BusinessHoursId != null) {
                        businessHoursId = newCase.BusinessHoursId;
                    } else {
                        String country = '';
                        if (newCase.AccountId != null && accountMap.containsKey(newCase.AccountId)) {
                            Account acct = accountMap.get(newCase.AccountId);
                            if (acct.BillingCountry != null) {
                                country = acct.BillingCountry.toLowerCase();
                            }
                        }
                        
                        if ((country == 'australia' || country == 'aus' || country == 'au') && mapBusinessHours.containsKey('Support Team Australia')) {
                            businessHoursId = mapBusinessHours.get('Support Team Australia').Id;
                        } else if (mapBusinessHours.containsKey('Support Team')) {
                            businessHoursId = mapBusinessHours.get('Support Team').Id;
                        }
                    }
                    
                    if (businessHoursId != null) {
                        Long timeInPreviousStatusMillis = BusinessHours.diff(
                            businessHoursId,
                            oldCase.Status_Start_Time__c, 
                            System.now() 
                        );
                        
                        Decimal hoursInPreviousStatus = 0;
                        if (timeInPreviousStatusMillis != null && timeInPreviousStatusMillis > 0) {
                            hoursInPreviousStatus = (Decimal.valueOf(timeInPreviousStatusMillis)).divide(3600000, 2);
                            
                        }
                        
                        Decimal currentTotal = oldCase.Total_Status_Time_in_Business_Hours__c == null ? 0 : oldCase.Total_Status_Time_in_Business_Hours__c;
                        newCase.Total_Status_Time_in_Business_Hours__c = currentTotal + hoursInPreviousStatus;
                        newCase.Status_Start_Time__c = System.now();
                        
                        if (String.isBlank(newCase.Status_Tracking__c)) {
                            newCase.Status_Tracking__c = '';
                        } else {
                            newCase.Status_Tracking__c += '\n';
                        }
                        
                        newCase.Status_Tracking__c += oldCase.Status + ' : ' + hoursInPreviousStatus + ' h';
                    }
                }
            }
        }
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail(
                'CaseTriggerHandler.calculateStatusDuration\n',
                ex.getMessage() + '\n' + ex.getStackTraceString()
            );
            Log.get().add(ex, 'CaseTriggerHandler.calculateStatusDuration');
        }
    }
}