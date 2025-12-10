/**
Trigger on Email message
**/
Trigger Trigger_EmailMessage on EmailMessage (after insert, after update) {
    if(EmailMessageTriggerhandler.isEmailTriggerBypass==false){
        if(Trigger.isafter)
        {
            if(Trigger.isinsert)
            {
                EmailMessageTriggerhandler.createExternalComments(Trigger.new);
                EmailMessageTriggerhandler.removeDuplicateEmail2Case(Trigger.new);
                EmailMessageTriggerhandler.updateCaseStatusToInSupport(Trigger.new);
                EmailMessageTriggerhandler.updateLastActivityDateTime(Trigger.new);
                EmailMessageTriggerhandler.updateCaseStatusToReopen(Trigger.new, null);
                EmailMessageTriggerhandler.updateCaseStatusAndCategory(Trigger.new);
            }
            if(Trigger.isUpdate){
                EmailMessageTriggerhandler.updateCaseStatusToReopen(Trigger.new, Trigger.oldMap);
            }
        }
        Log.get().publish();
    }
}