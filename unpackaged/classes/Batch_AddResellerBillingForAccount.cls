/*
@Name: Ritesh
@Change:New
@User Stroy : BIRDEYE-106339  
@Created Date:- 12/12/2022
@Description :Batch for creating reseller Billing records for account with no/active reseller records.
*/
global class Batch_AddResellerBillingForAccount implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.Stateful{
    public String query {get;set;}
    global List<String> exception_List = new List<String>();

    public void initQueryTask(){   
        query='SELECT id,Accountnumber,(SELECT id, Active__c, Account__c from Reseller_Billings__r where Active__c = true) FROM Account WHERE ';
        query= BatchProcessUtil.initQuery(query,'RBAccount','Query');//RBAccountQueryFilterLogic    
        System.debug('Inside initQueryTask Final->' + query);                  
    }
    global Batch_AddResellerBillingForAccount(){
       initQueryTask(); 
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        try{
            if(scope != NULL && scope.size() > 0){
                System.debug('--scope--' + scope.size());
                Set<Id> setAccoutId = new Set<Id>();
                Set<Id> setOfRecordsTrue = new Set<Id>();
                for(Account acc : scope){
                    if(acc.Reseller_Billings__r.size()== 0){
                        setAccoutId.add(acc.id);
                    }
                    /*else{
                        if(acc.Reseller_Billings__r.size() > 0){
                         for(Reseller_Billing__c rec : acc.Reseller_Billings__r){
                            if(rec.Active__c){
                                setOfRecordsTrue.add(rec.Account__c);
                                System.debug('rec.id ' + rec.id);
                                }else if(!rec.Active__c){
                                setAccoutId.add(rec.Account__c);
                                System.debug('rec.id ' + rec.id);
                                }
                            }
                        }
                    }*/
                }
                /*for(Id recIdAcc : setOfRecordsTrue){
                    if(setAccoutId.contains(recIdAcc)) setAccoutId.remove(recIdAcc);
                }*/
                System.debug('setAccoutId ' + setAccoutId.size());
                API_Config__c apiConfig = API_Config__c.getInstance('GetResellerBillingAPI');
                System.debug(':: apiConfig :: '+apiConfig );
                if(setAccoutId.size() > 0){
                    for(Account getAcc : [SELECT id, AccountNumber from Account where Id IN: setAccoutId]){
                        String endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
                        Http http = new Http();

                        /*HttpRequest request = new HttpRequest();
                        System.debug(':: getAcc.AccountNumber :: '+getAcc.AccountNumber);
                        endPointUrl=endPointUrl.replace('{account_number}',getAcc.AccountNumber);
                        System.debug(':: endPointUrl :: '+endPointUrl);
                        request.setEndpoint(endPointUrl);
                        request.setTimeout(120000);
                        request.setMethod('PUT');
                        request.setHeader('Content-Type','application/json');
                        request.setHeader('Accept','application/json'); */
                        endPointUrl=endPointUrl.replace('{account_number}',getAcc.AccountNumber);
                        HttpRequest request = UtilityClass.createRequest('PUT', endPointUrl, getAcc.AccountNumber , 120000, null, null);
                        System.debug(':: request :: '+request);
                        HttpResponse response = http.send(request);
                        endPointUrl='';
                        System.debug('Response Code: '+response.getStatusCode() +'-->Response:'+ response.getbody());
                    }
                } 
            }
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_AddResellerBillingForAccount.execute');
        }
    }
    global void finish(Database.BatchableContext BC) { 
        if(!exception_List.isempty())BatchProcessUtil.sendErrorNotificationEmail('Batch_AddResellerBillingForAccount-->', String.join(exception_List,'\n'));
    }  
}