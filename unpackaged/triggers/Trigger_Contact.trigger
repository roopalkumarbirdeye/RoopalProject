trigger Trigger_Contact on Contact (before insert,before update,after insert,after update,after delete, after undelete) {
    Trigger_Contact_handler handler = new Trigger_Contact_handler();

    if(Trigger.isBefore)
    {
        if(Trigger.isinsert)
        {
            //handler.onBeforeInsert(Trigger.new);
            handler.updateLeadStageMQL(trigger.New,null);
            handler.ContactActivityReports(trigger.New,Trigger.oldMap);
            // BIRD-12348
            UtilityClass.updateChannel(trigger.New,'Contact');
            //BIRD-18370
            handler.SetDefaultValueForTitleSeniorityDepartment(Trigger.new);
            //BIRD-30827
            handler.SetDefaultRecordType(Trigger.new);
            handler.updateContactStatus(trigger.New,null);
        }
        
        if(Trigger.isUpdate)
        {
            handler.updateLeadStageMQL(trigger.New,Trigger.oldMap);
            handler.ContactActivityReports(trigger.New,Trigger.oldMap);
            //BIRD-30827
            handler.SetDefaultRecordType(Trigger.new);
            handler.updateContactStatus(trigger.New,Trigger.oldMap);
            //handler.updateL2CConverted(trigger.New,Trigger.oldMap);
            UtilityClass.updatChannelForDowngradedReMQLContact(trigger.New, Trigger.oldMap);
            handler.updateChannelOnCampaignFieldUpdateOnContact(trigger.New,Trigger.oldMap);
        }
    }
    
    if(Trigger.isafter)
    {
        if(Trigger.isinsert)
        {
            handler.updateAccountWelcomeFlag(Trigger.new,Trigger.oldMap);
            handler.createUpsellTaskCampaign(Trigger.new,Trigger.oldmap);
        }
    }
    
    if(Trigger.isafter)
    {
        if(Trigger.isupdate)
        {
            handler.updateAccountWelcomeFlag(Trigger.new,Trigger.oldMap);
            handler.createUpsellTaskCampaign(Trigger.new,Trigger.oldmap);
            handler.setTitleOnQualificationForm(Trigger.new,Trigger.oldmap);
        }
         /*if(Trigger.isdelete){
             handler.CountMobileAppContacts(trigger.New,Trigger.oldMap,true);

        }*/
    }
    
    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete)){
        //handler.Accountcontactrollup(Trigger.new);
        // BIRD-12348
        handler.addToCampaignMember(Trigger.new, Trigger.oldMap);
    }
    
    if(Trigger.isAfter && Trigger.isDelete){
        //handler.Accountcontactrollup(Trigger.old);
    }

    //BIRD-28437
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isDelete || Trigger.isUpdate)) {
                Trigger_Contact_handler.handleContacts(Trigger.new, Trigger.old, Trigger.isInsert, Trigger.isDelete, Trigger.isUpdate);
        }
    //BIRD-28437
}