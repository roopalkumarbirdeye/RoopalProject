/*
    @Name: Ritesh
    @Change:New
    @User Stroy : BIRDEYE-103325
    @Created Date:- 07/26/2022
    @Description : Product Details Trigger
    */
trigger ProductDetailTrigger on Product_Detail__c (after insert,after update) {
    if( Trigger.isAfter && Trigger.isUpdate ){ 
        ProductDetailTriggerHandler.createVATeamAndOnboardCases(Trigger.new,Trigger.oldMap);
    }
    if( Trigger.isAfter && Trigger.isInsert){ 
        ProductDetailTriggerHandler.createVATeamAndOnboardCases(Trigger.new,Trigger.oldMap); 
    }   
    Log.get().publish();
}