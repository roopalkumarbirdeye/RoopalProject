Public class Batch_AccountChildCalculation implements Database.Batchable<sObject> {
    
    Private Set<Id> accIdSet;
    Private string birdeyeEntity;
    Public Batch_AccountChildCalculation(Set<Id> accIdSet){
        this.accIdSet = accIdSet;            
    }
    
    Public Batch_AccountChildCalculation(String birdeyeEntity){
        this.birdeyeEntity = birdeyeEntity;
    }
    Public Batch_AccountChildCalculation(){}
    
    Public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id,ParentId,Child_Quantity_Count__c,Is_need_child_calculation__c,LastModifiedDate,of_Active_Child_Recurly_Accounts__c, Number_of_Children__c,of_Child_Integration_Not_Working__c,recordtype.name,billing_type__c,Min_Original_Contract_Start_from_Child__c,Min_of_Paid_Since_from_Child_Accounts__c, Quantity__c,Active_Subscription__c,Paid_Since__c,Integration_Status__c,Original_Contract_Start_Date__c,Is_CPQ_Account__c,Customer_Segment__c,Account_Status__c,(Select id ,quantity__c,parentid,account_status__c,active_subscription__c,integration_status__c,recordtype.name,original_contract_start_date__c,of_active_recurly_accounts__c,accountnumber,paid_since__c,Is_need_child_calculation__c,Is_CPQ_Account__c,Customer_Segment__c  from ChildAccounts where isDeleted = false ORDER BY original_contract_start_date__c ASC) from Account';
        if(accIdSet != null && accIdSet.size() > 0 ){
            query = query+' ' + ' where  id IN :accIdSet Order by parent.id FOR UPDATE';
        }else if(String.isNotBlank(birdeyeEntity)){
            query = query+' ' + ' where Is_need_child_calculation__c = true and Birdeye_Entity__c =:birdeyeEntity Order by parent.id';
        }else{
            query = query+' ' + ' where Is_need_child_calculation__c = true Order by parent.id';         
        }
        system.debug('query >>>'+query);
        return database.getQueryLocator(query);
    }
    
    Public void execute(Database.BatchableContext BC, List<Account> accRecods){
        ChildCalculation(accRecods);
    }
    
    Public void finish(Database.BatchableContext BC){
    }
    
    public static void ChildCalculation(List<Account> accRecods ){
        Map<id, Account> accMapToUpdate = new Map<id, Account >();
        List<Date> Acclist= new List<Date>();
        Set<String> billingType = new Set<String>{'Location Level Billing', 'Hybrid Level Billing'};
            if (accRecods != null && accRecods.size()>0)
        {
            try{
                for (Account acc :accRecods){
                    boolean isUpmarketCpqAccount = false;
                    integer count1 =0;
                    integer count2 =0;
                    Decimal Sum1 = 0;
                    Decimal oldChildQuantityCount;
                    date minDate =null;
                    Date oldMinOriginalContractStartfromChild;
                    Boolean Mindateboolean =true;
                    List<Date> PaidsinceminiumList = new List<Date>();
                    Date minPaidminDate =null;
                    Date oldMinofPaidSincefromChildAccounts;
                    Decimal Sum2Recurlychild =0;
                    Decimal oldOfActiveChildRecurlyAccounts;                
                    for (account acc1 : acc.ChildAccounts ){
                        if(acc1.account_status__c == 'Active' && acc1.integration_status__c == 'Not Working'){
                            count1= count1 +1;
                        }
                        if ( (acc1.account_status__c == 'Active' &&  acc.recordtype.name =='Customer' && acc1.recordtype.name == 'Customer' ) || acc1.recordtype.name == 'Prospect'){
                            count2= count2 +1;   
                        }
                        if(acc1.active_subscription__c == true ){
                            if(acc1.Quantity__c !=null){
                                Sum1= Sum1 + acc1.Quantity__c;
                            }
                        }
                        if (Mindateboolean == true && acc1.account_status__c == 'Active' && acc1.original_contract_start_date__c !=null  && (acc.billing_type__c =='Hybrid Level Billing' ||acc.billing_type__c == 'Location Level Billing') ){
                            
                            minDate =acc1.original_contract_start_date__c;
                            Mindateboolean =false;
                        }
                        if(acc1.account_status__c == 'Active' && acc1.accountnumber != null && acc1.of_active_recurly_accounts__c !=null){
                            
                            Sum2Recurlychild= Sum2Recurlychild + acc1.of_active_recurly_accounts__c;
                            
                        }
                        // SELECT paid_since__c , parentid FROM Account WHERE isDeleted = false AND parent.billing_type__c IN ('Location Level Billing' , 'Hybrid Level Billing') AND paid_since__c != null AND account_status__c = 'Active' AND parentid != NULL ORDER BY Paid_Since__c ASC NULLS LAST LIMIT 1
                        if(acc1.account_status__c == 'Active' &&  (acc.billing_type__c =='Hybrid Level Billing' || acc.billing_type__c == 'Location Level Billing') && acc1.paid_since__c != null && acc1.parentid != NULL ) {
                            PaidsinceminiumList.add(acc1.paid_since__c);
                        }
                    }
                    if(PaidsinceminiumList !=null && PaidsinceminiumList.size()>0){                        
                        PaidsinceminiumList.sort();
                        minPaidminDate = PaidsinceminiumList.get(0);
                    }
                    oldChildQuantityCount = acc.Child_Quantity_Count__c;
                    oldOfActiveChildRecurlyAccounts = acc.of_Child_Integration_Not_Working__c;
                    oldMinOriginalContractStartfromChild = acc.Min_Original_Contract_Start_from_Child__c;
                    oldMinofPaidSincefromChildAccounts = acc.Min_of_Paid_Since_from_Child_Accounts__c;
                    
                    acc.Min_of_Paid_Since_from_Child_Accounts__c=minPaidminDate;
                    acc.Min_Original_Contract_Start_from_Child__c=minDate;
                    acc.of_Child_Integration_Not_Working__c=count1;
                    acc.Number_of_Children__c=count2;
                    acc.Child_Quantity_Count__c=Sum1;
                    acc.of_Active_Child_Recurly_Accounts__c =Sum2Recurlychild;
                    
                    if(acc.ParentId == null){
                        
                        if(billingType.contains(acc.Billing_Type__c)){
                            if(acc.Min_Original_Contract_Start_from_Child__c != oldMinOriginalContractStartfromChild){
                                acc.Original_Contract_Start_Date__c = acc.Min_Original_Contract_Start_from_Child__c != null ? ((acc.Original_Contract_Start_Date__c == null || acc.Min_Original_Contract_Start_from_Child__c < acc.Original_Contract_Start_Date__c) ? acc.Min_Original_Contract_Start_from_Child__c : acc.Original_Contract_Start_Date__c) : acc.Original_Contract_Start_Date__c;
                            }
                            if(acc.Min_of_Paid_Since_from_Child_Accounts__c != oldMinofPaidSincefromChildAccounts){
                                acc.Paid_Since__c = acc.Min_of_Paid_Since_from_Child_Accounts__c != null ? ((acc.Paid_Since__c == null || acc.Min_of_Paid_Since_from_Child_Accounts__c < acc.Paid_Since__c) ? acc.Min_of_Paid_Since_from_Child_Accounts__c : acc.Paid_Since__c) : acc.Paid_Since__c;
                            }
                        }
                        
                        if(acc.Account_Status__c=='Active' && acc.Is_CPQ_Account__c==true && acc.Customer_Segment__c!='Small Business' && acc.Customer_Segment__c!='Channel' && acc.Customer_Segment__c!=null){
                          isUpmarketCpqAccount = true;  
                        }
                        
                        if(acc.Child_Quantity_Count__c != oldChildQuantityCount && isUpmarketCpqAccount==false){
                            acc.Quantity__c = acc.Active_Subscription__c == true ? ((acc.Quantity__c != null ?acc.Quantity__c:0)+ acc.Child_Quantity_Count__c) : acc.Quantity__c;
                        }
                        if(acc.of_Child_Integration_Not_Working__c != oldOfActiveChildRecurlyAccounts && 
                           acc.of_Child_Integration_Not_Working__c==0 && (acc.Integration_Status__c == 'Not Working' || acc.Integration_Status__c == null || acc.Integration_Status__c == '')){
                               acc.Integration_Status__c = 'Working';
                           }
                    }
                    acc.Is_need_child_calculation__c = false;                
                    accMapToUpdate.put(acc.id, acc);                
                } 
                if(accMapToUpdate !=null && accMapToUpdate.size()>0){   
                    AccountTriggerHandler_New.hasSkipChildCalculation = true;
                    database.update(accMapToUpdate.values());
                    AccountTriggerHandler_New.hasSkipChildCalculation = false;                   
                }
            }catch(DmlException ex){
                System.debug('Message --> '+ex.getMessage()+' Stack_trace --> '+ex.getStackTraceString());
                Log.get().publish(ex, 'Batch_AccountChildCalculation.execute');
            }
        }
    }
}