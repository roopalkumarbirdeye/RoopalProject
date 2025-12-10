/*
@Name:Sushant Singh
@Userstory:BIRDEYE-95536
@Created Date:- 28th Feb  2022
@Updated Date:- 12 Jan 2023
@Description :Batch class for updating all Accounts with SB2 group users as their CSM Rep
*/

global class Batch_updateCSMRepOnAccount implements Database.Batchable<sObject>,Database.Stateful 

{    
    public String query {get;set;}
    public Set<id> membersId = new Set<Id>();
    public static Date sixtyFirstDayFromToday = system.today().adddays(-61); 
    
    global Batch_updateCSMRepOnAccount ()
    {        
        initQueryCreate();        
    }
    
    public void initQueryCreate()
    { 
        query = 'select Id, CC_Rep__c,CC_Rep__r.Name, Customer_Segment__c,Birdeye_Entity__c,Account_Status__c,Onboard_Status__c,Original_Contract_Start_Date__c FROM Account WHERE ';
        query= batchProcessUtil.initQuery(query,'UpAccCsm','Query');
        system.debug('query inside initQueryCreate Final->'+query );
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Account> accListToUpdate) 
    {
       
        try
        {
            String CSMRepUSId = Master_Config__c.getInstance('CSM_SMB_US_User')?.fieldvalue__c;
            String CSMRepUKId = Master_Config__c.getInstance('CSM_SMB_UK_User')?.fieldvalue__c;
            String CSMRepAUId = Master_Config__c.getInstance('CSM_SMB_AU_User')?.fieldvalue__c;
            
            Map<Id, Account> accMapUpdate = new Map<Id, Account>();
            MAP<Id,Id> accMapIds = new MAP<Id,Id>();
            
            if (accListToUpdate!= null && accListToUpdate.size()>0 )
            {
                for (Account accToUpdate : accListToUpdate)
                {
                   String CSMRepId = accToUpdate.Birdeye_Entity__c == 'Birdeye US' ? CSMRepUSId : accToUpdate.Birdeye_Entity__c == 'Birdeye UK' ? CSMRepUKId : accToUpdate.Birdeye_Entity__c == 'Birdeye AU' ? CSMRepAUId : '';
                   system.debug(':::'+CSMRepId+' ::: '+ accToUpdate.Birdeye_Entity__c+'  ::: '+accToUpdate.Original_Contract_Start_Date__c);  
                    if(String.isNotBlank(CSMRepId) && accToUpdate.Original_Contract_Start_Date__c <> null){
                        accMapUpdate.put(accToUpdate.Id, new Account(CC_Rep__c = CSMRepId, Id=accToUpdate.Id)); 
                        /*if(accToUpdate.Original_Contract_Start_Date__c.daysBetween(system.today()) > 60 && (accToUpdate.CC_Rep__c == System.Label.Marketing_User || accToUpdate.CC_Rep__c == null)){                           
                           accMapUpdate.put(accToUpdate.Id, new Account(CC_Rep__c = CSMRepId, Id=accToUpdate.Id));                          
                        }else if(accToUpdate.CC_Rep__c == null ) {
                            accMapIds.put(accToUpdate.Id, Label.Account_CSM_5k_Group_Name);
                        }*/  
                    }
                }
            }
           /* AccountAssignmentAssistant assistant;
            Boolean isUpdateAssignments = false;
            if(accMapIds.size() > 0){
                assistant = new AccountAssignmentAssistant(accMapIds,accMapIds);
                Map<Id, Id> newMapAssignments = assistant.newOwnerAssignments();
                system.debug('newMapAssignments -' +newMapAssignments);
                LIST<Account> updateAccount = new LIST<Account>();
                if(newMapAssignments!=null)
                {
                    for(Id accId: accMapIds.keyset())
                    {
                        if(newMapAssignments.containsKey(accId) && !accMapUpdate.containskey(accId)){
                            isUpdateAssignments=true;
                            accMapUpdate.put(accId, new Account(CC_Rep__c = newMapAssignments.get(accId), Id=accId));
                        }
                    }
                } 
            }*/
            if(accMapUpdate <> null && accMapUpdate.size()>0)
            {
               // update accMapUpdate.values();
               Database.update(accMapUpdate.values(), false);                
               /* if(isUpdateAssignments){
                   update assistant.groupMembersToUpdate(); 
                }*/
                
            }  
        } 
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_updateCSMRepOnAccount.ExecuteMethod\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
             Log.get().publish(ex, 'Batch_updateCSMRepOnAccount.execute');
        } 
    }   
    
    global void finish(Database.BatchableContext BC) 
    {        
        system.debug('In the finish method, the Accounts have been updated successfully.');        
    }
    
}