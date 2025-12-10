public class CopyValfromParent implements Queueable{
    private List<Account> accounts;
    private set<id> processedIds = new set<id>();
    private Map<Id,String> mapfldAccId;
    private List<String> fldNms;
    private string queryToExecute;
    private Set<Id> accIds;
    private Set<Id> parIds;
    private string queryflds;
    private Integer batchSize;
    private Integer copyValBatchSize;
    private Boolean isChildUpdate = false;
    List<String> exception_List = new List<String>();
    
    
    public CopyValfromParent(Set<Id> accIds, Set<Id> parIds,String queryflds,List<String> fldNms,Map<Id,String> mapfldAccId,set<id> procesIds) {
        if(procesIds!=null)
        {
            this.processedIds = procesIds;
        }
        system.debug('accounts--'+accounts+'mapfldAccId--->'+mapfldAccId+'fldNms---->'+fldNms+'accIds--->'+accIds+'parIds--->'+parIds);
        if(!accIds.isempty() || !parIds.isempty())
        {
            String query='';
            
            if(accIds.isempty())
            {
                query=' where parentid in : parIds';
            }
            else if(parIds.isempty())
            {
                query=' where id in: accIds';
            }
            else
            {
                query=' where ( id in: accIds OR parentid in: parIds ) ';
            }
            
            if(processedIds<>null && processedIds.size()>0)
            {
                query = query+' and id not in: processedIds';
            }
            
            system.debug(processedIds);
            
            copyValBatchSize= Execution_Batch_Size__c.getinstance('Copy Val Child Batch Size')<>null?(Integer)Execution_Batch_Size__c.getinstance('Copy Val Child Batch Size').batch_size__c:9999;
            this.batchSize=copyValBatchSize;
            queryToExecute='Select parentid,'+queryFlds+',(select id from ChildAccounts where parentid<>null LIMIT :batchSize) from account'+query+' LIMIT '+Label.Queueable_Batch_Size_SOQL +' FOR UPDATE';
            system.debug('Final Query :->'+queryToExecute);
            this.mapfldAccId=mapfldAccId;
            this.fldNms=fldNms;
            this.accIds=accIds;
            this.parIds=parIds;
            this.queryflds=queryflds;                 
        }
        
    }
    
    public CopyValfromParent(Set<Id> parIds,String queryflds,List<String> fldNms){
        if(!parIds.isEmpty() && parIds.size() > 0){ 
            this.parIds = parIds;
            this.queryflds = queryflds;
            this.fldNms = fldNms;
            this.isChildUpdate = true;
        }
    }
    
    public void execute(QueueableContext context) {        
        try{
            if(isChildUpdate){
                List<Account> childAccounts = new List<Account>();
                Map<Id, Account> parentAccMap = new Map<Id, Account>();
                if(String.isNotBlank(queryFlds)){
                    String childQuery  = 'SELECT Id, '+ queryFlds + ' FROM Account WHERE ParentId In : parIds';
                    String parentQuery  = 'SELECT Id, '+ queryFlds + ' FROM Account WHERE Id In : parIds';
                    childAccounts = Database.query(childQuery);
                    parentAccMap = new Map<Id, Account>((List<Account>)Database.query(parentQuery));
                }
                for(Account acc : childAccounts){
                    for(String fldNm: fldNms){
                        if(parentAccMap.containskey(acc.ParentId)){
                            acc.put(fldNm, parentAccMap.get(acc.ParentId)?.get(fldNm));
                        }
                    }
                }
                
                if(!childAccounts.isEmpty()){                        
                    Database.SaveResult[] srList = Database.update(childAccounts, false);
                }
                
            }/*else{
                
                if(queryToExecute!=null){
                    accounts=new list<Account>();
                    system.debug('Final Query :->'+queryToExecute);
                    accounts=Database.query(queryToExecute);                
                    system.debug('Final accounts-- '+accounts);
                }
                system.debug('accounts--'+accounts+'mapfldAccId--->'+mapfldAccId+'fldNms---->'+fldNms+'accIds--->'+accIds+'parIds--->'+parIds);
                for(account acc: accounts)
                {
                    List<string> flds;
                    
                    if(mapfldAccId.get(acc.parentid)<>null || mapfldAccId.get(acc.id)<>null)
                    {
                        if(mapfldAccId.get(acc.parentid)<>null)
                            flds = (mapfldAccId.get(acc.parentid)).contains(',')? new List<String>(mapfldAccId.get(acc.parentid).split(',')): new List<String>{mapfldAccId.get(acc.parentid)};   
                                else if(mapfldAccId.get(acc.id)<>null)
                                flds = (mapfldAccId.get(acc.id)).contains(',')? new List<String>(mapfldAccId.get(acc.id).split(',')): new List<String>{mapfldAccId.get(acc.id)};   
                                    
                                    for(String fldNm:flds)
                                {
                                    acc.put(fldNm,acc.parent.get(fldNm)); 
                                    
                                }                  
                        
                        for(account chldAcc : acc.ChildAccounts)
                        {
                            accIds.add(chldAcc.id);
                            mapfldAccId.put(chldAcc.id,mapfldAccId.get(acc.parentid));
                        }                  
                        
                    }
                    else
                    {            
                        for(String fldNm : fldNms)
                        {
                            system.debug(fldNm);           
                            acc.put(fldNm,acc.parent.get(fldNm));
                        }    
                    }
                    processedIds.add(acc.id);                
                    
                } 
                
                if(!accounts.isempty()){
                    
                    Database.SaveResult[] srList = Database.update(accounts, false);
                    List<Id> failedAccIds = new List<Id>();
                    // Iterate through each returned result
                    for (Database.SaveResult sr : srList)                
                    {
                        if (!sr.isSuccess()) {
                            system.debug('Database.SaveResult-->'+sr);
                            Id failedAccountId = sr.getId();
                            system.debug('failedAccountId-->'+failedAccountId); 
                            failedAccIds.add(failedAccountId);
                            if(processedIds.contains(failedAccountId))
                            {
                                processedIds.remove(failedAccountId);
                            }   
                        }
                    }
                    if(!failedAccIds.isEmpty()){
                        system.enqueuejob(new CopyValfromParent(accIds,parIds,queryflds,fldNms,mapfldAccId,processedIds)); 
                    }                             
                } 
            }*/
           
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            batchProcessUtil.sendErrorNotificationEmail ('Queueable:CopyValfromParent ', String.join(exception_List,'\n'));
            Log.get().publish(ex, 'CopyValfromParent.execute');
        }           
    }
}