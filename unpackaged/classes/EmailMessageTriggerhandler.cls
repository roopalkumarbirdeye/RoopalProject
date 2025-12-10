/**
Trigger Handler for Email message 
**/
Public Class EmailMessageTriggerhandler
{
    
    static Boolean isFirstrun = true;
    public static boolean isEmailTriggerBypass = false;
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('EmailMessageTriggerhandler');
    
    public static void removeDuplicateEmail2Case(List<emailmessage> triggerNew)
    {
        
        List<Case> casestoDelete = new List<Case>();
        Set<String> caseNums = new Set<String>();
        Set<Id> newcaseIds = new Set<Id>();
        map<String,Case> mapCase = new map<String,Case>();
        map<id,case> mapEmailCase = new map<id,case>();
        String caseIdentifier = Label.Duplicate_Case_Identifier;
        
        try
        {    
            if(isFirstrun)
            {
                for(Emailmessage objEmail: triggerNew)
                {
                    if(objEmail.subject<>null && objEmail.subject.contains(caseIdentifier) && objEmail.incoming)
                    {
                        if(objEmail.subject.substringAfter(caseIdentifier)<>null && objEmail.subject.substringAfter(caseIdentifier).length()>=8)
                        {
                            caseNums.add((objEmail.subject.substringAfter(caseIdentifier)).left(8));
                            newcaseIds.add(objEmail.parentid);
                        }
                    }
                    
                }
                
                if(!caseNums.isempty())
                {
                    List<Case> casestoDel = new List<Case>();
                    List<Emailmessage> emailstoUpdate = new List<Emailmessage>();
                    
                    for(Case objCase : [Select casenumber,subject from case where casenumber in: caseNums and auto_response__c=true])
                    {
                        mapCase.put(objCase.casenumber,objCase);
                    } 
                    
                    mapEmailCase  = new map<id,case>([select id from case where id in : newcaseIds and auto_response__c=false]);
                    
                    system.debug(mapCase);
                    
                    if(mapCase.size()>0)
                    {
                        for(Emailmessage objEmail: triggerNew)
                        {
                            system.debug((objEmail.subject.substringAfter(caseIdentifier)).left(8));
                            system.debug(mapCase.get((objEmail.subject.substringAfter(caseIdentifier)).left(8)));
                            if(mapEmailCase.get(objEmail.parentid)<>null && mapCase.get((objEmail.subject.substringAfter(caseIdentifier)).left(8))<>null)
                            {
                                casestoDel.add(New case(id=objEmail.parentid));    
                                system.debug((objEmail.subject.substringAfter(caseIdentifier)).left(8));
                                Emailmessage objTempE = objEmail.clone(false);
                                objTempE.parentid = mapCase.get((objEmail.subject.substringAfter(caseIdentifier)).left(8)).id; 
                                system.debug(objTempE.parentid);   
                                emailstoUpdate.add(objTempE);                      
                                
                            }    
                        }
                        
                        isFirstrun = false;
                        
                        system.debug(emailstoUpdate);
                        system.debug(casestoDel);
                        
                        if(!emailstoUpdate.isempty())
                            insert emailstoUpdate;
                        
                        system.debug('del cases');
                        
                        if(!casestoDel.isempty())
                            delete casestoDel;                        
                    }
                    
                }
            }
        } 
        catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Trigger_EmailMessage > EmailMessageTriggerhandler.removeDuplicateEmail2Case\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'EmailMessageTriggerhandler.removeDuplicateEmail2Case');
            
        }
        
    }   
    
    //Create external case comment under case for email sent to contact email for dashboard origin cases
    public Static void createExternalComments(List<emailmessage> triggerNew)
    {
        Map<id,id> mapCaseEmail = new Map<id,id>();
        Map<id,case> mapIdCase; 
        List<EmailMessage> lstEmail = new List<EmailMessage>();
        List<External_Case_Comment__c> lstExc= new List<External_Case_Comment__c>();
        
        for(EmailMessage email: triggerNew)
        {
            if(email.parentid<>null && ((String)email.parentid).startsWith('500') && email.Incoming==false)
            {
                mapCaseEmail.put(email.id,email.parentid);
                lstEmail.add(email);
            }
        }
        
        if(!lstEmail.isempty())
        {
            mapIdCase = new Map<id,case>([Select id,origin,contactemail from case where id in: mapCaseEmail.values() and origin='Dashboard']);
            
            for(emailmessage email:lstEmail)
            {
                
                if(mapIdCase.get(email.parentid)<>null && mapIdCase.get(email.parentid).contactemail<>null && ((email.toAddress<>null && email.toAddress.containsignorecase(mapIdCase.get(email.parentid).contactemail)) || (email.CcAddress<>null && email.CcAddress.containsignorecase(mapIdCase.get(email.parentid).contactemail))))
                {
                    External_Case_Comment__c exc = new External_Case_Comment__c();
                    Datetime thisDT = email.CreatedDate; 
                    String emailDate = thisDT.format('dd-MMM-yyyy hh:mm a', 'PST');
                    exc.case__c=mapCaseEmail.get(email.id);
                    exc.Display_Externally__c=true;
                    exc.Case_Owner_Email__c=email.parent.owner.email;
                    exc.Created_From__c='Outbound Email';
                    String htmlbody=(email.htmlbody<>null?email.htmlbody:(email.textbody<>null?email.textbody:''));
                    exc.Comment__c='From:'+email.FromName+' ('+email.FromAddress+') '+'<br/>'+'To:'+(email.ToAddress<>null?email.ToAddress:'')+'<br/>'+(email.CcAddress<>null?'Cc:'+email.CcAddress:'')+'<br/>'+'Date:'+emailDate+'<br/> Subject:'+(email.Subject<>null?email.Subject:'')+'<br/> <br/>'+'Email Body:<br/><br/>'+htmlbody.replace('p{margin-top:0px; margin-bottom:0px;}','');
                    lstExc.add(exc);
                }
            }
            
            if(!lstExc.isempty())
            {
                insert lstExc;
            }
            
        }
    }
    
    
    //BIRDEYE-112628
    public static void updateCaseStatusToInSupport(List<EmailMessage> newEmailMessage){
        List<String> parentCaseIds = new List<String>();
        //List<String> validCaseStatus = new List<String>{'Awaiting Confirmation','Awaiting Customer','In Development','Awaiting Vendor','Resolved','On Hold','With Product','Duplicate'};
        List<String> validCaseStatus = label.UpdateCaseStatusToInSupport.split(',');
        List<Case> listOfParentCase = new List<Case>();
        List<String> roleNames = new List<String>();
        List<String> soqlLikeStr = new List<String>();
        
        if (rolesUsed.get('EmailMes-TechSupport').length()>0)
        {
            roleNames = rolesUsed.get('EmailMes-TechSupport').split(',');
        }
        
        for (String role : roleNames)
        {
          soqlLikeStr.add('%'+role+'%');  
        }
        
        for(EmailMessage message : newEmailMessage){
            if(message.Incoming == true ){
                parentCaseIds.add(message.ParentId);
            }
        }
        if(parentCaseIds.size() == 0){
            return;
        }
        
        Map<Id, Case> parentCases = new Map<Id, Case>([SELECT Id, Status, IsClosed, Owner.UserRoleId, Owner.UserRole.Name FROM Case where Id In: parentCaseIds AND Status In : validCaseStatus AND Owner.UserRole.Name like :soqlLikeStr]);
        
        
        
        for(EmailMessage message : newEmailMessage){
            if(message.Incoming == true && message.FromAddress!= null && !message.FromAddress.contains('@birdeye.com') && parentCases.containsKey(message.ParentId)){
                Case parentCase = parentCases.get(message.ParentId);
                parentCase.Status = 'In Support';
                listOfParentCase.add(parentCase);
            }
        }
        if(listOfParentCase.size() > 0){
            update listOfParentCase;
        }
    }
    
    public static void updateLastActivityDateTime(List<EmailMessage> newEmailMessage){
        Set<Id> setCaseId = new Set<Id>();
        //List<Case> listOfParentCase = new List<Case>(); // Changes  BIRD - 145244 Navy
        for(EmailMessage message : newEmailMessage){
            if(message.Incoming == false && !UserInfo.getName().contains('Integration User') && message.ParentId != null){
                /*Case parentcase = new case();// Changes  BIRD - 145244 Navy
                parentcase.Id = message.ParentId;// Changes  BIRD - 145244 Navy
                parentcase.Last_Activity_Date_Time__c = System.now();// Changes  BIRD - 145244 Navy
                listOfParentCase.add(parentcase);*/ // Changes  BIRD - 145244 Navy
                setCaseId.add(message.ParentId);
            }
        }
        // Changes Start BIRD - 145244 Navy
        /*if(listOfParentCase.size() > 0){
            update listOfParentCase;
        }*/
        // Changes End BIRD - 145244 Navy
        if(setCaseId.size() > 0){
            updateCase(setCaseId);
        }
        
    }
    // Changes Start BIRD - 145244 Navy
    @future
    public static void updateCase(Set<Id> caseIds) {
        List<Case> listOfParentCase = new List<Case>();
        
        for (Id strId : caseIds) {
            Case parentCase = new Case();
            parentCase.Id = strId;
            parentCase.Last_Activity_Date_Time__c = System.now();
            listOfParentCase.add(parentCase);
        }
        
        if (listOfParentCase.size() > 0) {
            update listOfParentCase;
        }
    }
    // Changes End BIRD - 145244 Navy
    
    public static void updateCaseStatusToReopen(List<EmailMessage> newEmailMessage, map<id,EmailMessage> triggeroldMap){
        List<String> parentCaseIds = new List<String>();
        List<EmailMessage> emailMessageToInsert = new List<EmailMessage>();
        List<Case> listOfParentCase = new List<Case>();
        
        Map<Id, case> oldCaseIdToCloneCase = new Map<Id, case>();
        Map<Id, EmailMessage> oldCaseIdToEmail = new Map<Id, EmailMessage>();
        
        for(EmailMessage message : newEmailMessage){
            if(message.Incoming == true ){
                parentCaseIds.add(message.ParentId);
            }
        }
        if(parentCaseIds.size() == 0){
            return;
        }
        else{
            Map<Id, Case> parentCases = new Map<Id, Case>([SELECT Id, Trigger_Detail__c, Integration_Detail__c, AccountId, ContactId, Subject, Case_Reason_dependent__c, Type, Origin, Modules__c, Description, Status, IsClosed, ClosedDate, OwnerId, Owner.Name, Owner_Role__c FROM Case where Id In: parentCaseIds AND IsClosed = true AND CloneCaseCreated__c != 'Yes' AND (NOT Owner.Name like '%Invalid%')]);
            for(EmailMessage message : newEmailMessage){
                if(message.Incoming == true && parentCases.containsKey(message.ParentId)){
                  
                    Case parentCase = parentCases.get(message.ParentId);
                    //parentCase.Status = 'Reopen';
                    //listOfParentCase.add(parentCase);
                    
                    Integer diffinDays = parentCase.ClosedDate.date().daysBetween(System.Today());
                    if(diffinDays > 5 && label.Create_a_new_case_for_TechSupport == 'true' && rolesUsed.get('EmailMes-TechSupport') != null && GetEligibleRoleNames.roleNameContains(parentCase.Owner_Role__c, rolesUsed.get('EmailMes-TechSupport'))){
                        //clone(preserveId, isDeepClone, preserveReadonlyTimestamps, preserveAutonumber)
                        if(triggeroldMap == null){
                            
                            case cloneCase = parentCase.clone(false, true, false, false);
                            cloneCase.status = 'New';
                            cloneCase.ParentId = parentCase.Id;
                            listOfParentCase.add(cloneCase);
                            oldCaseIdToCloneCase.put(parentCase.Id, cloneCase);
                            oldCaseIdToEmail.put(parentCase.Id, message);
                            
                            parentCase.CloneCaseCreated__c = 'Yes';
                            listOfParentCase.add(parentCase);
                        }
                    }else if (parentCase.Case_Reason_dependent__c != 'Onboard'){
                        parentCase.Status = 'Reopen';
                        listOfParentCase.add(parentCase);
                    }
                }
            }
            if(listOfParentCase.size() > 0){
                Upsert listOfParentCase;
            }
            
            for(case cse : parentCases.Values()){
                if(oldCaseIdToEmail.containsKey(cse.Id)){
                    EmailMessage emClone = oldCaseIdToEmail.get(cse.Id).clone(false,true, false, false);
                    emClone.ParentId = oldCaseIdToCloneCase.get(cse.Id).Id;
                    emailMessageToInsert.add(emClone);
                }
            }
            
            if(emailMessageToInsert.size() > 0){
                EmailMessageTriggerhandler.isEmailTriggerBypass = true;
                insert emailMessageToInsert;
                EmailMessageTriggerhandler.isEmailTriggerBypass = false;
            }
        }
    }
    
    
    public static void updateCaseStatusAndCategory(List<EmailMessage> newEmailMessage){
        List<String> parentCaseIds = new List<String>();
        string caseType;
        string caseCategory;
        String emailAddress;
        list<Case> caseToUpdate = new list<Case>();
        Map<Id, String> parentCasesIdToEmail = new Map<Id, String>();
        try{
            for(EmailMessage message : newEmailMessage){
                if(message.Incoming == true && message.ParentId!= null && (message.ToAddress == Label.Case_Owner_Content_Queue || message.ToAddress == Label.Case_Owner_Listing_Queue || message.ToAddress == Label.Case_Owner_Reviews_Queue)){
                    parentCaseIds.add(message.ParentId);
                    parentCasesIdToEmail.put(message.ParentId, message.ToAddress);
                }
            }
            if(parentCaseIds.size() > 0){
                Map<Id, Case> parentCases = new Map<Id, Case>([SELECT Id, AccountId, Case_Reason_dependent__c, Type, OwnerId FROM Case where Id In: parentCaseIds AND IsClosed = false]);
                for(Case caseRec : parentCases.values()){
                    emailAddress = parentCasesIdToEmail.get(caseRec.Id);
                    caseType = (emailAddress==Label.Case_Owner_Content_Queue || emailAddress==Label.Case_Owner_Reviews_Queue || emailAddress==Label.Case_Owner_Listing_Queue) ? 'Managed Services' : 'Support';
                    caseCategory = emailAddress==Label.Case_Owner_Content_Queue ? 'Social' : (emailAddress==Label.Case_Owner_Reviews_Queue ? 'Reviews' :  (emailAddress==Label.Case_Owner_Listing_Queue ? 'Listings' :'Question'));
                    caseRec.Type=caseType;
                    caseRec.Case_Reason_dependent__c=caseCategory;
                    caseToUpdate.add(caseRec);
                }
            }
            if(caseToUpdate.size() > 0) update caseToUpdate;
            
        }catch(Exception ex){}
    }
    
}