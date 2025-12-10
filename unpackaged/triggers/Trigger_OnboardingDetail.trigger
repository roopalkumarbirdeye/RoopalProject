/*
    @Name: Ritesh
    @Change:New
    @User Stroy : BIRDEYE-111182
    @Created Date:- 11/26/2022
    @Description : Onboarding Detail Trigger
    */
    trigger Trigger_OnboardingDetail on Onboarding_Detail__c (after insert,after update,before insert,before update) {
        if( Trigger.isAfter && Trigger.isUpdate){ 
            OnboardingDetailHandler.tagOBtoAccount(Trigger.new,Trigger.oldMap);
            //OnboardingDetailHandler.updateAccountCustomerType(Trigger.new,Trigger.oldMap);
            OnboardingDetailHandler.accountScoreUpdate(Trigger.new,Trigger.oldMap);
            OnboardingDetailHandler.createAdoptionCase(Trigger.new,Trigger.oldMap);
            OnboardingDetailHandler.closeAdoptionCase(Trigger.new,Trigger.oldMap);
        }
        if( Trigger.isAfter && Trigger.isInsert){ 
            OnboardingDetailHandler.tagOBtoAccount(Trigger.new,Trigger.oldMap);
            OnboardingDetailHandler.accountScoreUpdate(Trigger.new,null);
        //    OnboardingDetailHandler.createAdoptionCase(Trigger.new,null);
        //    OnboardingDetailHandler.closeAdoptionCase(Trigger.new,null);
        }
        if( Trigger.isBefore && Trigger.isInsert){ 
            //OnboardingDetailHandler.updateTimeToValueData(Trigger.new,null); 
        } 
        if( Trigger.isBefore && Trigger.isUpdate){ 
            //OnboardingDetailHandler.updateTimeToValueData(Trigger.new,Trigger.oldMap); 
        } 
        Log.get().publish();    
    }