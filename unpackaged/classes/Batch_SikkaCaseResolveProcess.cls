global class Batch_SikkaCaseResolveProcess implements Database.Batchable<sObject>, Database.Stateful {
    /**
        * Batch Process to resolve case.
        *
        * @author        : 
        * @created       : 14 Sept 18
        * @description   :  
    */
    
    global List<String> exception_List = new List<String>();

    global Database.QueryLocator start(Database.BatchableContext BC) {           
            
        String query = ' SELECT Id, Status, Integration_Detail__c, Integration_Detail__r.Account__c FROM Case WHERE Status != \'Resolved\' AND isClosed = False AND Integration_Detail__c != null AND Integration_Status__c = \'Active\' AND Integration_Detail__r.Account__c != null AND Integration_Detail__r.Integration_Type__c=\'3rd Patry - Sikka\'';
        Date checkDate;
        if(String.isNotBlank(Label.Case_Date_Range)){
            checkDate = Datetime.now().dategmt().addDays( - Integer.valueOf(Label.Case_Date_Range));
            query += ' AND DAY_ONLY(Integration_Detail__r.lastLoadDate__c) > :checkDate  AND DAY_ONLY(Integration_Detail__r.RefreshDate__c) > :checkDate ';
        }
        
        //System.debug( ' @@@@ >'+ query+checkDate  );
         
        return Database.getQueryLocator( query );
    
    }
    
    
    global void execute(Database.BatchableContext BC, List<Case> cases) {
    
        system.debug(' ## >'+cases.size());
        
        List<Account> accounts = new List<Account>();
        Set<Id> AccountIds = new Set<Id>();
        for(Case ca : cases){            
            ca.status = 'Resolved';
            ca.Comments = Label.Case_Resolve_Comment;
            AccountIds.add(ca.Integration_Detail__r.Account__c);
        }
        
        for(Id accountId : AccountIds){
            accounts.add( new Account (
                Id = accountId,
                Integration_Status__c = 'Working'
            ) );
        }
        
        try{
        
            Database.SaveResult[] SaveResultList = Database.update(cases,false);              
            collectErros(cases, SaveResultList );
            
            Database.SaveResult[] accountsSaveResultList = Database.update(accounts,false);  
            collectErros(accounts, accountsSaveResultList );
            Log.get().publish();

            
        }catch(Exception e){
            System.debug(e.getMessage());
            Log.get().publish(e, 'Batch_SikkaCaseResolveProcess.execute'); 
        }
        
    }
    
    
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug(' Call Email, '+  String.join(exception_List,'\n'));
        batchProcessUtil.sendErrorNotificationEmail ('CaseCloseBatchProcess Batch', String.join(exception_List,'\n'));
    }
    
    public void collectErros(List<sObject> records, Database.SaveResult[] saveResultList){
        for(integer i =0; i<records.size();i++){
            String msg = records.get(i).get('id') + '\n'+'Error: "';
            If(!saveResultList[i].isSuccess()){
                for(Database.Error err: saveResultList[i].getErrors()){  
                     msg += err.getmessage()+'"\n\n';
                } 
                exception_List.add(msg);
                Log.get().add(msg, 'Batch_SikkaCaseResolveProcess.collectErros', saveResultList[i].getId());
            }                
        } 
    }
    
    
}