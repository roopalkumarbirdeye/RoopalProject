public class Queueable_RetentionHistoryData implements Queueable {
	Set<String> AccountIds= new Set<String>();
    String source;
    public Queueable_RetentionHistoryData(Set<String> AccountIds,String source) { 
        this.AccountIds = AccountIds; 
		this.source = source;
    } 
    public void execute(QueueableContext context) { 
        try{
			
			//List<Account> accountToUpdate = new List<Account>();
			
            LIST<ACCOUNT> accountData = [SELECT Id,Amount_of_Credits_Current_Term__c,Amount_of_Credits_Lifetime__c,No_of_Cancellations_Current_Term__c,No_of_Cancellations_Lifetime__c,Current_Contract_Start_Date__c,Current_Contract_End_Date__c, (SELECT Id,Refund_chargeback_request_amount__c,Status,ClosedDate,Createddate,Case_Reason_dependent__c FROM CASES WHERE (Refund_chargeback_request_amount__c>0 OR Case_Reason_dependent__c = 'Cancellation')) FROM ACCOUNT WHERE Id=:AccountIds];
			
			for(Account acc : accountData){
				acc.Amount_of_Credits_Lifetime__c = 0;
				acc.Amount_of_Credits_Current_Term__c = 0;
				acc.No_of_Cancellations_Current_Term__c = 0;
				acc.No_of_Cancellations_Lifetime__c = 0;
				if(acc.CASES.size()>0){
					for(Case ca : acc.CASES){
						if(ca.Refund_chargeback_request_amount__c!=null && ca.Refund_chargeback_request_amount__c>0){
							acc.Amount_of_Credits_Lifetime__c += ca.Refund_chargeback_request_amount__c;
							if(ca.ClosedDate!=null && ca.ClosedDate.date() >= acc.Current_Contract_Start_Date__c){
								acc.Amount_of_Credits_Current_Term__c += ca.Refund_chargeback_request_amount__c;
							}
						}
						
						if(ca.Case_Reason_dependent__c!=null && ca.Case_Reason_dependent__c=='Cancellation' && (ca.Status =='Closed' || ca.Status =='Closed Saved' || ca.Status =='Closed Lost')){
							acc.No_of_Cancellations_Lifetime__c += 1;							
							if(ca.Createddate!=null && ca.Createddate.date() >= acc.Current_Contract_Start_Date__c){
								acc.No_of_Cancellations_Current_Term__c += 1;
							}
						}
					
					}
				}
			}
			
			update accountData;
						
        }catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('Queueable_RetentionHistoryData\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().publish(ex, 'Queueable_RetentionHistoryData.execute'); }
    }
}