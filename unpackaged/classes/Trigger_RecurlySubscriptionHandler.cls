public class Trigger_RecurlySubscriptionHandler
{
    public void updateExpiredatAccount(List<recurly_v2__Recurly_Subscription__c> triggerNew,Map<Id,recurly_v2__Recurly_Subscription__c> oldMap)
    {
        Map<Id,Account> mapAcc = new Map<Id,Account>();
        List<recurly_v2__Recurly_Subscription__c> lstRSub = new List<recurly_v2__Recurly_Subscription__c>();
        List<recurly_v2__Recurly_Account__c> lstObjRacc;
        Set<Id> setAccIds = new Set<Id>();
        //List<Account> lstAcctoUpdate = new List<Account>();
        Map<Id,Account> mapAcctoUpdate = new Map<Id,Account>();
        
        for(recurly_v2__Recurly_Subscription__c objRSub : triggerNew)
        {
            if(objRSub.recurly_v2__Expired_At__c<>null && objRSub.recurly_v2__Expired_At__c<>oldMap.get(objRSub.id).recurly_v2__Expired_At__c)
            {
                lstRSub.add(objRSub);
                setAccIds.add(objRsub.recurly_v2__Account__c);
            }
        }
        
        if(!lstRSub.isempty())
        {
            mapAcc = new Map<id,Account>([Select id,Subscription_Expiration_Date__c,(Select id,recurly_v2__Deleted_At__c  from  recurly_v2__Recurly_Accounts__r where recurly_v2__Deleted_At__c<>null) from Account where id in : setAccIds]);
            if(mapAcc.size()>0)
            {
                for(recurly_v2__Recurly_Subscription__c ObjRSub : lstRSub)
                {
                    Account acc = mapAcc.get(objRsub.recurly_v2__Account__c);
                    if(acc<>null && acc.recurly_v2__Recurly_Accounts__r.size()>0)
                    {
                        
                        if(mapAcctoUpdate.containskey(acc.id)){
                            acc = mapAcctoUpdate.get(acc.id);
                            Date expDt = (objRsub.recurly_v2__Expired_At__c).date();
                            
                            if(acc.Subscription_Expiration_Date__c == null){
                                acc.Subscription_Expiration_Date__c = expDt;
                                mapAcctoUpdate.get(acc.id).Subscription_Expiration_Date__c= acc.Subscription_Expiration_Date__c;
                                
                            }
                            else if(expDt>acc.Subscription_Expiration_Date__c){
                                acc.Subscription_Expiration_Date__c = expDt;
                                mapAcctoUpdate.get(acc.id).Subscription_Expiration_Date__c= acc.Subscription_Expiration_Date__c;
                            }
                            //lstAcctoUpdate.add(acc);
                        }
                        else {
                            
                            Date expDt = (objRsub.recurly_v2__Expired_At__c).date();
                            
                            if(acc.Subscription_Expiration_Date__c == null){
                                acc.Subscription_Expiration_Date__c = expDt;
                                mapAcctoUpdate.put(acc.id, acc);
                            }
                            else if(expDt>acc.Subscription_Expiration_Date__c){
                                acc.Subscription_Expiration_Date__c = expDt;
                                mapAcctoUpdate.put(acc.id, acc);
                            }
                            
                            
                        }
                    }
                }
                if(mapAcctoUpdate !=null && mapAcctoUpdate.values().size()>0)
                {
                    update mapAcctoUpdate.values();
                }
            }
        }
    }
    
    public void updateNextInvoiceOnAccount(List<recurly_v2__Recurly_Subscription__c> triggerNew,Map<Id,recurly_v2__Recurly_Subscription__c> oldMap,String triggerEvent)
    {
        //system.debug('Inside the updateNextInvoiceOnAccount method.');
        Map<Id,Account> mapAcc = new Map<Id,Account>();
        List<recurly_v2__Recurly_Subscription__c> lstRSub = new List<recurly_v2__Recurly_Subscription__c>();
        Set<Id> setAccIds = new Set<Id>();
        //List<Account> lstAcctoUpdate = new List<Account>();
        Map<Id,Account> mapAcctoUpdate = new Map<Id,Account>();
        
        
        try
        {
            for(recurly_v2__Recurly_Subscription__c objRSub : triggerNew)
            {
                if (triggerEvent=='afterInsert')
                {
                    //system.debug('Inside the trigger event - afterInsert');
                    if(objRSub.recurly_v2__Current_Period_Ends_At__c!=null)
                    {
                        lstRSub.add(objRSub);
                        setAccIds.add(objRsub.recurly_v2__Account__c);
                    }
                    
                }
                
                if (triggerEvent=='afterUpdate')
                {
                    if(objRSub.recurly_v2__Current_Period_Ends_At__c!=null && objRSub.recurly_v2__Account__c !=null && ((objRSub.recurly_v2__Account__c !=oldMap.get(objRSub.id).recurly_v2__Account__c) || (objRSub.recurly_v2__Current_Period_Ends_At__c !=oldMap.get(objRSub.id).recurly_v2__Current_Period_Ends_At__c)))
                    {
                        //system.debug('Inside the trigger event - afterUpdate');
                        lstRSub.add(objRSub);
                        setAccIds.add(objRsub.recurly_v2__Account__c);
                    }
                    
                }
            }
            
            if(!lstRSub.isempty() && setAccIds.size()>0)
            {
                mapAcc = new Map<id,Account>([Select id,Next_Invoice_On__c,AccountNumber from Account where id in : setAccIds]);
                
                if(mapAcc.size()>0)
                {
                    for(recurly_v2__Recurly_Subscription__c ObjRSub : lstRSub)
                    {
                        Account acc = mapAcc.get(objRsub.recurly_v2__Account__c);
                        if(acc<>null)
                        {  
                            if(mapAcctoUpdate.containsKey(acc.id)){
                                //system.debug('Recurly subscription record created - ' + objRSub);
                                Account accToUpdate = new Account ();
                                acc.Id = objRsub.recurly_v2__Account__c;
                                String dtPDT =objRsub.recurly_v2__Current_Period_Ends_At__c.format('yyyy-MM-dd','America/Los_Angeles');
                                //acc.Next_Invoice_On__c = Date.valueOf(dtPDT);
                                acc.Next_Invoice_On__c = objRsub.recurly_v2__Current_Period_Ends_At__c;
                                mapAcctoUpdate.put(acc.id,acc);
                                mapAcctoUpdate.get(acc.id).Next_Invoice_On__c= acc.Next_Invoice_On__c;
                                
                            }
                            else{
                                Account accToUpdate = new Account ();
                                acc.Id = objRsub.recurly_v2__Account__c;
                                String dtPDT =objRsub.recurly_v2__Current_Period_Ends_At__c.format('yyyy-MM-dd','America/Los_Angeles');
                                //acc.Next_Invoice_On__c = Date.valueOf(dtPDT);
                                acc.Next_Invoice_On__c = objRsub.recurly_v2__Current_Period_Ends_At__c;
                                mapAcctoUpdate.put(acc.id,acc);
                            }
                        }
                    }
                    if(mapAcctoUpdate !=null && mapAcctoUpdate.values().size()>0)
                    {
                        update mapAcctoUpdate.values();
                    }
                }
            }
        }
        
        catch (Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail('Trigger_RecurlySubscriptionHandler.updateNextInvoiceOnAccount', ex.getmessage());
            Log.get().add(ex, 'Trigger_RecurlySubscriptionHandler.updateNextInvoiceOnAccount');
        }
    }
    
    
     /* BIRD-19343 & BIRD-15643 */
    /* 
    public static void updateContractDateOnAccount(List<recurly_v2__Recurly_Subscription__c> triggerNew,Map<Id,recurly_v2__Recurly_Subscription__c> oldMap){
        SET<Id> accountIds = new SET<Id>();
        Map<Id,Account> accountIdToAutoRenew = new Map<Id,Account>();
        Map<Id,Account> mapAccountUpdate = new Map<Id,Account>();
        Map<String,String> BEentityToTimezone = new Map<String,String>();
        List<Account> accountsToUpdate = new List<Account>();
        Set<Id> addedAccountIds = new Set<Id>();
        String timezone;
        try{
            for(recurly_v2__Recurly_Subscription__c eachSubscription : triggerNew){
                accountIds.add(eachSubscription.recurly_v2__Account__c);            
            }
            for(Account eachAccount : [SELECT id,Auto_Renew__c, Birdeye_Entity__c,Currency_Name__c FROM Account WHERE ID IN : accountIds ]){
                accountIdToAutoRenew.put(eachAccount.Id, eachAccount);
            }
            for(BirdeyeEntityToLocationId__mdt eachBEentity : [SELECT MasterLabel,BideyeEntity__c,Timezone__c FROM BirdeyeEntityToLocationId__mdt]){
                BEentityToTimezone.put(eachBEentity.BideyeEntity__c, eachBEentity.Timezone__c);
            }
            
            
            for(recurly_v2__Recurly_Subscription__c eachSubscription : triggerNew){             
                if( ( (oldMap == null || 
                     
                      ( oldMap != null && 
                          ( ( eachSubscription.recurly_v2__Account__c != null && 
                              accountIdToAutoRenew.containsKey(eachSubscription.recurly_v2__Account__c) ) &&  
                              ( (eachSubscription.recurly_v2__Plan_Name__c != oldMap.get(eachSubscription.Id).recurly_v2__Plan_Name__c && accountIdToAutoRenew.get(eachSubscription.recurly_v2__Account__c).Billing_Type__c == 'Parent Level Billing' ) || 
                                oldMap.get(eachSubscription.Id).recurly_v2__Subscription_Status__c == 'Future' 
                              )
                          ) 
                      )
                     ) && eachSubscription.recurly_v2__Subscription_Status__c == 'Active' ) || test.isRunningTest()  ){
                        
                        System.debug('In For --> ');
                        if(addedAccountIds != null && addedAccountIds.contains(eachSubscription.recurly_v2__Account__c))continue;
                        addedAccountIds.add(eachSubscription.recurly_v2__Account__c);
                        Account eachAccount = new Account();
                        /*
                        timezone = eachSubscription.recurly_v2__Account__c != null && 
                                   accountIdToAutoRenew.containsKey(eachSubscription.recurly_v2__Account__c) && 
                                   BEentityToTimezone.containsKey(accountIdToAutoRenew.get(eachSubscription.recurly_v2__Account__c).Birdeye_Entity__c) ?  
                                   
                                   BEentityToTimezone.get(accountIdToAutoRenew.get(eachSubscription.recurly_v2__Account__c).Birdeye_Entity__c) : 'GMT';
                                   
                        if(timezone == 'GMT'){
                            eachAccount = new Account(Id = eachSubscription.recurly_v2__Account__c,
                                Current_Contract_Start_Date__c = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Started_At__c),
                                Current_Contract_End_Date__c = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Ends_At__c),
                                Subscription_Plan__c = eachSubscription.recurly_v2__Plan_Name__c
                            ); 
                            
                        }else{
                            eachAccount = new Account( Id = eachSubscription.recurly_v2__Account__c,
                                Current_Contract_Start_Date__c = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Started_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)),
                                Current_Contract_End_Date__c = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)),
                                Subscription_Plan__c = eachSubscription.recurly_v2__Plan_Name__c
                            );                            
                        }                        
                        if(accountIdToAutoRenew.get(eachSubscription.recurly_v2__Account__c).Auto_Renew__c != eachSubscription.recurly_v2__Auto_Renew__c){
                            eachAccount.Auto_Renew__c = eachSubscription.recurly_v2__Auto_Renew__c;                                
                        }
                        */
                        /*
                        System.debug('eachSubscription.recurly_v2__Plan_Name__ce --> '+eachSubscription.recurly_v2__Plan_Name__c);
                        if(eachSubscription.recurly_v2__Plan_Name__c != null){
                            eachAccount.Subscription_Plan__c = eachSubscription.recurly_v2__Plan_Name__c;
                            eachAccount.Id = eachSubscription.recurly_v2__Account__c;
                            mapAccountUpdate.put(eachSubscription.recurly_v2__Account__c,eachAccount);
                        }
                        
                }
                
                if(eachSubscription.recurly_v2__Account__c != null && accountIdToAutoRenew.containsKey(eachSubscription.recurly_v2__Account__c) 
                   && eachSubscription.recurly_v2__Subscription_Currency__c!= accountIdToAutoRenew.get(eachSubscription.recurly_v2__Account__c).Currency_Name__c && eachSubscription.recurly_v2__Subscription_Status__c == 'Active'){
                       if(mapAccountUpdate!=null && mapAccountUpdate.containsKey(eachSubscription.recurly_v2__Account__c)){
                           mapAccountUpdate.get(eachSubscription.recurly_v2__Account__c).Currency_Name__c = eachSubscription.recurly_v2__Subscription_Currency__c;
                       }else{
                             mapAccountUpdate.put(eachSubscription.recurly_v2__Account__c,
                                                  new Account(Id = eachSubscription.recurly_v2__Account__c,
                                                              Currency_Name__c = eachSubscription.recurly_v2__Subscription_Currency__c));
                                
                       }
                }
            }
            System.debug('mapAccountUpdate --> '+mapAccountUpdate.values());
            if(mapAccountUpdate.keySet().size()>0){
                Database.update(mapAccountUpdate.values(), false);
            }        
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Trigger_RecurlySubscriptionHandler.updateContractDateOnAccount method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_RecurlySubscriptionHandler.updateContractDateOnAccount');
            System.debug('Message --> '+ex.getMessage() + ' Stack_trace --> '+ex.getStackTraceString());
        }    
    }     
    */   
    
    public static void updateContractDateOnAccount(List<recurly_v2__Recurly_Subscription__c> triggerNew,Map<Id,recurly_v2__Recurly_Subscription__c> oldMap){
        
        List<Id> accountIds = new List<Id>();
        Map<Id,Account> accountIdToAccount = new Map<Id,Account>(); //Only child Accounts
        Map<Id,Account> allAccountIdToAccount = new Map<Id,Account>(); //All Accounts Accounts
        Map<Id,Account> mapAccountUpdate = new Map<Id,Account>();        
        List<Account> accountsToUpdate = new List<Account>();        
        Map<id,List<Id>> parentIdToAccIds = new Map<Id,List<Id>>();
        Set<Id> parentIds = new Set<Id>();
        Map<String,String> BEentityToTimezone = new Map<String,String>();
        Map<Id,recurly_v2__Recurly_Subscription__c> accountIdToSubscription = new Map<Id,recurly_v2__Recurly_Subscription__c>();
        List<Date> contractStartDate = new List<Date>();
        List<Date> contractEndDate = new List<Date>();
        Map<Date,String> latestDateToSubscriptionPlan;
        List<Id> accIds;
        String timezone;
        Date startDate;
        Date endDate;
        
        List<String> allAccountIds = new List<String>();

        try{
            for(BirdeyeEntityToLocationId__mdt eachBEentity : [SELECT MasterLabel,BideyeEntity__c,Timezone__c FROM BirdeyeEntityToLocationId__mdt]){
                BEentityToTimezone.put(eachBEentity.BideyeEntity__c, eachBEentity.Timezone__c);
            }
            for(recurly_v2__Recurly_Subscription__c eachSubscription : triggerNew){
                if(eachSubscription.recurly_v2__Account__c != null){
                    accountIds.add(eachSubscription.recurly_v2__Account__c); 
                    allAccountIds.add(eachSubscription.recurly_v2__Account__c);
                }
                                        
            }
            if(accountIds.size () > 0){
                for(Account eachAccount : [SELECT id,Auto_Renew__c, Birdeye_Entity__c,Billing_Type__c,parentId,Parent.Billing_Type__c,Currency_Name__c  FROM Account WHERE ID IN : accountIds ]){
                    if(eachAccount.ParentId != null){
                        parentIds.add(eachAccount.ParentId); 
                        allAccountIds.add(eachAccount.ParentId);
                    }
            	}
            }
            
            if(allAccountIds.size () > 0){
                for(Account eachAccount : [SELECT id,Auto_Renew__c, Birdeye_Entity__c,Billing_Type__c,parentId,Parent.Billing_Type__c,Currency_Name__c  FROM Account WHERE parentId IN : allAccountIds OR ID IN : allAccountIds]){                
                    if(eachAccount.parentId != null){
                        if(parentIdToAccIds.containsKey(eachAccount.parentId)){
                            accIds = parentIdToAccIds.get(eachAccount.parentId);
                            accIds.add(eachAccount.Id);
                            parentIdToAccIds.put(eachAccount.parentId,accIds);
                        }else{
                            parentIdToAccIds.put(eachAccount.parentId,new List<Id>{eachAccount.Id});
                        }
                    }               
                    accountIdToAccount.put(eachAccount.Id, eachAccount);                                
                }
                for(recurly_v2__Recurly_Subscription__c eachSub : [SELECT id,recurly_v2__Account__r.ParentId,recurly_v2__Current_Term_Started_At__c,recurly_v2__Current_Term_Ends_At__c,recurly_v2__Plan_Name__c FROM recurly_v2__Recurly_Subscription__c where (recurly_v2__Account__c IN :parentIdToAccIds.keyset() OR recurly_v2__Account__c IN :accountIdToAccount.keySet()) 
                                                                   AND (recurly_v2__Subscription_Status__c = 'Active' OR recurly_v2__Subscription_Status__c = 'Canceled') ]){            
                    accountIdToSubscription.put(eachSub.recurly_v2__Account__c,eachSub);                
                }
                String parentId;
                Set<Id> addedAccountIds = new Set<Id>();
                
                for(recurly_v2__Recurly_Subscription__c eachSubscription : triggerNew){  
    				
                    if( ( (oldMap == null || 
                           eachSubscription.recurly_v2__Current_Term_Started_At__c  != oldMap.get(eachSubscription.Id).recurly_v2__Current_Term_Started_At__c ||
                           eachSubscription.recurly_v2__Current_Term_Ends_At__c != oldMap.get(eachSubscription.Id).recurly_v2__Current_Term_Ends_At__c || 
                           eachSubscription.recurly_v2__Subscription_Currency__c != oldMap.get(eachSubscription.Id).recurly_v2__Subscription_Currency__c ||
                          eachSubscription.recurly_v2__Account__c != oldMap.get(eachSubscription.Id).recurly_v2__Account__c) && eachSubscription.recurly_v2__Account__c != null &&
                           eachSubscription.recurly_v2__Subscription_Status__c == 'Active' || eachSubscription.recurly_v2__Subscription_Status__c == 'Canceled') || test.isRunningTest() ){
                                            
                               if((addedAccountIds != null && addedAccountIds.contains(eachSubscription.recurly_v2__Account__c)))continue;
                                                                  addedAccountIds.add(eachSubscription.recurly_v2__Account__c);
                               
                               if(accountIdToAccount.containsKey(eachSubscription.recurly_v2__Account__c) || test.isRunningTest() ){
                                   
                                   
                                timezone =  eachSubscription.recurly_v2__Account__c != null && 
                                            accountIdToAccount.containsKey(eachSubscription.recurly_v2__Account__c) && 
                                            BEentityToTimezone.containsKey(accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Birdeye_Entity__c) ?                                     
                                            BEentityToTimezone.get(accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Birdeye_Entity__c) : 'GMT';
    								
                                startDate = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Started_At__c.format('yyyy-MM-dd HH:mm:ss', timezone));
                                endDate = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone));
                                if((accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Billing_Type__c == 'Parent Level Billing' ||
                                      accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Billing_Type__c == null) &&
                                      accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).ParentId == null   
                                     ){                                   
                                       mapAccountUpdate.put(eachSubscription.recurly_v2__Account__c, 
                                                            new Account(id = eachSubscription.recurly_v2__Account__c,
                                                                        Subscription_Plan__c=eachSubscription.recurly_v2__Plan_Name__c,
                                                                        Auto_Renew__c = eachSubscription.recurly_v2__Auto_Renew__c,
                                                                        Current_Contract_Start_Date__c = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Started_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)),
                                                                        Current_Contract_End_Date__c = Date.valueOf(eachSubscription.recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)) 
                                                                        )
                                                            );
                                }
    
                                if(accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Parent.Billing_Type__c == 'Hybrid Level Billing' ||
                                   accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Billing_Type__c == 'Hybrid Level Billing' ||
                                   accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Parent.Billing_Type__c == 'Location Level Billing' ){
                                    
                                    //Calculating the Parent Id
                                    if(accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Parent.Billing_Type__c == 'Hybrid Level Billing' || 
                                       accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Parent.Billing_Type__c == 'Location Level Billing'){
                                           parentId = accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).ParentId;  
                                    }
                                    if(accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Billing_Type__c == 'Hybrid Level Billing'){
                                        parentId = eachSubscription.recurly_v2__Account__c;      
                                    }
                                    
                                    contractStartDate = new List<Date>();                                    
                                    contractEndDate = new List<Date>();
                                    contractStartDate = new List<Date>();                                    
                                    latestDateToSubscriptionPlan = new Map<Date,String>();
                                    
                                    for(Id accountId : parentIdToAccIds.get(parentId)){
                                        if(accountIdToSubscription.containsKey(accountId)){
                                            contractStartDate.add(Date.valueOf(accountIdToSubscription.get(accountId).recurly_v2__Current_Term_Started_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)));
                                            contractEndDate.add(Date.valueOf(accountIdToSubscription.get(accountId).recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)));
                                            //Creating a map of Latest Current Term end date and Plan
                                            latestDateToSubscriptionPlan.put(Date.valueOf(accountIdToSubscription.get(accountId).recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)), accountIdToSubscription.get(accountId).recurly_v2__Plan_Name__c);
                                        }
                                    }
                                    // Considering Parent Account dates as well for calculation
                                    if(accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Parent.Billing_Type__c == 'Hybrid Level Billing' ||
                                       accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Billing_Type__c == 'Hybrid Level Billing'){
                                           if(accountIdToSubscription.containsKey(ParentId)){
                                               contractStartDate.add(Date.valueOf(accountIdToSubscription.get(ParentId).recurly_v2__Current_Term_Started_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)));
                                                contractEndDate.add(Date.valueOf(accountIdToSubscription.get(ParentId).recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)));
                                                //Creating a map of Latest Current Term end date and Plan
                                                latestDateToSubscriptionPlan.put(Date.valueOf(accountIdToSubscription.get(ParentId).recurly_v2__Current_Term_Ends_At__c.format('yyyy-MM-dd HH:mm:ss', timezone)), accountIdToSubscription.get(ParentId).recurly_v2__Plan_Name__c);
                                            }
                                    }
                                    
                                    endDate = getLatestDate(contractEndDate);
                                    mapAccountUpdate.put(parentId, 
                                                            new Account(id = parentId,                                                                    
                                                                        Current_Contract_Start_Date__c = getOldestDate(contractStartDate),
                                                                        Current_Contract_End_Date__c = endDate,
                                                                        Subscription_Plan__c = latestDateToSubscriptionPlan.get(endDate)
                                                                        )
                                                        );
                                    
                                }                         
                    }
                     
                    if(eachSubscription.recurly_v2__Account__c != null && accountIdToAccount.containsKey(eachSubscription.recurly_v2__Account__c) 
                       && eachSubscription.recurly_v2__Subscription_Currency__c!= accountIdToAccount.get(eachSubscription.recurly_v2__Account__c).Currency_Name__c 
                       && (eachSubscription.recurly_v2__Subscription_Status__c == 'Active' || eachSubscription.recurly_v2__Subscription_Status__c == 'Canceled')){
                           
                           if(mapAccountUpdate!=null && mapAccountUpdate.containsKey(eachSubscription.recurly_v2__Account__c)){
                               mapAccountUpdate.get(eachSubscription.recurly_v2__Account__c).Currency_Name__c = eachSubscription.recurly_v2__Subscription_Currency__c;
                           }else{
                                 mapAccountUpdate.put(eachSubscription.recurly_v2__Account__c,
                                                      new Account(Id = eachSubscription.recurly_v2__Account__c,
                                                                  Currency_Name__c = eachSubscription.recurly_v2__Subscription_Currency__c));
                                    
                           }
                    }
                } 
                
                }
                
            }
            
            if(!mapAccountUpdate.isEmpty()){Database.update(mapAccountUpdate.values());}
        }catch(exception ex){
            
            batchProcessUtil.sendErrorNotificationEmail ('Trigger_RecurlySubscriptionHandler.updateContractDateOnAccount method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'Trigger_RecurlySubscriptionHandler.updateContractDateOnAccount');
        } 
          
    }
    
    
    public static Date getOldestDate(List<Date> dateList){
        date oldestDate;
        for(date eachDate : dateList){
            if(oldestDate == null || eachDate < oldestDate){
                oldestDate = eachDate;
            }            
        }
        System.debug('oldestDate --> '+oldestDate);
        return oldestDate;        
    }

    public static Date getLatestDate(List<Date> dateList){        
        date latestDate;
        for(date eachDate : dateList){
            if(latestDate == null || eachDate > latestDate){
                latestDate = eachDate;
            }            
        }
        System.debug('latestDate --> '+latestDate);
        return latestDate;        
    }
}