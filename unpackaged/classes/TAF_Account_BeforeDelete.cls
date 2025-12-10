public class TAF_Account_BeforeDelete implements TriggerAction.BeforeDelete{
	public void beforeDelete(List<Account> oldList){
        AccountTriggerHandler_New.handleAccountDelete(oldList);
    }
}