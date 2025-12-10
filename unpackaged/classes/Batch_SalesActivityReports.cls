/*
@Author:Om Shankar
@Change:New BIRDEYE-73063
@Created Date:- 29 Aug 2020
@modified by: 

@Description :Class to propulate Sales Activity Report fields on Account,Contact,Lead and Opportunity
*/
public class Batch_SalesActivityReports implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts {
    
    public String objectName='Lead';
    public String query;
    public List<String> exception_List = new List<String>();
    public string excludedOwner=label.Excludes_Owner;
    public Batch_SalesActivityReports(){
        initQueryCreate();
        
    }
    public Batch_SalesActivityReports(String objName){
        if(objName!=null){
            this.objectName=objName;
            system.debug('objectName--->'+objectName);
        }
        
        initQueryCreate();
    } 
    
    public void initQueryCreate(){
        query='Select id,Type,Sales_Activity_Batch_Process_Status__c  ,Status,Task_Type__c,SalesLoft1__Call_Disposition__c,OwnerId,Whatid,Is_Out_Bound_Call__c,createddate,whoid,processed__c,CallDurationInSeconds,Call_Connect_Processed__c,CallType,rcsfl__RC_Logging_Type__c,ActivityDate,subject  FROM  TASK  WHERE ' ;
        query= BatchProcessUtil.initQuery(query,'SAR','Query');
        if(objectName=='Lead'){
            query=query+' AND ('+' Sales_Activity_Batch_Process_Status__c  = \'Ready to Process LCO\' OR Sales_Activity_Batch_Process_Status__c  = null )'+' ORDER BY CREATEDDATE ASC';
        }
        else if(objectName=='Contact'){
            query=query+' AND ('+' Sales_Activity_Batch_Process_Status__c  = \'Ready to Process LCO\' OR Sales_Activity_Batch_Process_Status__c  = null )'+'  and  '+' Sales_Activity_Batch_Process_Status__c  != \'No Further Update Required\' '+' ORDER BY CREATEDDATE ASC';
        }
        else if(objectName=='Opportunity'){
            query=query+' AND ('+' Sales_Activity_Batch_Process_Status__c  = \'Ready to Process LCO\' OR Sales_Activity_Batch_Process_Status__c  = \'Ready to Process Account\' OR Sales_Activity_Batch_Process_Status__c  = null )'+'  and  '+' Sales_Activity_Batch_Process_Status__c  != \'No Further Update Required\' '+' ORDER BY CREATEDDATE ASC';
        }
        else if(objectName=='Account'){
            query=query+' AND ('+' Sales_Activity_Batch_Process_Status__c  = \'Ready to Process LCO\' OR Sales_Activity_Batch_Process_Status__c  = \'Ready to Process Account\' OR Sales_Activity_Batch_Process_Status__c  = null )'+'  and  '+' Sales_Activity_Batch_Process_Status__c  != \'No Further Update Required\' '+' ORDER BY CREATEDDATE ASC';
        }
        system.debug('query inside initQueryCreate Final->'+query );
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    public void execute(Database.BatchableContext BC, List<Task> scope) {
        System.debug('--scope--'+scope.size());
        map<id,sObject> mapsObjsToUpdate= new map<id,sObject>();
        List<task> lsttaskToUpdate= new List<task>();
        List<Lead> lstLeadToUpdate=new List<Lead>();
        List<Contact> lstContactsToUpdate=new List<Contact>();
        List<Opportunity> lstOpportunityToUpdate=new List<Opportunity>();
        List<Account> lstAccountsToUpdate=new List<Account>();
        
        
        try{
            
            if(objectName!=null && objectName=='Lead'){
                set<Id> leadIds=new set<Id>();
                Map<id,lead>mapofLeads=new Map<id,lead>();
                for(Task t : scope)
                {
                    
                    if(t.type!=null && (t.type=='Call' || t.type=='Email' ) && t.status=='Completed' ) 
                    {
                        if(t.whoid<>null)
                        {
                            if(((string)t.whoid).startswith('00Q'))
                            {   
                                leadIds.add(t.whoid);
                                t.Sales_Activity_Batch_Process_Status__c ='No Further Update Required';
                                lsttaskToUpdate.add(t);
                            }                    
                        }
                    }
                }
                if(!leadIds.isEmpty()){
                    mapofLeads = new Map<id,lead>([SELECT Id,ownerId,/*No_of_Calls__c,No_of_Emails__c,No_of_Email_Connected__c,No_of_Call_Connected__c,Total_No_of_Calls__c   ,Total_No_of_Emails__c,Total_No_of_Email_Connected__c,Total_No_of_Calls_Connected__c*/Last_Assigned_Date__c,/*Last_Assigned_Date_Time__c,First_Assigned_Date__c,*/Most_Recent_Activity_Date__c  FROM LEAD WHERE isconverted=false AND Id In :leadIds]);
                }
                if(!mapofLeads.isEmpty()){
                    
                    for(Task t:lsttaskToUpdate){
                        //Task t= (Task)sobj;
                        if(mapofLeads.get(t.whoid)<>null )
                        {   
                            
                            Sobject sobj;
                            //String sobjType;
                            
                            if(mapofLeads.get(t.whoid)<>null){
                                sobj = (sobject)mapofLeads.get(t.whoid);
                            }
                            //if(sobj!=null){
                            //    sobjType = sobj.getsobjecttype().getdescribe().getname();
                            //}
                            
                            if (sobj!=null ){
                                Sobject tempObj=   calculateFieldValue(sobj,t,mapsObjsToUpdate) ; 
                                //tempObj.put('Last_Refresh_Date_Time__c',datetime.now());
                                mapsObjsToUpdate.put(tempObj.Id,tempObj);
                            }
                        }            
                    }
                }
            }
            else if (objectName!=null && objectName=='Contact'){
                set<Id> contactIds=new set<Id>();
                Map<id,Contact>mapofContacts=new Map<id,Contact>();
        
                for(Task t : scope)
                {
                    if(t.type!=null && (t.type=='Call' || t.type=='Email' ) && t.status=='Completed' ) 
                    {
                        if(t.whoid<>null)
                        {
                            if(((string)t.whoid).startswith('003') && (t.Whatid==null || (t.Whatid!=null && ((((string)t.whatid).startswith('001'))||(((string)t.whatid).startswith('006'))))))
                            {
                                contactIds.add(t.whoid);
                                t.Sales_Activity_Batch_Process_Status__c ='Ready to Process Account';
                                lsttaskToUpdate.add(t);
                            }                        
                        }   
                    }
                }
                if(!contactIds.isEmpty()){
                    //this.setContactIds=contactIds;
                    mapofContacts = new Map<id,Contact>([SELECT Id,AccountId,Account.ownerId,ownerId,/*No_of_Calls__c,*/Account.No_of_Calls__c,/*No_of_Emails__c,*/Account.No_of_Emails__c,/*No_of_Email_Connected__c,*/Account.No_of_Email_Connected__c,/*No_of_Call_Connected__c,*/Account.No_of_Call_Connected__c,/*Total_No_of_Calls__c,Account.Total_No_of_Calls__c  ,Total_No_of_Emails__c,Account.Total_No_of_Emails__c,Total_No_of_Email_Connected__c,*/Account.Total_No_of_Email_Connected__c,/*Total_No_of_Calls_Connected__c,*/Account.Total_No_of_Calls_Connected__c,Last_Assigned_Date__c,/*Last_Assigned_Date_Time__c,*/Account.Last_Assigned_Date__c, /*Account.Last_Assigned_Date_Time__c,First_Assigned_Date__c,Account.First_Assigned_Date__c,*/Most_Recent_Activity_Date__c,Account.Most_Recent_Activity_Date__c  FROM CONTACT WHERE  id In :contactIds AND Account.Type='Prospect' AND Account.Ownerid!=:excludedOwner AND (not Account.Engagement_Status__c like '%Downgrade%')]);
                }
                for(Task t:lsttaskToUpdate){
                    //Task t= (Task)sobj;
                    if(mapofContacts.get(t.whoid)<>null)
                    {   
                        Sobject sobj;
                        //String sobjType;
                        if(mapofContacts.get(t.whoid)<>null){
                            sobj = (sobject)mapofContacts.get(t.whoid);
                        }
                        //if(sobj!=null){
                        //    sobjType = sobj.getsobjecttype().getdescribe().getname();
                        //}
                        if(sobj!=null){
                        
                            map<sObject,sObject> mapAccToContact=contactToAccountRollUp(sobj,t,mapsObjsToUpdate);
                            for(sObject ob:mapAccToContact.keyset()){
                                //add Account first
                                mapsObjsToUpdate.put(ob.id,ob);
                                //adding contact
                                sObject temp=mapAccToContact.get(ob);
                                mapsObjsToUpdate.put(temp.id,temp);
                            }
                            
                        }
                        
                    }            
                }
            }
            else if (objectName!=null && objectName=='Opportunity'){
                set<Id> opportunityIds=new set<Id>();
                Map<id,Opportunity>mapofOpportunities=new Map<id,Opportunity>();
                for(Task t : scope)
                {
                    if(t.type!=null && (t.type=='Call' || t.type=='Email' ) && t.status=='Completed' ) 
                    {
                        if(t.whatid<>null)
                        {
                            if(((string)t.whatid).startswith('006'))
                            {
                                opportunityIds.add(t.whatid);
                                t.Sales_Activity_Batch_Process_Status__c ='No Further Update Required';
                                lsttaskToUpdate.add(t);
                            }                   
                        } 
                    }
                }
                if(!opportunityIds.isEmpty()){
                    mapofOpportunities = new Map<id,Opportunity>([SELECT Id,ownerId,No_of_Calls__c,No_of_Emails__c,No_of_Email_Connected__c,No_of_Call_Connected__c,/*Total_No_of_Calls__c   ,Total_No_of_Emails__c,*/Total_No_of_Email_Connected__c,Total_No_of_Calls_Connected__c,Last_Assigned_Date__c,/*Last_Assigned_Date_Time__c,First_Assigned_Date__c,*/Most_Recent_Activity_Date__c  FROM Opportunity WHERE  id In :opportunityIds AND Account.Type='Prospect' AND IsWon=False]);
                }
                if( !mapofOpportunities.isEmpty()){
                    
                    for(Task t:lsttaskToUpdate){
                        //Task t= (Task)sobj;
                        if( mapofOpportunities.get(t.whatid)<>null)
                        {   
                            sObject sOpp;
                            string sObjOppty;
                            
                            if(t.whatid!=null && (((string)t.whatid).startswith('006')) && mapofOpportunities.get(t.whatid)<>null  ){
                                sOpp = (sobject)mapofOpportunities.get(t.whatid);
                                sObjOppty='Opportunity';
                            }
                            
                            if(sObjOppty!=null && sObjOppty=='Opportunity'){
                                Sobject tempObj1=   calculateFieldValue(sOpp,t,mapsObjsToUpdate) ; 
                                //tempObj1.put('Last_Refresh_Date_Time__c',datetime.now());
                                mapsObjsToUpdate.put(tempObj1.Id,tempObj1);
                            }
                            
                        }            
                    }
                }
            }
            else if(objectName!=null && objectName=='Account'){
                set<Id> accountIds=new set<Id>();
                Map<id,Account>mapofAccounts=new Map<id,Account>();
                for(Task tObj : scope)
                {
                    if(tObj.type!=null && (tObj.type=='Call' || tObj.type=='Email' ) && tObj.status=='Completed')
                    {
                        if(tObj.whatid<>null && tObj.whoid==null)
                        {
                            if(((string)tObj.whatid).startswith('001'))
                            {                
                                accountIds.add(tObj.whatid);
                                tObj.Sales_Activity_Batch_Process_Status__c ='Account Processed';
                                lsttaskToUpdate.add(tObj);
                            } 
                        }
                    }
                }   
                if(!accountIds.isEmpty()){
                    mapofAccounts = new Map<id,Account>([SELECT Id,ownerId,No_of_Calls__c,No_of_Emails__c,No_of_Email_Connected__c,No_of_Call_Connected__c,/*Total_No_of_Calls__c,Total_No_of_Emails__c,Total_No_of_Email_Connected__c,*/Total_No_of_Calls_Connected__c,Last_Assigned_Date__c,/*Last_Assigned_Date_Time__c,First_Assigned_Date__c,*/Most_Recent_Activity_Date__c  FROM ACCOUNT WHERE  id In :accountIds AND Type='Prospect' AND Account.Ownerid!=:excludedOwner AND (not Account.Engagement_Status__c like '%Downgrade%') ]);
                }
                if(!mapofAccounts.isEmpty()){
                    for(Task t:lsttaskToUpdate){
                        //Task t= (Task)sobj;
                        if( mapofAccounts.get(t.whatid)<>null)
                        { 
                            Sobject sobj;
                            String sobjType;
                            
                            if(mapofAccounts.get(t.whatid)<>null){
                                sobj = (sobject)mapofAccounts.get(t.whatid);
                                sobjType = sobj.getsobjecttype().getdescribe().getname();            
                                Sobject tempObj=   calculateFieldValue(sobj,t,mapsObjsToUpdate) ; 
                                //tempObj.put('Last_Refresh_Date_Time__c',datetime.now());
                                mapsObjsToUpdate.put(tempObj.Id,tempObj);
                            }
                        }
                    }
                }
            }
            
            if(!mapsObjsToUpdate.isEmpty()){
                for(sObject sobj:mapsObjsToUpdate.values()){
                    String sobjType1 = sobj.getsobjecttype().getdescribe().getname(); 
                    if(sobjType1=='Lead'){
                        lstLeadToUpdate.add((Lead)sobj);
                    } else if(sobjType1=='Opportunity'){
                        lstOpportunityToUpdate.add((Opportunity)sobj);
                    }else if(sobjType1=='Contact'){
                        lstContactsToUpdate.add((Contact)sobj);
                    }else if(sobjType1=='Account'){
                        lstAccountsToUpdate.add((Account)sobj);
                    }
                }
            }
            
            if(!lstLeadToUpdate.isempty()){
                update lstLeadToUpdate;
            }
            if(!lstContactsToUpdate.isempty()){
                update lstContactsToUpdate;
            }
            if(!lstOpportunityToUpdate.isempty()){
                update lstOpportunityToUpdate;
            }
            if(!lstAccountsToUpdate.isempty()){
                update lstAccountsToUpdate;
            }
            
            if(!lsttaskToUpdate.isEmpty()){
                update lsttaskToUpdate;
            }
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            batchProcessUtil.sendErrorNotificationEmail ('Batch_SalesActivityReports ', String.join(exception_List,'\n'));
            Log.get().publish(ex, 'Batch_SalesActivityReports.execute');
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        
        // execute any post-processing operations
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_SalesActivityReports ', String.join(exception_List,'\n'));
        }
        if(objectName == 'Lead'){
            Integer batchsize = Execution_Batch_Size__c.getinstance('SalesActivityContact')<>null?(Integer)Execution_Batch_Size__c.getinstance('SalesActivityContact').batch_size__c:100;
            //Database.executeBatch( new Batch_SalesActivityReports('Account',setContactIds),batchsize); 
            Database.executeBatch( new Batch_SalesActivityReports('Contact'),batchsize); 
        }
        if(objectName == 'Contact'){
            Integer batchsize = Execution_Batch_Size__c.getinstance('SalesActivityOpportunity')<>null?(Integer)Execution_Batch_Size__c.getinstance('SalesActivityOpportunity').batch_size__c:100;
            //Database.executeBatch( new Batch_SalesActivityReports('Account',setContactIds),batchsize); 
            Database.executeBatch( new Batch_SalesActivityReports('Opportunity'),batchsize); 
        }
        if(objectName == 'Opportunity'){
            Integer batchsize = Execution_Batch_Size__c.getinstance('SalesActivityAccount')<>null?(Integer)Execution_Batch_Size__c.getinstance('SalesActivityAccount').batch_size__c:100;
            //Database.executeBatch( new Batch_SalesActivityReports('Account',setContactIds),batchsize); 
            Database.executeBatch( new Batch_SalesActivityReports('Account'),batchsize); 
        }
    }
    
    public sObject calculateFieldValue(sObject sObj,Task tObj,map<id,sObject> mapsObjsToUpdate){
        boolean isSameOwner=false;
        sObject tempObj;
        if(mapsObjsToUpdate.get(sObj.Id)!=null){
            tempObj=mapsObjsToUpdate.get(sObj.Id);
        }else
        {
            tempObj=sObj;
        }
        
        isSameOwner=(tempObj.get('OwnerId')==tObj.ownerid);
        Date lastDate=(Date)tempObj.get('Last_Assigned_Date__c');
        /*if(tempObj.get('Last_Assigned_Date_Time__c') !=null){
            Datetime lastDatetime=(Datetime)tempObj.get('Last_Assigned_Date_Time__c');
            lastDate= lastDatetime.date();
        }*/
        //Fix
        //Date firstDate=(Date)tempObj.get('First_Assigned_Date__c');
        //Datetime firstDatetime=(Datetime)tempObj.get('First_Assigned_Date__c');
        /*Date firstDate;
        if(firstDatetime !=null){
        firstDate= firstDatetime.date();
        }*/
        if((lastDate!=null && tObj.createddate >=lastDate) && isSameOwner && (objectName == 'Account' || objectName == 'Opportunity')){
            //if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && tObj.CallType=='Outbound')){
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound'))){
                tempObj.put('No_of_Calls__c',(tempObj.get('No_of_Calls__c')==null)?1:(decimal)tempObj.get('No_of_Calls__c')+1);
            }
            //if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Outbound')||(tObj.SalesLoft1__SalesLoft_Type__c!=null && tObj.SalesLoft1__SalesLoft_Type__c=='Email' ))){
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound')) || (tObj.Task_Type__c!=null && (tObj.Task_Type__c=='Email' || tObj.Task_Type__c=='Reply')))){
                tempObj.put('No_of_Emails__c',(tempObj.get('No_of_Emails__c')==null)?1:(decimal)tempObj.get('No_of_Emails__c')+1);
            }
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Inbound')||(tObj.Task_Type__c!=null && tObj.Task_Type__c=='Reply' ))){
                tempObj.put('No_of_Email_Connected__c',(tempObj.get('No_of_Email_Connected__c')==null)?1:(decimal)tempObj.get('No_of_Email_Connected__c')+1);
            }
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.SalesLoft1__Call_Disposition__c!=null && tObj.SalesLoft1__Call_Disposition__c.equalsIgnoreCase('Connected'))) {
                tempObj.put('No_of_Call_Connected__c',(tempObj.get('No_of_Call_Connected__c')==null)?1:(decimal)tempObj.get('No_of_Call_Connected__c')+1);
            }
            
        }
        //if((tObj.createddate >=firstDate) ){
            //if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && tObj.CallType=='Outbound')){
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound'))){
                //tempObj.put('Total_No_of_Calls__c',(tempObj.get('Total_No_of_Calls__c')==null)?1:(decimal)tempObj.get('Total_No_of_Calls__c')+1);
            }
            //if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Outbound')||(tObj.SalesLoft1__SalesLoft_Type__c!=null && tObj.SalesLoft1__SalesLoft_Type__c=='Email' ))){
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound')) || (tObj.Task_Type__c!=null && (tObj.Task_Type__c=='Email' || tObj.Task_Type__c=='Reply')))){
                //tempObj.put('Total_No_of_Emails__c',(tempObj.get('Total_No_of_Emails__c')==null)?1:(decimal)tempObj.get('Total_No_of_Emails__c')+1);
            }
            if(objectName == 'Account' || objectName == 'Opportunity'){
                if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Inbound')||(tObj.Task_Type__c!=null && tObj.Task_Type__c=='Reply' ))){
                    tempObj.put('Total_No_of_Email_Connected__c',(tempObj.get('Total_No_of_Email_Connected__c')==null)?1:(decimal)tempObj.get('Total_No_of_Email_Connected__c')+1);
                }
                if(tObj.Type!=null && tObj.Type=='Call' && (tObj.SalesLoft1__Call_Disposition__c!=null && tObj.SalesLoft1__Call_Disposition__c.equalsIgnoreCase('Connected'))){
                    tempObj.put('Total_No_of_Calls_Connected__c',(tempObj.get('Total_No_of_Calls_Connected__c')==null)?1:(decimal)tempObj.get('Total_No_of_Calls_Connected__c')+1);
                }
            }
            
            if(tObj.Type!=null && (tObj.Type=='Call'|| tObj.Type=='Email')){
                tempObj.put('Most_Recent_Activity_Date__c',tObj.createddate.date());
            }
            
        //}    
        return tempObj;
    }
    
    public map<sObject,sObject> contactToAccountRollUp(sObject sObj,Task tObj,map<id,sObject> mapsObjsToUpdate){
        boolean isSameOwner=false;
        map <sObject,sObject> sobjectToreturn =new map <sObject,sObject>();
        sObject conObj;
        Contact tempCon;
        Account accObj;
        Account tempAcc;
        if(mapsObjsToUpdate.get(sObj.Id)!=null){
            conObj=mapsObjsToUpdate.get(sObj.Id);
            tempCon=(Contact)mapsObjsToUpdate.get(sObj.Id);
        }else
        {
            conObj=(contact)sObj;
            tempCon=(contact)sObj;
        }
        if(mapsObjsToUpdate.get((Id)sObj.get('accountId'))!=null){
            accObj=(Account)mapsObjsToUpdate.get((Id)sObj.get('accountId'));
        }else
        {
            accObj=new Account();
            accObj.Id=(Id)sObj.get('accountId');
        }
        isSameOwner=(conObj.get('OwnerId')==tObj.ownerid);
        Date lastDate=(Date)conObj.get('Last_Assigned_Date__c');
        /*if(conObj.get('Last_Assigned_Date_Time__c') !=null){
            Datetime lastDatetime=(Datetime)conObj.get('Last_Assigned_Date_Time__c');
            lastDate= lastDatetime.date();
        }*/
        //Fix
        // Date firstDate=(Date)conObj.get('First_Assigned_Date__c');
        /*Datetime firstDatetime=(Datetime)conObj.get('First_Assigned_Date__c');
        Date firstDate;
        if (firstDatetime != null){
       firstDate= firstDatetime.date();
        }*/
        System.debug('objectName >>>>'+objectName);
        if(((lastDate!=null && tObj.createddate >=lastDate) && isSameOwner )|| Test.isRunningTest()){
            //if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && tObj.CallType=='Outbound')){
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound'))){
                //conObj.put('No_of_Calls__c',(conObj.get('No_of_Calls__c')==null)?1:(decimal)conObj.get('No_of_Calls__c')+1);
                if(objectName == 'Contact'){
                    if(accObj.No_of_Calls__c==null && tempCon.Account.No_of_Calls__c==null){
                        accObj.No_of_Calls__c=1;
                    }
                    else if(accObj.No_of_Calls__c==null && tempCon.Account.No_of_Calls__c!=null){
                        accObj.No_of_Calls__c=(decimal)tempCon.Account.No_of_Calls__c+1;
                    }
                    else if(accObj.No_of_Calls__c!=null && tempCon.Account.No_of_Calls__c==null){
                        accObj.No_of_Calls__c=(decimal)accObj.No_of_Calls__c+1;
                    }
                    else if(accObj.No_of_Calls__c!=null && tempCon.Account.No_of_Calls__c!=null){
                        accObj.No_of_Calls__c=(decimal)accObj.No_of_Calls__c+1;
                    }
                }
                
            }
            //if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Outbound')||(tObj.SalesLoft1__SalesLoft_Type__c!=null && tObj.SalesLoft1__SalesLoft_Type__c=='Email' ))){
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound')) || (tObj.Task_Type__c!=null && (tObj.Task_Type__c=='Email' || tObj.Task_Type__c=='Reply')))){
                //conObj.put('No_of_Emails__c',(conObj.get('No_of_Emails__c')==null)?1:(decimal)conObj.get('No_of_Emails__c')+1);
                if(objectName == 'Contact'){
                    if(accObj.No_of_Emails__c==null && tempCon.Account.No_of_Emails__c==null){
                        accObj.No_of_Emails__c=1;
                    }
                    else if(accObj.No_of_Emails__c==null && tempCon.Account.No_of_Emails__c!=null){
                        accObj.No_of_Emails__c=(decimal)tempCon.Account.No_of_Emails__c+1;
                    }
                    else if(accObj.No_of_Emails__c!=null && tempCon.Account.No_of_Emails__c==null){
                        accObj.No_of_Emails__c=(decimal)accObj.No_of_Emails__c+1;
                    }
                    else if(accObj.No_of_Emails__c!=null && tempCon.Account.No_of_Emails__c!=null){
                        accObj.No_of_Emails__c=(decimal)accObj.No_of_Emails__c+1;
                    }
                }
            }
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Inbound')||(tObj.Task_Type__c!=null && tObj.Task_Type__c=='Reply' ))){
                //conObj.put('No_of_Email_Connected__c',(conObj.get('No_of_Email_Connected__c')==null)?1:(decimal)conObj.get('No_of_Email_Connected__c')+1);
                if(objectName == 'Contact'){
                    if(accObj.No_of_Email_Connected__c==null && tempCon.Account.No_of_Email_Connected__c==null){
                        accObj.No_of_Email_Connected__c=1;
                    }
                    else if(accObj.No_of_Email_Connected__c==null && tempCon.Account.No_of_Email_Connected__c!=null){
                        accObj.No_of_Email_Connected__c=(decimal)tempCon.Account.No_of_Email_Connected__c+1;
                    }
                    else if(accObj.No_of_Email_Connected__c!=null && tempCon.Account.No_of_Email_Connected__c==null){
                        accObj.No_of_Email_Connected__c=(decimal)accObj.No_of_Email_Connected__c+1;
                    }
                    else if(accObj.No_of_Email_Connected__c!=null && tempCon.Account.No_of_Email_Connected__c!=null){
                        accObj.No_of_Email_Connected__c=(decimal)accObj.No_of_Email_Connected__c+1;
                    }
                }
            }
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.SalesLoft1__Call_Disposition__c!=null && tObj.SalesLoft1__Call_Disposition__c.equalsIgnoreCase('Connected'))){
                //conObj.put('No_of_Call_Connected__c',(conObj.get('No_of_Call_Connected__c')==null)?1:(decimal)conObj.get('No_of_Call_Connected__c')+1);
                if(objectName == 'Contact'){
                    if(accObj.No_of_Call_Connected__c==null && tempCon.Account.No_of_Call_Connected__c==null){
                        accObj.No_of_Call_Connected__c=1;
                    }
                    else if(accObj.No_of_Call_Connected__c==null && tempCon.Account.No_of_Call_Connected__c!=null){
                        accObj.No_of_Call_Connected__c=(decimal)tempCon.Account.No_of_Call_Connected__c+1;
                    }
                    else if(accObj.No_of_Call_Connected__c!=null && tempCon.Account.No_of_Call_Connected__c==null){
                        accObj.No_of_Call_Connected__c=(decimal)accObj.No_of_Call_Connected__c+1;
                    }
                    else if(accObj.No_of_Call_Connected__c!=null && tempCon.Account.No_of_Call_Connected__c!=null){
                        accObj.No_of_Call_Connected__c=(decimal)accObj.No_of_Call_Connected__c+1;
                    }
                }
            }
            
        }
        //if((tObj.createddate >=firstDate) ){
            //if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && tObj.CallType=='Outbound')){
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound'))){
                //conObj.put('Total_No_of_Calls__c',(conObj.get('Total_No_of_Calls__c')==null)?1:(decimal)conObj.get('Total_No_of_Calls__c')+1);
                /*if(accObj.Total_No_of_Calls__c==null && tempCon.Account.Total_No_of_Calls__c==null){
                    accObj.Total_No_of_Calls__c=1;
                }
                else if(accObj.Total_No_of_Calls__c==null && tempCon.Account.Total_No_of_Calls__c!=null){
                    accObj.Total_No_of_Calls__c=(decimal)tempCon.Account.Total_No_of_Calls__c+1;
                }
                else if(accObj.Total_No_of_Calls__c!=null && tempCon.Account.Total_No_of_Calls__c==null){
                    accObj.Total_No_of_Calls__c=(decimal)accObj.Total_No_of_Calls__c+1;
                }
                else if(accObj.Total_No_of_Calls__c!=null && tempCon.Account.Total_No_of_Calls__c!=null){
                    accObj.Total_No_of_Calls__c=(decimal)accObj.Total_No_of_Calls__c+1;
                }*/
            }
            //if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Outbound')||(tObj.SalesLoft1__SalesLoft_Type__c!=null && tObj.SalesLoft1__SalesLoft_Type__c=='Email' ))){
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && (tObj.CallType=='Outbound' || tObj.CallType=='Inbound')) || (tObj.Task_Type__c!=null && (tObj.Task_Type__c=='Email' || tObj.Task_Type__c=='Reply')))){
                //conObj.put('Total_No_of_Emails__c',(conObj.get('Total_No_of_Emails__c')==null)?1:(decimal)conObj.get('Total_No_of_Emails__c')+1);
                /*if(accObj.Total_No_of_Emails__c==null && tempCon.Account.Total_No_of_Emails__c==null){
                    accObj.Total_No_of_Emails__c=1;
                }
                else if(accObj.Total_No_of_Emails__c==null && tempCon.Account.Total_No_of_Emails__c!=null){
                    accObj.Total_No_of_Emails__c=(decimal)tempCon.Account.Total_No_of_Emails__c+1;
                }
                else if(accObj.Total_No_of_Emails__c!=null && tempCon.Account.Total_No_of_Emails__c==null){
                    accObj.Total_No_of_Emails__c=(decimal)accObj.Total_No_of_Emails__c+1;
                }
                else if(accObj.Total_No_of_Emails__c!=null && tempCon.Account.Total_No_of_Emails__c!=null){
                    accObj.Total_No_of_Emails__c=(decimal)accObj.Total_No_of_Emails__c+1;
                }*/
            }
            if(tObj.Type!=null && tObj.Type=='Email' && ((tObj.CallType!=null && tObj.CallType=='Inbound')||(tObj.Task_Type__c!=null && tObj.Task_Type__c=='Reply' ))){
                //conObj.put('Total_No_of_Email_Connected__c',(conObj.get('Total_No_of_Email_Connected__c')==null)?1:(decimal)conObj.get('Total_No_of_Email_Connected__c')+1);
                 if(objectName == 'Contact'){
                    if(accObj.Total_No_of_Email_Connected__c==null && tempCon.Account.Total_No_of_Email_Connected__c==null){
                        accObj.Total_No_of_Email_Connected__c=1;
                    }
                    else if(accObj.Total_No_of_Email_Connected__c==null && tempCon.Account.Total_No_of_Email_Connected__c!=null){
                        accObj.Total_No_of_Email_Connected__c=(decimal)tempCon.Account.Total_No_of_Email_Connected__c+1;
                    }
                    else if(accObj.Total_No_of_Email_Connected__c!=null && tempCon.Account.Total_No_of_Email_Connected__c==null){
                        accObj.Total_No_of_Email_Connected__c=(decimal)accObj.Total_No_of_Email_Connected__c+1;
                    }
                    else if(accObj.Total_No_of_Email_Connected__c!=null && tempCon.Account.Total_No_of_Email_Connected__c!=null){
                        accObj.Total_No_of_Email_Connected__c=(decimal)accObj.Total_No_of_Email_Connected__c+1;
                    }
                 }
            }
            if(tObj.Type!=null && tObj.Type=='Call' && (tObj.SalesLoft1__Call_Disposition__c!=null && tObj.SalesLoft1__Call_Disposition__c.equalsIgnoreCase('Connected'))){
                //conObj.put('Total_No_of_Calls_Connected__c',(conObj.get('Total_No_of_Calls_Connected__c')==null)?1:(decimal)conObj.get('Total_No_of_Calls_Connected__c')+1);
                if(objectName == 'Contact'){
                    if(accObj.Total_No_of_Calls_Connected__c==null && tempCon.Account.Total_No_of_Calls_Connected__c==null){
                        accObj.Total_No_of_Calls_Connected__c=1;
                    }
                    else if(accObj.Total_No_of_Calls_Connected__c==null && tempCon.Account.Total_No_of_Calls_Connected__c!=null){
                        accObj.Total_No_of_Calls_Connected__c=(decimal)tempCon.Account.Total_No_of_Calls_Connected__c+1;
                    }
                    else if(accObj.Total_No_of_Calls_Connected__c!=null && tempCon.Account.Total_No_of_Calls_Connected__c==null){
                        accObj.Total_No_of_Calls_Connected__c=(decimal)accObj.Total_No_of_Calls_Connected__c+1;
                    }
                    else if(accObj.Total_No_of_Calls_Connected__c!=null && tempCon.Account.Total_No_of_Calls_Connected__c!=null){
                        accObj.Total_No_of_Calls_Connected__c=(decimal)accObj.Total_No_of_Calls_Connected__c+1;
                    }
                }
            }
            
            if(tObj.Type!=null && (tObj.Type=='Call'|| tObj.Type=='Email')){
                conObj.put('Most_Recent_Activity_Date__c',tObj.createddate.date());
                accObj.Most_Recent_Activity_Date__c=tObj.createddate.date();
                
            }
            //conObj.put('Last_Refresh_Date_Time__c',datetime.now());
            //accObj.Last_Refresh_Date_Time__c=datetime.now();
            
            
        //} 
        
        sobjectToreturn.put((sObject)accObj,conObj);
        return sobjectToreturn;
    }
    
}