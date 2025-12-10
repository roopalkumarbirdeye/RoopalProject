/**
 * @description       : Execute After UnDelete actions.
 * @author            : Ravi
 * @group             : Bizapps
 * @last modified on  : 02-23-2023
 * @last modified by  : Ravi
**/
public class TAF_Account_AfterUnDelete implements TriggerAction.AfterUndelete {

    public void afterUndelete(List<Account> newList){
        AccountTriggerHandler_New.ChildCalculation(newList);
    }
}