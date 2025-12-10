/*
@Name:Om Shankar
@Userstory:
@Created Date:- 21-06-24
@Modified Date-18-07-24--Addd suport to delte LeanData__CC_Inserted_Object__c
@Description :One batch class for all deletion/archival related to Email Messages in Salesforce
*/

global class Batch_ArchiveEmailMessagesTasks implements Database.Batchable<sObject> 

{
    public String query {get;set;}
    public string objectType{get;set;}
    Integer batchSize = Integer.ValueOf(Label.Batch_Size_EmailMessage_Cleanup);
    
    public Batch_ArchiveEmailMessagesTasks(String objType)
    {
        
        this.objectType=objType;
        initQueryCreate();
        /*
        if (objType == 'EmailMessage')
        {
            initQueryCreate();
        }
        if (objType == 'Task')
        {
            initQueryCreate();
        }
        if (objType == 'CCIO')
        {
            initQueryCreate();
        }*/
    }

    public Batch_ArchiveEmailMessagesTasks(String objType, string inQuery)
    {
        
        this.objectType=objType;
        this.query=inQuery;
        system.debug('query inside Batch_ArchiveEmailMessagesTasks Final  -  ->'+query+'---'+ objectType);  
    }
    
    public void initQueryCreate()
    {   
        
        if (objectType == 'EmailMessage')
        {
             
            query='Select id,Subject,CreatedDate FROM EmailMessage where ';
            query= batchProcessUtil.initQuery(query,'AEMSG','Query');
            system.debug('query inside initQueryCreate Final for batchType - '+query );   
        }
        
        else if (objectType == 'Task')
        {
            query='Select Id,Subject,whoid,WhatId,ownerid from Task where ';
            query= batchProcessUtil.initQuery(query,'ATASK','Query');
            system.debug('query inside initQueryCreate Final for batchType -  ->'+query );    
        }
         else if (objectType == 'CCIO')
        {
            query='Select id,LeanData__Lead__c, LeanData__Contact__c, LeanData__Account__c,CreatedDate,LeanData__Opportunity__c,LeanData__Update_Status__c, LeanData__L2A_Routing_Status__c  FROM LeanData__CC_Inserted_Object__c  where ';
            //LeanData__Account__c<>null  and LeanData__Update_Status__c ='update' where ';
            query= batchProcessUtil.initQuery(query,'ARCCIO','Query');
            system.debug('query inside initQueryCreate Final for batchType -  ->'+query );    
        }
        
        
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<sobject> objectsToDelete) 
    {
        
        try
        {
               
            database.delete( objectsToDelete,false);
            
        } 
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_ArchiveEmailMessagesTasks.ExecuteMethod\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
        } 
    }   
    
    global void finish(Database.BatchableContext BC) 
    {
        
        batchProcessUtil.sendErrorNotificationEmail ('Batch_ArchiveEmailMessagesTasks.finish\n','Job Completed' ); 
        
    }
}