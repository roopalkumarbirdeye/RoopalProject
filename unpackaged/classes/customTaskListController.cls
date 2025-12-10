public class customTaskListController {
    
    transient List<Task> taskList; 
    public List<dataWrapper> taskWrap{get;set;}
    public string sObj {get;set;} 
    public static Date activityDate;
    public static set<id> idsToQuery= new set<Id>();
    
    public customTaskListController() {
        
        try{
            
            dataWrapper tempWrap;       
            sObj = ApexPages.CurrentPage().getParameters().get('id');        
            system.debug('recordId--->'+sObj );
            string objName=findObjectNameFromRecordIdPrefix(sObj);
            string qeryToExcecute=prepareQuery(objName,sObj);
            system.debug(qeryToExcecute);
            taskList= Database.query(qeryToExcecute); 
            
            system.debug('taskList in constructor--->'+taskList);
            if(taskList.size()>0){
                taskWrap=new List<dataWrapper>();
                
                for(Task taskObj:taskList){
                    tempWrap= new dataWrapper();
                    tempWrap.Id=taskObj.id;
                    tempWrap.activityType=activityType(taskObj);
                    tempWrap.subject=removeTextSubject(taskObj);
                    fromDescription frmDes=new fromDescription();
                    toDescription toDesc=new toDescription ();
                    
                    if(taskObj.Owner!=null || taskObj.Who!=null){
                        if(tempWrap.activityType=='Inbound Call' || tempWrap.activityType=='Inbound Email'){
                            frmDes.ownderId=taskObj.Who.id;
                            frmDes.ownerName=taskObj.Who.Name;
                            toDesc.contactId=taskObj.Owner.id;
                            toDesc.contactName=taskObj.Owner.Name;
                            
                        }
                        else{
                            frmDes.ownderId=taskObj.Owner.id;
                            frmDes.ownerName=taskObj.Owner.Name;
                            toDesc.contactId=taskObj.Who.id;
                            toDesc.contactName=taskObj.Who.Name;
                        } 
                        
                    }
                    tempWrap.fromDes=frmDes;
                    tempWrap.toDes=toDesc;
                   
                    if(taskObj.ActivityDate!=null){
                        tempWrap.dueDate=taskObj.ActivityDate;    
                    }
                    else{
                        tempWrap.dueDate=taskObj.createdDate.date();
                    }
                    if(taskObj.Description!=null){
                        tempWrap.description=taskObj.Description;    
                    }
                    system.debug('tempWrap---->'+tempWrap);
                    taskWrap.add(tempWrap);
                    
                }
                system.debug('taskWrap---->'+taskWrap);
            }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Error in customTaskListController: ', ex.getMessage()+'\n'+ex.getStackTraceString());
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR,'Some error occured,please contact your System Administrator.'));
        //    Log.get().publish(ex, 'customTaskListController');
        }
    } 
    
    
    private static string activityType(Task tObj){
        
        string activityType='';
        if(tObj.rcsfl__RC_Logging_Type__c!=null && tObj.CallType!=null && tObj.rcsfl__RC_Logging_Type__c.equalsignorecase('call') && tObj.CallType.equalsignorecase('Outbound'))
        {
            activityType='Outbound Call';   
        }
        else if(tObj.rcsfl__RC_Logging_Type__c!=null && tObj.CallType!=null && tObj.rcsfl__RC_Logging_Type__c.equalsignorecase('call') && tObj.CallType.equalsignorecase('Inbound'))
        {
            activityType='Inbound Call';    
        }
        
        else if( tObj.Type=='Email' && tObj.Subject.contains('[Outreach] [Email] [Out]') )
        {
            activityType='Outbound Email';  
        }
        else if( tObj.Type=='Email' && tObj.Subject.contains('[Outreach] [Email] [In]'))
        {
            activityType='Inbound Email';   
        }
        else if( tObj.Type=='Email' && tObj.Subject.contains('Email:'))
        {
            activityType='Outbound Email';   
        }
        else if( tObj.Type=='Email')
        {
            activityType='Email';   
        }        
        
        return activityType;
    }
    
    private static string removeTextSubject(Task tObj){
        string removedSub=tObj.subject;
        if(String.isNotblank(removedSub) && removedSub.ContainsIgnoreCase('[Outreach] [Email] [Out]') ){
            removedSub=removedSub.replace('[Outreach] [Email] [Out]','');
        }
        else if(String.isNotblank(removedSub) && removedSub.ContainsIgnoreCase('[Outreach] [Email] [In]')){
            removedSub=removedSub.replace('[Outreach] [Email] [In]','');   
        }
        
        return removedSub;
    }
    private static String prepareQuery(string objectName,string parentId){
        try{
            string orderByClause =' ORDER BY ActivityDate DESC';
            string qryFields    = '';
            string whereClause=''; 
            string recidOfContact='';
            for(RelatedTasksOnObject__c conf : RelatedTasksOnObject__c.getAll().values()) {
                if(conf.Name.Contains(objectName)){
                    qryFields = qryFields == '' ?  conf.sObjectField__c : qryFields + ', ' + conf.sObjectField__c;  
                }
            }   
            string query = 'SELECT ' + qryFields + ' FROM TASK ';
            system.debug('query --->>> ' + query );
            
            if(objectName=='Contact' ||  objectName=='Lead'){
                query=query+' WHERE Type<>null AND (Type like '+'\''+'%call%'+'\''+' OR  Type like '+'\''+'%Email%'+'\''+' )  AND '+' WhoId= '+'\''+parentId+'\''+orderByClause ;
                
            }
            else if(objectName=='Account'){
                
                Account objAccount;
                objAccount=[SELECT Id,(SELECT Id,Name FROM CONTACTS),(SELECT Id,CreatedDate FROM Opportunities ) FROM ACCOUNT where id=:parentId];
                
                
                if(objAccount.CONTACTS.size()>0){
                    
                    for(Contact con: objAccount.CONTACTS) {
                        recidOfContact = recidOfContact == '' ?  '\''+con.id+'\'' : recidOfContact + ', ' + '\''+con.id+'\''; 
                    } 
                }   
                if(recidOfContact!=''){
                    whereClause= ' WHERE Type<>null AND (Type like '+'\''+'%call%'+'\''+' OR  Type like '+'\''+'%Email%'+'\''+')  AND ' +' ( WHOId IN ('+recidOfContact   +' ) OR WhatId= '+'\''+parentId+'\''+' ) '+orderByClause;
                }
                else {
                    whereClause= ' WHERE Type<>null AND (Type like '+'\''+'%call%'+'\''+' OR  Type like '+'\''+'%Email%'+'\''+')  AND ' +' (  WhatId= '+'\''+parentId+'\''+' ) '+orderByClause;
                }
                
                
                query=query+whereClause;
                
            }           
            else if(objectName=='Opportunity'){
                
                Opportunity objOppor=[SELECT Id,Name,AccountId,CreatedDate FROM Opportunity where id=:parentId];
                idsToQuery.add(objOppor.id);
                activityDate=objOppor.CreatedDate.dateGMT();
                
                if(objOppor.AccountId!=null){
                  Account objAccount=[SELECT Id,(SELECT Id,Name FROM CONTACTS) FROM ACCOUNT where id=:objOppor.AccountId];
                   idsToQuery.add(objAccount.id);
                
                if(objAccount.CONTACTS.size()>0){
                    
                    for(Contact con: objAccount.CONTACTS) {
                        recidOfContact = recidOfContact == '' ?  '\''+con.id+'\'' : recidOfContact + ', ' + '\''+con.id+'\''; 
                        
                    } 
                }  
                }
                
                if(recidOfContact!=''){
                    
                    whereClause= ' WHERE Type<>null AND (Type like '+'\''+'%call%'+'\''+' OR  Type like '+'\''+'%Email%'+'\''+')  AND  '+'( WHOId IN ('+recidOfContact +') OR WhatId IN  :idsToQuery '+')'+ ' AND ActivityDate>= :activityDate '+orderByClause  ;
                }
                else {
                    whereClause= ' WHERE Type<>null AND (Type like '+'\''+'%call%'+'\''+' OR  Type like '+'\''+'%Email%'+'\''+')  AND  '+'(  WhatId IN :idsToQuery  '+')'+ ' AND ActivityDate>= :activityDate  ' +orderByClause ;
                }
                
                
                
                query=query+whereClause;
            }
            system.debug('Final Query: '+query);        
            return query;
        }
        catch(Exception ex) {
            System.debug('Error while creating Query'+ex.getStackTraceString());
            return null;
        }
    }
    
    public static String findObjectNameFromRecordIdPrefix(String recordIdOrPrefix){
        
        String objectName = '';
        try{
            //Get prefix from record ID
            //This assumes that you have passed at least 3 characters
            String myIdPrefix = String.valueOf(recordIdOrPrefix).substring(0,3);
            
            //Get schema information
            Map<String, Schema.SObjectType> gd =  Schema.getGlobalDescribe(); 
            
            //Loop through all the sObject types returned by Schema
            for(Schema.SObjectType stype : gd.values()){
                Schema.DescribeSObjectResult r = stype.getDescribe();
                String prefix = r.getKeyPrefix();
                System.debug('Prefix is ' + prefix);
                
                //Check if the prefix matches with requested prefix
                if(prefix!=null && prefix.equals(myIdPrefix)){
                    objectName = r.getName();
                    System.debug('Object Name! ' + objectName);
                    break;
                }
            }
        }catch(Exception e){
            System.debug(e);
        }
        return objectName;
    }
    
    public class dataWrapper{
        public string Id{get;set;} 
        public string activityType{get;set;}
        public string subject{get;set;}
        public fromDescription fromDes{get;set;}  
        public toDescription toDes{get;set;}
        public Date dueDate{get;set;}
        public string description{get;set;}
    }
    
    public class fromDescription {
        public string ownderId{get;set;}    
        public string ownerName{get;set;}
    }
    public class toDescription {
        public string contactId{get;set;}    
        public string contactName{get;set;}
    }  
    
}