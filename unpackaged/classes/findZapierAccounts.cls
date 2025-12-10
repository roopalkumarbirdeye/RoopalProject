public with sharing class findZapierAccounts {

   public  String accountId{get;set;}
   List<String> exception_List = new List<String>();
  
    public List<Trigger_detail__c> getlstTD() {
    
      try
      {
        accountId= accountId.substring(0,15);
        return ([select id,Name,TopLevel__c,Issue_Description__c,Integration_Detail__r.Account__r.name,Integration_Detail__r.Account__r.accountnumber from Trigger_Detail__c where TopLevel__c=:accountId AND Email_Send_Date__c=today AND Integration_Detail__r.crm__r.name='Zapier' AND Integration_Detail__r.Status__c='Active' AND  Integration_Detail__r.Account__r.Account_Status__c='Active' AND Integration_Detail__r.Account__r.Segment__c='Channel' AND (Integration_Detail__r.Case_Creation_Resume_Date__c=NULL OR Integration_Detail__r.Case_Creation_Resume_Date__c<=today)]);
       }
      catch(Exception ex)
      {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            batchProcessUtil.sendErrorNotificationEmail ('findZapierAccounts', String.join(exception_List,'\n'));
          	Log.get().publish(ex, 'findZapierAccounts.getlstTD'); 
            return null;           
      }        
        
    }
}