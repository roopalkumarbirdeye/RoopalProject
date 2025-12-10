/**
 * @description       : Execute After delete actions.
 * @author            : Ravi
 * @group             : Bizapps
 * @last modified on  : 02-24-2023
 * @last modified by  : Ravi
**/
public class TAF_Account_AfterDelete implements TriggerAction.AfterDelete {

    public void afterDelete(List<Account> oldList){
        AccountTriggerHandler_New.ChildCalculation(oldList);
    }
}