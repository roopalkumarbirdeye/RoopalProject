global class Batch_CustomerSegmentQuarter implements Database.Batchable<sObject> {
    
    public String query {get;set;}
    public static UtilityClass uc = new UtilityClass();
 //   public static boolean sendEmail = true;
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, Name,Auto_Renew__c, Current_Contract_End_Date__c  ,Customer_Segment__c, ACV__c ,type, Birdeye_Entity__c, CurrencyIsoCode, CC_Rep__c, CC_Rep__r.IsActive, CC_Rep__r.Userrole.Name, Industry From Account Where';
        // String query = 'SELECT id, name,Auto_Renew__c, Current_Contract_End_Date__c ,Contract_End_Date__c , ACV__c ,type  from account where type='Customer' and Account_Status__c ='Active'  and ParentId =null and Not(Auto_Renew__c =false  and Current_Contract_End_Date__c =THIS_QUARTER)';
        query = BatchProcessUtil.initQuery(query, 'CustomerSegmentbatch', 'Query');
        System.debug(':: query :: '+query);
        return Database.getQueryLocator(query);          
    }
    global void execute(Database.BatchableContext bc, List<Account> AccList){
    
        try{
            List<Customer_Segment_Rule__mdt> rules = new List<Customer_Segment_Rule__mdt>();
            rules = [SELECT Id, CSM_Role_Name__c, Customer_Segment__c, Min_ARR__c, Max_ARR__c FROM Customer_Segment_Rule__mdt];
         
            List<Account> accountsToUpdate = new List<Account>();
        
        
        	for(Account acc : AccList){
            	Boolean segmentFound = false;
            
                if(segmentFound == false && acc.CC_Rep__c != null && acc.CC_Rep__r.IsActive == true && acc.CC_Rep__r.Userrole.Name != null){
                    for(Customer_Segment_Rule__mdt rule : rules){
                        if( rule.CSM_Role_Name__c != null && acc.CC_Rep__r.Userrole.Name.contains(rule.CSM_Role_Name__c)){
                            
                            if(acc.Customer_Segment__c != rule.Customer_Segment__c ){
                                Account acc1 = new Account();
                                acc1.Id = acc.Id;
                                acc1.Customer_Segment__c = rule.Customer_Segment__c;
                                accountsToUpdate.add(acc1);
                            }
                            segmentFound = true;
                            break;
                        }
                    }
                
            	}
            
                if(segmentFound == false && acc.Industry == 'Advertising / Media / Agency'){
                    if(acc.Customer_Segment__c != 'Channel'){
                        Account acc1 = new Account();
                        acc1.Id = acc.Id;
                        acc1.Customer_Segment__c = 'Channel';
                        accountsToUpdate.add(acc1);
                    }
                    
                    segmentFound = true;
                }
            
            	
            	if(segmentFound == false && acc.ACV__c != null ){
                    Decimal acvValueUSD = 0;
                    acvValueUSD = uc.convertToUSD(acc.CurrencyIsoCode ,acc.ACV__c);
                    for(Customer_Segment_Rule__mdt rule : rules){
                        if(rule.Min_ARR__c != null || rule.Max_ARR__c != null){
                            if(rule.Min_ARR__c != null && rule.Max_ARR__c == null && acvValueUSD >= rule.Min_ARR__c){
                                segmentFound = true;
                            }
                            else if(rule.Min_ARR__c == null && rule.Max_ARR__c != null && acvValueUSD < rule.Max_ARR__c){
                                segmentFound = true;
                            }
                            else if(rule.Min_ARR__c != null && rule.Max_ARR__c != null && (acvValueUSD >= rule.Min_ARR__c && acvValueUSD < rule.Max_ARR__c)){
                                segmentFound = true;
                            }
                            
                            if(segmentFound == true){
                                if(acc.Customer_Segment__c != rule.Customer_Segment__c ){
                                    Account acc1 = new Account();
                                    acc1.Id = acc.Id;
                                    acc1.Customer_Segment__c = rule.Customer_Segment__c;
                                    accountsToUpdate.add(acc1);
                                }
                                break;
                            }
                            
                        }
                        
                    }
                
            	}
        	}
        
            if(accountsToUpdate.size() > 0){
                
                BatchProcessUtil.sendEmail = false;
                Database.SaveResult[] srList = Database.update(accountsToUpdate, false);
                         for(Database.SaveResult sr:srList){
                             if(!sr.isSuccess()){
                                for(Database.Error err : sr.getErrors()) {
                                    Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'Account fields that affected this error: ' + err.getFields()+ '\n', 'Batch_CustomerSegmentQuarter.execute', sr.getId());
                                }
                                 
                             }
                         }
            }
            Log.get().publish();
    	}
        
        catch(Exception ex){
            BatchProcessUtil.sendEmail = true;
           	batchProcessUtil.sendErrorNotificationEmail ('Batch_CustomerSegmentQuarter.execute',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().publish(ex, 'Batch_CustomerSegmentQuarter.execute');
        }
        
        
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
    }
  
}