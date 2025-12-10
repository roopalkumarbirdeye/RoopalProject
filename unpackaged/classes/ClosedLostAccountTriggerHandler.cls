global class ClosedLostAccountTriggerHandler implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.stateful {

    global final  Close_Recurly_Account__c config;
    global final string apiEndPoint;
    global List<String> exception_List = new List<String>();
    
    global ClosedLostAccountTriggerHandler(){
        config=Close_Recurly_Account__c.getInstance('closedlost');
        if(config!=null){
        apiEndPoint=config.Recurly_API_URL__c;
        system.debug('apiEndPoint--->'+apiEndPoint);
        }
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
    //    String query = 'select Id,recurly_v2__Code__c,recurly_v2__Status__c,Process_Flag__c,recurly_v2__Account__c from recurly_v2__Recurly_Account__c where recurly_v2__Status__c=\'Inactive\' and Process_Flag__c = false and Call_CloseLost_Case_API__c  = true and Close_Lost_API_Override__c <> true';
        String query = 'select Id,recurly_v2__Account__r.Id, recurly_v2__Account__r.ParentId, recurly_v2__Account__r.Parent.Billing_Type__c, recurly_v2__Account__r.Parent.Account_Status__c,  recurly_v2__Account__r.Billing_Type__c, recurly_v2__Account__r.Account_Status__c, recurly_v2__Code__c,recurly_v2__Status__c,Process_Flag__c,recurly_v2__Account__c, (SELECT Id, recurly_v2__Account__c, recurly_v2__Recurly_Account__c FROM recurly_v2__Recurly_Subscriptions__r where recurly_v2__Subscription_Status__c != \'Expired\' AND recurly_v2__Subscription_Status__c != \'Failed\') from recurly_v2__Recurly_Account__c where recurly_v2__Status__c=\'Inactive\' and Process_Flag__c = false and Call_CloseLost_Case_API__c  = true and Close_Lost_API_Override__c <> true and recurly_v2__Account__c!=null AND recurly_v2__Account__r.Account_Status__c=\'Active\'';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<recurly_v2__Recurly_Account__c> sObjs){
    
        List<task> taskToInsert=new List<task>();       
        Map<Id,recurly_v2__Recurly_Account__c> maprecAccountUpdate= new Map<Id,recurly_v2__Recurly_Account__c>();
        List<String> parentIds = new List<String>();
        Set<String> recurlyAccountsId = new Set<String>();
        Set<String> recurlyAccountsSFId = new Set<String>();
        Set<String> locationLevelParentIds = new Set<String>();

        Map<String, String> mapAccountToRecurlyAccount  = new Map<String, String>();
        List<String> accountIds = new List<String>();
        List<String> childAccIds = new List<String>();
        try{
            for(recurly_v2__Recurly_Account__c recAcc:sObjs){
                
                if(recAcc.recurly_v2__Account__r.ParentId != null){
                    accountIds.add(recAcc.recurly_v2__Account__r.ParentId);
                }
                accountIds.add(recAcc.recurly_v2__Account__r.Id);
            }
            Map<String, Account> accsWithRecurlyAccs = new Map<String, Account>([Select Id, (Select Id from recurly_v2__Recurly_Accounts__r), (Select Id from ChildAccounts) from Account where Id in : accountIds]);
            for(Account acc : accsWithRecurlyAccs.values()){
                if(acc.ChildAccounts.size() > 0){
                    for(Account ac : acc.ChildAccounts){
                        childAccIds.add(ac.Id);
                    }
                }
            }
            Map<String, Account> childAccsWithRecurlyAccs = new Map<String, Account>([Select Id, (Select Id from recurly_v2__Recurly_Accounts__r) from Account where Id in : childAccIds]);



        
            for(recurly_v2__Recurly_Account__c recAcc:sObjs){
                //if child, check related subs and check parent also
                if(recAcc.recurly_v2__Account__r.ParentId != null && 
                (accsWithRecurlyAccs.get(recAcc.recurly_v2__Account__r.ParentId).recurly_v2__Recurly_Accounts__r.size() == 0 || accsWithRecurlyAccs.get(recAcc.recurly_v2__Account__r.ParentId).recurly_v2__Recurly_Accounts__r.size() > 0 )) {
                //   (recAcc.recurly_v2__Account__r.Parent.Billing_Type__c == 'Location Level Billing' || recAcc.recurly_v2__Account__r.Parent.Billing_Type__c == 'Hybrid Level Billing')){
                    
                       
                        if(!(recAcc.recurly_v2__Recurly_Subscriptions__r != null 
                           && recAcc.recurly_v2__Recurly_Subscriptions__r.size() > 0)){
                            maprecAccountUpdate.put(recAcc.recurly_v2__Account__c,recAcc);
                       
                            recurlyAccountsId.add(recAcc.recurly_v2__Account__r.Id);
                            recurlyAccountsSFId.add(recAcc.Id);
                            
                            if(recAcc.recurly_v2__Account__r.Parent.Account_Status__c == 'Active'){
                            //    if(recAcc.recurly_v2__Account__r.Parent.Billing_Type__c == 'Hybrid Level Billing'){
                                if(accsWithRecurlyAccs.get(recAcc.recurly_v2__Account__r.ParentId).recurly_v2__Recurly_Accounts__r.size() > 0){
                                    parentIds.add(recAcc.recurly_v2__Account__r.ParentId);
                                }
                                else{
                                    //No recurly Account in parent
                                    locationLevelParentIds.add(recAcc.recurly_v2__Account__r.ParentId);
                                }
                                
                            }
                            
                    }
                }
                
                if(recAcc.recurly_v2__Account__r.ParentId == null){
                    boolean isHybrid = false;
                    if(accsWithRecurlyAccs.get(recAcc.recurly_v2__Account__r.Id).ChildAccounts.size() > 0){
                        for(Account childacc : accsWithRecurlyAccs.get(recAcc.recurly_v2__Account__r.Id).ChildAccounts){
                            if(childAccsWithRecurlyAccs.containsKey(childacc.Id) && childAccsWithRecurlyAccs.get(childacc.Id).recurly_v2__Recurly_Accounts__r.size() > 0){
                                isHybrid = true;
                            }
                        }

                    }
                    //if Hybrid check childs
                    if(isHybrid == true){
                        parentIds.add(recAcc.recurly_v2__Account__r.Id);

                    }

                    //if parent level or no hierarchy, only check subs
                    else{
                        if(!(recAcc.recurly_v2__Recurly_Subscriptions__r != null 
                            && recAcc.recurly_v2__Recurly_Subscriptions__r.size() > 0)){
                                maprecAccountUpdate.put(recAcc.recurly_v2__Account__c,recAcc);
                                
                                recurlyAccountsId.add(recAcc.recurly_v2__Account__r.Id);
                                recurlyAccountsSFId.add(recAcc.Id);
                       }

                    }
                    
                    

                }
            }
                //if parent, and parent level billing check related subs only
                
                
                //if parent and hybrid level billing, check childs
                
                
            /*    else{
                    if(!(recAcc.recurly_v2__Recurly_Subscriptions__r != null 
                       && recAcc.recurly_v2__Recurly_Subscriptions__r.size() > 0)){
                        maprecAccountUpdate.put(recAcc.recurly_v2__Account__c,recAcc);
                        recurlyAccountsId.add(recAcc.recurly_v2__Account__r.Id);
                           recurlyAccountsSFId.add(recAcc.Id);
                    }
                } */
                
            
        
            if(parentIds.size() > 0 || locationLevelParentIds.size() > 0){
                //Map parent to active recurly childs
                Map<String, Integer> mapParentSFIdtoRecurlyChild = new Map<String, Integer>();
                
                List<Account> childAccsNotInActive = new List<Account>();
                childAccsNotInActive = [Select Id, Name, Account_Status__c, ParentId, (Select Id, recurly_v2__Status__c from recurly_v2__Recurly_Accounts__r where recurly_v2__Status__c!='Inactive' AND id not in : recurlyAccountsSFId) from Account where Account_Status__c!= 'Inactive' And Id not in : recurlyAccountsId AND ParentId != null AND (ParentId in : parentIds OR ParentId in : locationLevelParentIds)];
                for(Account acc : childAccsNotInActive){
                    if(acc.recurly_v2__Recurly_Accounts__r != null && acc.recurly_v2__Recurly_Accounts__r.size() > 0){
                        if(mapParentSFIdtoRecurlyChild.containsKey(acc.ParentId)){
                            Integer noOfRecurlyChilds = mapParentSFIdtoRecurlyChild.get(acc.ParentId)+acc.recurly_v2__Recurly_Accounts__r.size();
                            mapParentSFIdtoRecurlyChild.put(acc.ParentId, noOfRecurlyChilds);
                        }
                        else{
                            mapParentSFIdtoRecurlyChild.put(acc.ParentId, acc.recurly_v2__Recurly_Accounts__r.size());
                        }
                        
                    }
                    
                }
                
                
                List<recurly_v2__Recurly_Account__c> parentRecAccount = [select Id,recurly_v2__Account__r.Id, recurly_v2__Account__r.ParentId, recurly_v2__Account__r.Billing_Type__c, recurly_v2__Code__c,recurly_v2__Status__c,Process_Flag__c,recurly_v2__Account__c, (SELECT Id, recurly_v2__Account__c, recurly_v2__Recurly_Account__c FROM recurly_v2__Recurly_Subscriptions__r where recurly_v2__Subscription_Status__c != 'Expired' AND recurly_v2__Subscription_Status__c != 'Failed') from recurly_v2__Recurly_Account__c where recurly_v2__Account__c In : parentIds];
                for(recurly_v2__Recurly_Account__c recAcc:parentRecAccount){
                
                    //check all subscription is expired of parent and all childs are inactive
                    if(!(recAcc.recurly_v2__Recurly_Subscriptions__r != null && recAcc.recurly_v2__Recurly_Subscriptions__r.size() > 0) 
                       && !mapParentSFIdtoRecurlyChild.containsKey(recAcc.recurly_v2__Account__c)){
                           //call close lost API for parent also  
                           maprecAccountUpdate.put(recAcc.recurly_v2__Account__c,recAcc);
                    }
                }

                locationLevelParentIds.removeAll(mapParentSFIdtoRecurlyChild.keySet());

            }
            
            System.debug('--maprecAccountUpdate--'+maprecAccountUpdate.keyset());
            System.debug('--locationLevelParentIds--'+locationLevelParentIds);
            
            List<Account> noActiveRecurlyAccsAndSub = new List<Account>();
            List<recurly_v2__Recurly_Account__c> updateRecurlyAccs = new List<recurly_v2__Recurly_Account__c>();
            List<Account> lstAccount = [select id,AccountNumber, (Select Id, recurly_v2__Status__c, recurly_v2__Account__c from recurly_v2__Recurly_Accounts__r ), (Select Id from recurly_v2__Recurly_Subscriptions__r where  recurly_v2__Subscription_Status__c != 'Expired' AND recurly_v2__Subscription_Status__c != 'Failed' LIMIT 1)  from Account where Id in :maprecAccountUpdate.keyset() OR Id in : locationLevelParentIds];
            
            for(Account acc : lstAccount){
            //    if(!(acc.recurly_v2__Recurly_Accounts__r != null && acc.recurly_v2__Recurly_Accounts__r.size() > 0) && !(acc.recurly_v2__Recurly_Subscriptions__r != null && acc.recurly_v2__Recurly_Subscriptions__r.size() > 0)){
                    
                    
                    boolean activeFound = false;
                    if(!(acc.recurly_v2__Recurly_Subscriptions__r != null && acc.recurly_v2__Recurly_Subscriptions__r.size() > 0)){
                        for(recurly_v2__Recurly_Account__c recurlyAcc : acc.recurly_v2__Recurly_Accounts__r){
                            if(recurlyAcc.recurly_v2__Status__c =='Active'){
                                activeFound = true;
                                break;
                            }
                            
                        }
                        if(!activeFound){
                            noActiveRecurlyAccsAndSub.add(acc);
                            if(acc.recurly_v2__Recurly_Accounts__r.size() > 0){
                                updateRecurlyAccs.addall(acc.recurly_v2__Recurly_Accounts__r);
                            }
                            
                        }
                    }
                
            //    }
                
            }
            
            if(noActiveRecurlyAccsAndSub != null && noActiveRecurlyAccsAndSub.size() > 0){
                for(Account objAccount : noActiveRecurlyAccsAndSub){
                    HttpRequest  objReq = new HttpRequest();
                    HttpResponse objRes = new HttpResponse();
                    String result='';
                    String requestBodyJson = '';
                    String ePoint=apiEndPoint.replace('AccountNumBatch',objAccount.AccountNumber);
                    system.debug('ePoint---->'+ePoint);
                    /*objReq.setEndPoint(ePoint);
                    system.debug('---setEndPoint----'+objReq.getEndPoint());
             //       objReq.setMethod('PUT');
                    objReq.setMethod('POST');
                    objReq.setHeader('Content-Type','application/json');
                    objReq.setHeader('Accept','application/json');
                    objReq.settimeout(30000);*/
                    
                    objReq = UtilityClass.createRequest('POST', ePoint, objAccount.AccountNumber, 30000, null, null);
                    
                    String response;
                    objRes = new Http().send(objReq);                 
                    
                    response = objRes.getBody();
                    System.debug('Request---' + objReq);
                    System.debug('Resp---' + response);
                    System.debug('Status Code---'+objRes.getStatusCode());
                    Task ta= new Task();
                    //ta.whatid=maprecAccountUpdate.get(objAccount.accountnumber).id;
                    if(maprecAccountUpdate.containsKey(objAccount.id)){
                        ta.whatid=maprecAccountUpdate.get(objAccount.id).id;
                    }
                    else{
                        ta.whatid=objAccount.Id;
                    }
                    ta.Subject='Closelost API call for AccountNumber :'+objAccount.AccountNumber;
                    ta.ActivityDate = Date.today();
                    ta.Status='Completed';
                    ta.Description=objRes.getStatus()+'\n\n Endpoint: \n'+objReq.getEndPoint()+'\n\n Request: \n'+objReq+' \n\n Response: \n '+response+'\n\n Status:'+'\n'+objRes.getStatusCode(); 
                    taskToInsert.add(ta);
                    
                    if(objRes.getStatusCode() == 200){
                        result = 'successfully sent'; 
                        //maprecAccountUpdate.get(objAccount.AccountNumber).Process_Flag__c=true;
                        if(maprecAccountUpdate.containsKey(objAccount.Id)){
                            maprecAccountUpdate.get(objAccount.Id).Process_Flag__c=true; 
                        }
                    }else{
                        /*
                        JSONParser parser = JSON.createParser(response);
                        while (parser.nextToken() != null) {
                            if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'message')) {
                                // Get the value.
                                parser.nextToken();
                                // Get the text value from message json.
                                result += parser.getText();
                                exception_List.add(result);
                            }
                        }
                        */
                        exception_List.add(response+'-'+objAccount.AccountNumber+'-'+objAccount.Id);
                    }
                    
                    Log.get().add('Request : '+objReq+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+response+'\n'+'Message : '+result, 'ClosedLostAccountTriggerHandler.execute', objAccount.Id);
                    System.debug('result---' + result);
                }
                                            
                                
            //        update maprecAccountUpdate.values();
                if(updateRecurlyAccs.size() > 0){
                    for(recurly_v2__Recurly_Account__c rec : updateRecurlyAccs){
                        if(maprecAccountUpdate.containskey(rec.recurly_v2__Account__c) && maprecAccountUpdate.get(rec.recurly_v2__Account__c).Process_Flag__c){
                            rec.Process_Flag__c = true;
                        }
                        
                    }
                    update updateRecurlyAccs;
                }
                    insert taskToInsert;               
                    
            } 
            Log.get().publish();
        } 
            catch(Exception ex){
                system.debug('Exception : '+ex);
                exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
                Log.get().publish(ex, 'ClosedLostAccountTriggerHandler.execute'); 
            }
        
    }  
    global void finish(Database.BatchableContext BC){
        //system.scheduleBatch(New ClosedLostAccountTriggerHandler(),'New Batch Job - ' + DateTime.now().getTime(),10);
        batchProcessUtil.sendErrorNotificationEmail ('ClosedLostAccountTriggerHandler Batch', String.join(exception_List,'\n'));
    }        
}