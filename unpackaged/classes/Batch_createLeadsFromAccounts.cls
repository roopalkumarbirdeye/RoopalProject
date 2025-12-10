global class Batch_createLeadsFromAccounts implements Database.Batchable<sObject>, Database.Stateful {
    
    public String query; 
    public String OpptySubQuery{get;set;}
    public String contactSubQuery{get;set;}
    global List<String> exception_List = new List<String>();
    public List<Lead> listLeads;
    
    global Batch_createLeadsFromAccounts(){
        initQuery();
    }
    
    public void initQuery(){ 
        
        OpptySubQuery='(Select id,Name from OPPORTUNITIES WHERE ';
        OpptySubQuery=batchProcessUtil.initQuery(OpptySubQuery,'LCOpp','SubQuery')+')';
        system.debug('query inside initQueryCreate->'+OpptySubQuery );
        string SubQueryContact=createContactQuery();
        system.debug(SubQueryContact);
        contactSubQuery ='( '+SubQueryContact+' FROM CONTACTS WHERE ';
        
        contactSubQuery = batchProcessUtil.initQuery(contactSubQuery,'LCCon','SubQuery')+')';
        system.debug('query inside initQueryCreate->'+contactSubQuery );  
        query='select id,Name,Account_Status__c,Industry,Segment__c,Customer_Segment__c,Engagement_Status__c,Created_from_Lead__c,Owner.UserRole.NAME, CreatedBy.UserRole.NAME, '+OpptySubQuery+' ,' +contactSubQuery + ' FROM ACCOUNT WHERE ' ;
        query= batchProcessUtil.initQuery(query,'LCAcc','Query');
        system.debug('query inside initQueryCreate Final->'+query );      
        
    }
    
    public string createContactQuery(){
        string qry='SELECT  Account.Created_from_Lead__c, ';
        for(Copy_Lead_Value_From_Contact__c copyFromLeadObj: Copy_Lead_Value_From_Contact__c.getall().values())
            {
                if(copyFromLeadObj.source_field__c!=null && copyFromLeadObj.name<>'Enabled')
                {   
                    qry=qry+ copyFromLeadObj.source_field__c+' ,' ;                         
         
                }
            }  
            qry=qry.removeEnd(',');
            system.debug(qry);
        return qry;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        System.debug('--scope--'+scope.size());
        Map<Id,Account> mapIdToAccount= new Map<Id,Account>();
        listLeads= new List<Lead>();
        Set<Id> convertedLeads= new Set<Id>();
        List<Contact> contactsToLeads=new List<contact>();
        List<Contact> lstContacsTobeUpdate=new List<Contact>();
        List<Lead> listOfLeads=new List<Lead>() ;
        try{ 
            
            for(Account objAccount :scope){
                
                
               if(objAccount.contacts.size()>0){
                    
                        for(Contact objContact:objAccount.contacts){
                            //if(objContact.Processed__c==false){
                            if(objContact.Account.Created_from_Lead__c==True){
                                convertedLeads.add(objContact.Id);
                                mapIdToAccount.put(objAccount.id,objAccount);
                            }
                            else if(objContact.Account.Created_from_Lead__c==False){
                                contactsToLeads.add(objContact);
                                mapIdToAccount.put(objAccount.id,objAccount);
                            }
                          //}
                        }
                }   
            }
                            
            if(convertedLeads.size()>0){
                List<Lead_Copy_Config__c> LstAllLcc = Lead_Copy_Config__c.getall().values();
                string leadQuery='SELECT Id,ConvertedContactId,ConvertedAccountId,Auto_Assignment__c, ';
                    for(Lead_Copy_Config__c copyFromLeadObj: LstAllLcc)
                    {
                        if(copyFromLeadObj.Source_Field__c!=null && copyFromLeadObj.Target_Field__c!=null )
                        {   
                            leadQuery=leadQuery+ copyFromLeadObj.Source_Field__c+' ,' ;                         
         
                        }
                    }  
                    leadQuery=leadQuery.removeEnd(',');
                    leadQuery=leadQuery+' FROM LEAD WHERE ConvertedContactId IN :convertedLeads AND leadsource=\'Outbound Lead\'';
                    system.debug(leadQuery);
                    
                
                    for(Lead ldObj:database.query(leadQuery) ){
                        Lead leadCopy=new lead();
                        for(Lead_Copy_Config__c lc : LstAllLcc )
                        {   
                            
                                                
                            system.debug(lc.name); 
                            if(lc.target_field__c!=null && lc.source_field__c!=null && lc.source_field__c!='OwnerId' ){                         
                                leadCopy.put(lc.target_field__c,ldObj.get(lc.source_field__c));
                            }
                            if(lc.source_field__c=='OwnerId' ){                         
                                leadCopy.put(lc.target_field__c,mapIdToAccount.get(ldObj.ConvertedAccountId).ownerId);
                            }
                            
                        } 
                        leadCopy.Lead_Campaign_KW__c='Account2LeadConversion_'+Datetime.now().format('MM/dd/yyyy','America/Los_Angeles');
                        //leadCopy.Auto_Assignment__c=true;
                        checkDuplicateLeads(leadCopy);
                    }
                    
                
            }   
            if(contactsToLeads.size()>0){           
                for(Contact objContact:contactsToLeads){            
                    if(Copy_Lead_Value_From_Contact__c.getinstance('Enabled').enabled__c){
                        List<Lead> lstCheckDuplicte=  new List<Lead>();
                        Lead leadObj=new Lead();
                        leadObj.leadsource='Outbound Lead';
                        //lead campaign
                                
                        if(mapIdToAccount.get(objContact.accountid)!=null && mapIdToAccount.get(objContact.accountid).createdBy.userRole.Name.contains('SDR')){
                            leadObj.Lead_Campaign__c='SDR_generated';
                        } 
                        else if(mapIdToAccount.get(objContact.accountid)!=null && mapIdToAccount.get(objContact.accountid).createdBy.userRole.Name.contains('Sales')){
                            leadObj.Lead_Campaign__c='AE_generated'; 
                        } 
                        else{ 
                            leadObj.Lead_Campaign__c='LDR_generated';
                        }
                        leadObj.Lead_Campaign_KW__c='Account2LeadConversion_'+Datetime.now().format('MM/dd/yyyy','America/Los_Angeles');
                        //leadObj.Auto_Assignment__c= true;
                        
                        for(Copy_Lead_Value_From_Contact__c copyFromLeadObj: Copy_Lead_Value_From_Contact__c.getall().values())
                        {
                                if(copyFromLeadObj.name<>'Enabled')
                                {   
                                    system.debug('Target Field on Lead:'+copyFromLeadObj.name+'--'+'Source Field:'+copyFromLeadObj.source_field__c);                 
                                        
                                    if(!copyFromLeadObj.source_field__c.contains('.')){
                                        leadObj.put(copyFromLeadObj.name,objContact.get(copyFromLeadObj.source_field__c)<>null ?objContact.get(copyFromLeadObj.source_field__c) :null );
                                    }
                                    else{
                                        List<String> splitList = copyFromLeadObj.source_field__c.split('\\.');
                                        String parentObj   = splitList[0];
                                        String parentField = splitList[1];
                                            
                                        leadObj.put(copyFromLeadObj.name,((objContact.getSObject(parentObj) <> null) && (objContact.getSObject(parentObj).get(parentField) <> null)) ? 
                                        objContact.getSObject(parentObj).get(parentField): null);
                                        
                                    }
                                }
                        }  
                                
                        checkDuplicateLeads(leadObj);
                    }
                }
            }
                    
                
            
            if(listLeads.size()>0){
                /*for(Lead ldObj:listLeads){
                    if(ldObj.Contact_Id1__c!=null){
                        Contact con=new Contact();
                        con.Id=ldObj.Contact_Id1__c;
                        con.Processed__c=true;
                        lstContacsTobeUpdate.add(con);
                    }
                    
                }*/
                Database.SaveResult[] srList = Database.insert(listLeads, false);
                for (Database.SaveResult sr : srList) {
                   if (!sr.isSuccess()) {                    
                      System.debug('Exception occurred for Lead. Lead ID: ' + sr.getId());
                      exception_List.add('Exception occurred for Lead. Lead ID: '+sr.getId()+'\n');
                    //  Log.get().add('Exception occurred for Lead. Lead ID: '+sr.getId()+'\n'+sr.getErrors(), 'Batch_createLeadsFromAccounts.execute', sr.getId());
                    }
    
                }
                if(lstContacsTobeUpdate.size()>0){
                    update lstContacsTobeUpdate;
                }
            }
         //   Log.get().publish();
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()+'\n'+ex.getLineNumber());
         //   Log.get().publish(ex, 'Batch_createLeadsFromAccounts.execute');
        }
    }
    @testvisible
    private void checkDuplicateLeads(Lead leadObj){
        List<Lead> lstTempLeads=new List<Lead> ();
        Set<Lead> setOfLeads=new Set<Lead>();
        if(leadObj!=null){
        lstTempLeads.add(leadObj);
        Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(lstTempLeads);
        system.debug('Datacloud.FindDuplicatesResult[]--->'+results );
        for (Datacloud.FindDuplicatesResult findDupeResult : results) {
            for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) {
                                        
                for (Datacloud.MatchResult matchResult : dupeResult.getMatchResults()) {
                                            
                    if(!(matchResult.getentitytype()=='Lead'))
                    {
                        system.debug('Going to add this lead for insertions');
                        if(!listLeads.contains(leadObj)){
                            listLeads.add(leadObj);
                        }
                    }
                                            
                    if(matchResult.getentitytype()=='Lead' && matchResult.matchRecords.size()==0)
                    {
                        system.debug('As no matching found for Lead');
                        if(!listLeads.contains(leadObj)){
                            listLeads.add(leadObj);
                        }
                    }
                                            
                }
            }
                                
        } 
        }
    }
    global void finish(Database.BatchableContext BC) {       
        
        if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_createLeadsFromAccounts ', String.join(exception_List,'\n'));
    }
}