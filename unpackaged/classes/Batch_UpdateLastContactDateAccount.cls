/*
@Name: Ritesh
@Change:New
@User Stroy : BIRDEYE-93915
@Created Date:- 06/30/2022
@Description :Batch for updating Account Last Contact Date on EmailMessage and Task creation
*/
global class Batch_UpdateLastContactDateAccount implements Database.Batchable<sObject>, Database.Stateful{
    public String query {get;set;}
    global List<String> exception_List = new List<String>();
    global String TypeOfBatch; 
    global Batch_UpdateLastContactDateAccount(String objType){
        if(objType == 'EmailMessage')initQueryEmailMessage();
        if(objType == 'Task')initQueryTask(); 
        TypeOfBatch = objType;
    }
    public void initQueryTask(){        
        query='SELECT id,AccountId,Subject,WhatId,CallDurationInSeconds,CallDisposition,CreatedDate FROM Task WHERE ';
        query= BatchProcessUtil.initQuery(query,'ULCDTask','UpdateTask');//ULCDUpdateFilterLogic custom setting name
        System.debug('Inside initQueryTask Final->' + query);                  
    }
    public void initQueryEmailMessage(){        
        query='SELECT id,RelatedToId,FromAddress,CreatedDate FROM EmailMessage WHERE ';
        query= BatchProcessUtil.initQuery(query,'ULCDEmail','UpdateEmail');//ULCDUpdateEmailFilterLogic custom setting name
        System.debug('Inside initQueryEmailMessage Final->' + query);                  
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<sobject> scope) {
        System.debug('--scope--' + scope.size());
        Map<id,Account> mapAccounts = new Map<id,Account>();
        try{
            if(scope != NULL && scope.size() > 0 && scope[0].getsObjectType() == Task.sObjectType){
                for(sobject sobj :scope){
                    Task Obj = (Task)sobj;
                    if(String.isNotEmpty(Obj.CallDisposition) && Obj.CallDisposition.toLowerCase() =='call connected'
                      && !mapAccounts.containsKey(Obj.AccountId)){
                        System.debug('--Obj--' + Obj.CallDurationInSeconds +'--'+ Obj.CallDisposition); 
                        Account updateAcc = new Account(Last_Contact_Date__c = Obj.CreatedDate.date(), id =Obj.AccountId);
                        mapAccounts.put(Obj.AccountId,updateAcc);
                         
                    }else continue;   
                }
            }
            else if(scope != NULL && scope.size() > 0 && scope[0].getsObjectType() == EmailMessage.sObjectType){
                Map<id,Account> mapAccountsTemp = new Map<id,Account>();
                Map<id,EmailMessage> mapCaseToEmailTemp = new Map<id,EmailMessage>();
                for(sobject sobj :scope){
                    EmailMessage Obj = (EmailMessage)sobj;
                    if(String.isNotEmpty(Obj.FromAddress) && !Obj.FromAddress.containsIgnoreCase('@birdeye.com') && Obj.RelatedToId != null){
                        
                        if( Obj.RelatedToId.getsObjectType() == Account.sObjectType && !mapAccountsTemp.containsKey(Obj.RelatedToId)){
                            Account updateAcc = new Account(Last_Contact_Date__c = Obj.CreatedDate.date(), id =Obj.RelatedToId);
                            mapAccountsTemp.put(Obj.RelatedToId,updateAcc);
                        }//else continue;
                        
                        if(Obj.RelatedToId.getsObjectType() == Case.sObjectType && !mapCaseToEmailTemp.containsKey(Obj.RelatedToId)){
                            mapCaseToEmailTemp.put(Obj.RelatedToId, Obj);
                        }
                    }
                }
                if(mapCaseToEmailTemp.size() > 0){
                    for(Case caseObj : [SELECT id, AccountId  FROM Case WHERE id IN:mapCaseToEmailTemp.keyset() And  AccountId != null]){
                        Account updateAcc = new Account(Last_Contact_Date__c = mapCaseToEmailTemp.get(caseObj.Id).CreatedDate.date(), id =caseObj.AccountId);
                        mapAccountsTemp.put(caseObj.AccountId,updateAcc);
                    }
                }
                if(mapAccountsTemp.size() > 0){
                    for(Account Obj : [SELECT id,Type FROM Account WHERE id IN:mapAccountsTemp.keyset() AND Type =:'Customer' AND ParentId =NULL 
                                       AND Customer_Segment__c != NULL ]){
                        if(mapAccountsTemp.containsKey(Obj.id))mapAccounts.put(Obj.id,mapAccountsTemp.get(Obj.id));  
                    }
                }
            }
            if(mapAccounts.size() > 0)update mapAccounts.values();
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_UpdateLastContactDateAccount.execute');
        }
    }
    global void finish(Database.BatchableContext BC) { 
        if(TypeOfBatch == 'Task'){
            Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_UpdateLastConDateAcc');
            Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
            Batch_UpdateLastContactDateAccount obj1 = new Batch_UpdateLastContactDateAccount('EmailMessage');
            ID batchprocessid1 = Database.executeBatch(obj1,batchSize);
        }
        if(!exception_List.isempty())BatchProcessUtil.sendErrorNotificationEmail('Batch_UpdateLastContactDateAccount-->', String.join(exception_List,'\n'));
    }  
}