/**
 * @description       : Execute the after insert trigger action.
 * @author            : Ravi
 * @group             : BizzApps
 * @last modified on  : 03-03-2023
 * @last modified by  : Ravi
**/

public class TAF_Account_AfterInsert implements TriggerAction.AfterInsert{
    public void afterInsert(List<Account> newList){ 
        ConstantClass.accIdMapFromLead = new Map<Id,Account>(newList);    
        AccountTriggerHandler_New.autoAssignCSMForSmallBusiness(newList,null);
        AccountTriggerHandler_New.ChildCalculation(newList);
        if(!System.isBatch())  // Added 10 Oct 2018 
        {
            //AccountTriggerHandler_New.copyValuefromParent(newList,null); 
            AccountTriggerHandler_New.updateChildAccounts(newList,null);
        }
    }
}