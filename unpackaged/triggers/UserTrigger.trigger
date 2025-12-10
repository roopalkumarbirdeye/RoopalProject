trigger UserTrigger  on User (before Insert, before Update,after Update) {
    
    if (System.Label.UserTriggerActive == 'True')
    {
        If (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate))
        {
            UserTriggerHandler.updateUserDepartment(Trigger.New,Trigger.OldMap);
        }
        If(Trigger.IsAfter && Trigger.IsUpdate){
            UserTriggerHandler.UpdateMemberActiveStatus(Trigger.New,Trigger.NewMap,Trigger.OldMap);
            // Changes of BIRDEYE-110240
            //UserTriggerHandler.UpdateFirstLineManager(Trigger.New,Trigger.OldMap);

            // Changes of BIRD-16892
            UserTriggerHandler.updateUserRoleOnpportunity(Trigger.New,Trigger.OldMap);
            UserTriggerHandler.updateContactOwner(Trigger.New,Trigger.OldMap);
        }
        Log.get().publish();
    }
}