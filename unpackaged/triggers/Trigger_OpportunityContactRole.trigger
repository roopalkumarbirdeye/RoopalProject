trigger Trigger_OpportunityContactRole on OpportunityContactRole (before insert,after insert,after update, before delete) {
    
    //Before Insert Context
    if(Trigger.isBefore && Trigger.isInsert){
        OpportunityContactRoleHandler.populateContactDataOnContactRole(Trigger.New);
    }
    
    if(Trigger.isBefore && Trigger.isDelete){
       
    }
    
    //After Insert Context
    if(Trigger.isInsert && Trigger.isAfter){
        OpportunityContactRoleHandler.updateBusinessContact(Trigger.New,Trigger.oldMap);
        //OpportunityContactRoleHandler.updateDecisionMakersOnQualifyForm(Trigger.New,Trigger.oldMap);
    }
    
    if(Trigger.isAfter && (Trigger.isUpdate || Trigger.isInsert)){
        OpportunityContactRoleHandler.updateDecisionMakersOnQualifyForm(Trigger.New,Trigger.oldMap);
        OpportunityContactRoleHandler.updateDecisionMakerOnOpp(Trigger.New);
        OpportunityContactRoleHandler.updateContactRecord(Trigger.New,Trigger.oldMap);
    }
    
    Log.get().publish();
}