public class PastDuesController {
    
    @AuraEnabled
    public static Decimal getPastDueAmount(Id accountId){
        Decimal totalPastDue = 0;
        try{
            List<Account> allAccounts = new List<Account>();
            allAccounts = [Select Id, Total_Past_Due__c from Account where (ParentId=:accountId OR Id=:accountId) AND Total_Past_Due__c != null];
            for(Account acc : allAccounts){
                totalPastDue = totalPastDue + acc.Total_Past_Due__c;
            }
        }
        catch(Exception ex){Log.get().publish(ex, 'PastDuesController.getPastDueAmount');} 
        
        return totalPastDue;
    }

}