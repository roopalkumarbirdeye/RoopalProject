/**
Purpose of class: Batch class for creating past due invoices - after 10 days of past due
Created By:Gaurab Bhardwaj
Modified By:Faisal Khan
Updated :22/05/2019
User Story:BIRDEYE-47796
Modified By:Om Shankar
Updated :12/01/2021
User Story:https://birdeye.atlassian.net/browse/BIRDEYE-78677
Modified By: Ravi
Updated : 18/09/2023
User Story: BIRDEYE-125744 - UK & AU past due cases assignment in SF 
**/
global class Batch_CreateCaseRecurlyInvoicePastDue implements Database.Batchable<sObject>,Database.Stateful  {
    String Status='Past Due';
    String recurlyAccountStatus='Active';
    public String errors;
    Date checkDt10;
    Date checkDt1;
    
    public Map<String,String> mapCodeToOwnership = new Map<String,String>();
    public Map<String,String> mapCodeToCategory = new Map<String,String>();
    public Map<String,Decimal> mapCodeToCreationDay = new Map<String,Decimal>();
    public Map<String,String> mapCodeToDeclineCode = new Map<String,String>();
    public Map<String,String> mapQueueToId = new Map<String,String>();
    
    global Batch_CreateCaseRecurlyInvoicePastDue()
    {
        Status='Past Due';
        recurlyAccountStatus='Active';
        errors='Errors';    
        checkDt10=datetime.now().date().adddays(-10); 
        checkDt1=datetime.now().date().adddays(-1);   
        

    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        //Invoice_Past_Due_Age__c>=10
    //   	System.debug('checkDt10 '+checkDt10);
    //    System.debug('checkDt1 '+checkDt1);
    //    System.debug('Query=='+'select Name,recurly_v2__Account__c,Invoice_Past_Due__c,recurly_v2__Due_At__c from recurly_v2__Recurly_Invoice__c where Invoice_Past_Due__c=false and recurly_v2__Account__c<>null and recurly_v2__Status__c =:status and recurly_v2__Recurly_Account__r.recurly_v2__Status__c=:recurlyAccountStatus and (DAY_ONLY(convertTimezone(recurly_v2__Due_At__c))=:checkDt10 OR DAY_ONLY(convertTimezone(recurly_v2__Due_At__c))=:checkDt1)');
   //     System.debug('records'+Database.getQueryLocator('select Name,recurly_v2__Account__c,Invoice_Past_Due__c,recurly_v2__Due_At__c, (SELECT Id, Name, recurly_v2__Gateway_Name__c, recurly_v2__Gateway_Type__c, recurly_v2__Gateway_Response_Code__c, recurly_v2__Invoice_Status__c from recurly_v2__Recurly_Transactions__r order by createddate desc LIMIT 1) from recurly_v2__Recurly_Invoice__c where Invoice_Past_Due__c=false and recurly_v2__Account__c<>null and recurly_v2__Status__c =:status and recurly_v2__Recurly_Account__r.recurly_v2__Status__c=:recurlyAccountStatus and (DAY_ONLY(convertTimezone(recurly_v2__Due_At__c))=:checkDt10 OR DAY_ONLY(convertTimezone(recurly_v2__Due_At__c))=:checkDt1)'));
        return Database.getQueryLocator('select Name,recurly_v2__Account__c,Invoice_Past_Due__c,recurly_v2__Due_At__c, recurly_v2__Account__r.Customer_Segment__c, recurly_v2__Account__r.CC_Rep__c, recurly_v2__Account__r.Birdeye_Entity__c, (SELECT Id, Name, recurly_v2__Gateway_Name__c, recurly_v2__Gateway_Type__c, recurly_v2__Gateway_Response_Code__c, recurly_v2__Invoice_Status__c from recurly_v2__Recurly_Transactions__r order by createddate desc LIMIT 1) from recurly_v2__Recurly_Invoice__c where Invoice_Past_Due__c=false and recurly_v2__Account__c<>null and recurly_v2__Status__c =:status and recurly_v2__Recurly_Account__r.recurly_v2__Status__c=:recurlyAccountStatus and (DAY_ONLY(convertTimezone(recurly_v2__Due_At__c))=:checkDt10 OR DAY_ONLY(convertTimezone(recurly_v2__Due_At__c))=:checkDt1)');
        
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {
    	System.debug('scope'+scope);
        recurly_v2__Recurly_Invoice__c  objRInv;
        Map<Id,Account> mapAcc;
        List<case> lstCaseCreate = new List<case>();
        List<CaseComment> lstCaseComment= new List<CaseComment>();
        Set<Id> setAccIds = new Set<Id>();
        //System.debug('Acount Id'+objRInv.recurly_v2__Account__c);
        try
        {         
            List<Decline_code__mdt> allCodes = new List<Decline_code__mdt>();
            if(mapCodeToOwnership.keySet().size() == 0){
                allCodes = [SELECT Id, Label, Case_creation_day__c, Ownership__c, Case_category__c, Code__c FROM Decline_code__mdt]; 
                for(Decline_code__mdt code : allCodes){
                    String declineCode = code.Label;
                    if(code.Label.contains('errorcode_')){
                        declineCode = String.valueof(code.Label.remove('errorcode_'));
                    }
                    mapCodeToOwnership.put(declineCode, code.Ownership__c);
                    mapCodeToCategory.put(declineCode, code.Case_category__c);
                    mapCodeToCreationDay.put(declineCode, code.Case_creation_day__c);
                    if(code.Code__c != null){
                        mapCodeToDeclineCode.put(declineCode, code.Code__c);
                    }
                }
            }
            
            
            if(mapQueueToId.keySet().size() == 0){
                List<Group> queues = [SELECT Id, Name, Type FROM Group where Name IN ('Retention Team', 'Retention Team AUS', 'Retention Team UK')];
                for(Group q : queues){
                    mapQueueToId.put(q.Name, q.Id);
                }
            }
            
            
            //get all code and create map of 
            //code and days
            //code and owner
            //code and case Category
            for(Sobject obj : scope)
            {
                objRInv =(recurly_v2__Recurly_Invoice__c)obj; 
                setAccIds.add(objRInv.recurly_v2__Account__c);               
            }
            if(!setAccIds.isempty())    
            {
                List<Case> caseList = [SELECT id,Case_Reason_dependent__c,AccountId FROM Case where AccountId IN : setAccIds AND Case_Reason_dependent__c IN ('Cancellation','Birdeye Legal','External Agency') AND IsClosed = false AND status!= 'Resolved' ];
                for(Case eachCase : caseList){
                    if(setAccIds.contains(eachCase.AccountId)){
                        setAccIds.remove(eachCase.AccountId);
                    }
                    
                }
                
                mapAcc = new Map<Id,Account>([select id,name,Customer_Segment__c, Birdeye_Entity__c, CC_Rep__c,CC_Rep__r.IsActive,ownerid,(Select Id,Type,Modules__c,Status,Case_Reason_dependent__c,Subject FROM CASES WHERE Type='Support' AND Modules__c='Past Due' AND (Case_Reason_dependent__c='Billing' OR Case_Reason_dependent__c='Cancellation') AND isclosed = false AND status!= 'Resolved') from account where id in: setAccIds]);
                //BIRDEYE-125744 - UK & AU past due cases assignment in SF 
                Map<String, String> birdeyeEntityOwnerIdMap = new Map<String, String>();
                for(Past_Due_Case_Owner_Assignment__mdt pdcoa : [SELECT Id, Birdeye_Entity__c, Owner_Id__c FROM Past_Due_Case_Owner_Assignment__mdt]){
                    if(pdcoa != null && pdcoa.Birdeye_Entity__c !=null && pdcoa.Owner_Id__c != null){
                         birdeyeEntityOwnerIdMap.put(pdcoa.Birdeye_Entity__c, pdcoa.Owner_Id__c);
                    }
                }
                for(sobject obj: scope)
                {
                    objRInv =(recurly_v2__Recurly_Invoice__c)obj; 
                    boolean newFlow = false;
                    if(!mapAcc.containsKey(objRInv.recurly_v2__Account__c)){
                        continue;
                    }
                    if(objRInv.recurly_v2__Recurly_Transactions__r.size() != 0 && (objRInv.recurly_v2__Recurly_Transactions__r.size() > 0 &&
                                                                                  (objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Name__c == 'Stripe' || objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Name__c == 'Check Commerce ACH') &&
                                                                                  objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Invoice_Status__c == 'past_due' && 
                                                                                  objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Response_Code__c != null)){
                                                                                      
                        String code = String.valueof(objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Response_Code__c );
                                                                                      if(mapCodeToCategory.containsKey(code)){
                                                                                          newFlow = true;
                                                                                      }
                                                                                      if(!mapCodeToCategory.containsKey(code) && objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Name__c == 'Check Commerce ACH'){
                                                                                          newFlow = true;
                                                                                      }
                        
                    }
                    
             //       objRInv.Invoice_Past_Due__c=true;
                    Account objAcc = mapAcc.get(objRInv.recurly_v2__Account__c);
                    id caseOwnerid;
                    boolean autoAssign=true;
                    if(newFlow){
                        
                        String codeOf = 'Credit card';
                        if(objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Name__c == 'Check Commerce ACH'){
                            codeOf = 'ACH';
                        }
                        String code = String.valueof(objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Response_Code__c) ;
                        Integer daysBetween = objRInv.recurly_v2__Due_At__c.date().daysBetween(DateTime.now().date());
                        String declineCode = code;
                        String caseCategory;
                        if(!mapCodeToCreationDay.containsKey(code) && objRInv.recurly_v2__Recurly_Transactions__r[0].recurly_v2__Gateway_Name__c == 'Check Commerce ACH' && daysBetween < 2 ){}
                        else if(mapCodeToCreationDay.get(code) > 9 && daysBetween > 9){}
                  //      else if(mapCodeToCreationDay.get(code) < 2 && daysBetween < 2){}
                		else if(mapCodeToCreationDay.get(code) <2 && (daysBetween <2 || daysBetween == 10)){}
                        else{
                            continue;
                        }
                        objRInv.Invoice_Past_Due__c=true;
                        
                        if(mapCodeToDeclineCode.containsKey(code)){
                            declineCode = mapCodeToDeclineCode.get(code);
                        }
                        if(mapCodeToCategory.containsKey(code)){
                            caseCategory = mapCodeToCategory.get(code);
                        }
                        else{caseCategory = 'Billing';}
                         
                        String subjectForCase = 'Past due: '+codeOf+' decline code: '+declineCode+', Customer name: '+objAcc.Name+', Invoice number: '+objRInv.Name;

                        if(mapCodeToOwnership.containsKey(code) && mapCodeToOwnership.get(code) == 'CSM'){
                            if(objAcc.cases.size()>0){
                                continue;
                            }
                            if(objAcc <>null && objAcc.Customer_Segment__c != null && objAcc.Customer_Segment__c == 'Small Business' && objAcc.cases.size()==0){
                                if(objAcc.Birdeye_Entity__c == 'Birdeye AU'){
                                	caseownerid=mapQueueToId.get('Retention Team AUS');
                                }
                                else if(objAcc.Birdeye_Entity__c == 'Birdeye UK'){
                                    caseownerid=mapQueueToId.get('Retention Team UK');
                                }
                                else{
                                    caseownerid=mapQueueToId.get('Retention Team');
                                }
                                
                            }
                            else if(objAcc <>null && objAcc.Customer_Segment__c != 'Small Business' && objAcc.cases.size()==0){
                            	caseownerid=objAcc.CC_Rep__c;
                            }
                            else{
                                caseownerid=objAcc.CC_Rep__c;
                            }
                            if(objAcc.cases.size()==0){
                                autoAssign=false;
                                Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c=caseCategory,Subject=subjectForCase,ownerid=caseOwnerid);
                                lstCaseCreate.add(objCase);
                            }
                        }
                        else{
                            if(objAcc.cases.size()>0){
                                continue;
                            }
                            
                            if(objAcc <> null && objAcc.Birdeye_Entity__c <> null && birdeyeEntityOwnerIdMap.containskey(objAcc.Birdeye_Entity__c) && birdeyeEntityOwnerIdMap.get(objAcc.Birdeye_Entity__c) != null){
                                                   
                                caseownerid=birdeyeEntityOwnerIdMap.get(objAcc.Birdeye_Entity__c);
                                autoAssign=false;
                                Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c=caseCategory,Subject=subjectForCase,ownerid=caseOwnerid);
                                lstCaseCreate.add(objCase);
                            
                        
                    		}
                    else {
                        if(objAcc <>null && objAcc.Customer_Segment__c<>null && objAcc.cases.size()==0)
                        {
                            if(objAcc.Customer_Segment__c=='Small Business')
                            {
                                
                                caseownerid=label.SMB_Past_Due_Queue;
                                autoAssign=false;
                            }                    
                            else if(objAcc.Customer_Segment__c=='Mid Market' || objAcc.Customer_Segment__c=='Commercial' )
                            { 
                               
                                    caseownerid=label.MM_ENT_Past_Due_Queue;
                                    autoAssign=false;
    
                            }
                            else if(objAcc.Customer_Segment__c=='Channel' ||objAcc.Customer_Segment__c=='Enterprise')
                            {   
                                caseownerid=label.Channel_Past_Due_Queue;
                                autoAssign=false;  
                            }
                            else
                            {
                                caseownerid=label.SMB_Past_Due_Queue;
                                autoAssign=false;
    
                            }                  
                            
                            Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c=caseCategory,Subject=subjectForCase,ownerid=caseOwnerid);
                            lstCaseCreate.add(objCase);
                        }
    
                        else if(objAcc <>null && objAcc.Customer_Segment__c==null && objAcc.cases.size()==0)
                        {
                            caseownerid=label.SMB_Past_Due_Queue;
                            autoAssign=false;    
                            Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c=caseCategory,Subject=subjectForCase,ownerid=caseOwnerid);
                            lstCaseCreate.add(objCase);
                        }                   
                        
                       else if(objAcc <>null && objAcc.cases.size()>0)
                        {
                         
                        }
                    }
                            
                            
                        }
                        
                        
                    }
                    //BIRDEYE-125744 - UK & AU past due cases assignment in SF 
                    else{
                        Integer daysBetween = objRInv.recurly_v2__Due_At__c.date().daysBetween(DateTime.now().date());
                        if(daysBetween < 9){continue;}
                        objRInv.Invoice_Past_Due__c=true;
                        if(objAcc <> null && objAcc.Birdeye_Entity__c <> null && birdeyeEntityOwnerIdMap.containskey(objAcc.Birdeye_Entity__c) && birdeyeEntityOwnerIdMap.get(objAcc.Birdeye_Entity__c) != null){
                        if(objAcc.cases.size()==0){                            
                            caseownerid=birdeyeEntityOwnerIdMap.get(objAcc.Birdeye_Entity__c);
                            autoAssign=false;
                            Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c='Billing',Subject=('Invoice is Past Due : '+objAcc.name+', Invoice#: '+objRInv.Name),ownerid=caseOwnerid);
                            lstCaseCreate.add(objCase);
                            
                        }else if(objAcc.cases.size()>0){                            
                         /*   for (Case cas:objAcc.cases){                                
                                 if(cas.status=='Resolved'){
                                    cas.status='In Support';                                    
                                    Casecomment commt=new Casecomment(CommentBody=Label.Comment_CaseRecurlyInvoicePastDue+' Past Due Invoice#: '+objRInv.Name,ParentId=cas.id); 
                                    lstCaseComment.add(commt);
                                    lstCaseCreate.add(cas);
                                }
                            } */
                        }
                    }
                    else {
                        if(objAcc <>null && objAcc.Customer_Segment__c<>null && objAcc.cases.size()==0)
                        {
                            if(objAcc.Customer_Segment__c=='Small Business')
                            {
                                //caseownerid=label.Retention_Team_Queue_ID;
                                caseownerid=label.SMB_Past_Due_Queue;
                                autoAssign=false;
                            }                    
                            else if(objAcc.Customer_Segment__c=='Mid Market' || objAcc.Customer_Segment__c=='Commercial' )
                            { 
                               /* if(objAcc.cc_rep__c<>null && objAcc.cc_rep__r.isActive ==true)
                                {
                                    caseOwnerid = objAcc.cc_rep__c;
                                }*/
                                
                                    //caseownerid=label.MM_ENT_Past_Due_Owner;
                                    caseownerid=label.MM_ENT_Past_Due_Queue;
                                    autoAssign=false;
    
                            }
                            else if(objAcc.Customer_Segment__c=='Channel' ||objAcc.Customer_Segment__c=='Enterprise')
                            {   
                                
                                //caseownerid=label.Retention_Team_Queue_ID; 
                                caseownerid=label.Channel_Past_Due_Queue;
                                autoAssign=false;  
                            }
                            else
                            {
                                //caseownerid=label.Retention_Team_Queue_ID;
                               // autoAssign=false;  
                               
                                caseownerid=label.SMB_Past_Due_Queue;
                                autoAssign=false;
    
                            }                  
                            
                            
                            Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c='Billing',Subject=('Invoice is Past Due : '+objAcc.name+', Invoice#: '+objRInv.Name),ownerid=caseOwnerid);
                            lstCaseCreate.add(objCase);
                            
                            
                        }
    
                        else if(objAcc <>null && objAcc.Customer_Segment__c==null && objAcc.cases.size()==0)
                        {
                            caseownerid=label.SMB_Past_Due_Queue;
                            autoAssign=false;    
                            Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Past Due',Status='New',Case_Reason_dependent__c='Billing',Subject=('Invoice is Past Due : '+objAcc.name+', Invoice#: '+objRInv.Name),ownerid=caseOwnerid);
                            lstCaseCreate.add(objCase);
                        }                   
                        
                       else if(objAcc <>null && objAcc.cases.size()>0)
                        {
                         /*   for (Case cas:objAcc.cases){
                                 if(cas.status=='Resolved'){
                                    cas.status='In Support';
                                    
                                    Casecomment commt=new Casecomment(CommentBody=Label.Comment_CaseRecurlyInvoicePastDue+' Past Due Invoice#: '+objRInv.Name,ParentId=cas.id); 
                                    lstCaseComment.add(commt);
                                    lstCaseCreate.add(cas);
                                }
                                 
                            } */
                        }
                    } 
					}
                }
            }
            if(!lstCaseCreate.isempty() || !lstCaseComment.isempty() )
            {  
                if(!lstCaseComment.isempty()) insert lstCaseComment;
                if(!lstCaseCreate.isempty()) {
                //    upsert lstCaseCreate;
                    Database.UpsertResult[] srList = Database.upsert(lstCaseCreate, false);
                    for(Database.UpsertResult sr:srList){
                         if(!sr.isSuccess()){for(Database.Error err : sr.getErrors()) {Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'Case fields that affected this error: ' + err.getFields()+ '\n', 'Batch_CreateCaseRecurlyInvoicePastDue.execute', sr.getId());}}
                     }
                        }
                if(!scope.isempty()) update scope;
            }
            Log.get().publish(); 
        }   
                
        catch(Exception e)
        {
            errors=errors+'\n\n'+e.getmessage()+'\n'+e.getStackTraceString();  
            Log.get().publish(e, 'Batch_CreateCaseRecurlyInvoicePastDue.execute');
        }          
    }

    global void finish(Database.BatchableContext BC){    
        Messaging.SingleEmailMessage mail;
        //send email if errors ocured
        if(errors<>'Errors')
        {
            mail = new Messaging.SingleEmailMessage();
            mail.setplaintextbody(errors);   
            mail.setsubject('Error Occured in Batch_CreateCaseRecurlyInvoicePastDue - '+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }   
    }
}