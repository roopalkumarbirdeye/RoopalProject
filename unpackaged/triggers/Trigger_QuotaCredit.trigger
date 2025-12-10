trigger Trigger_QuotaCredit on Quota_Credit__c (before insert, before update, after insert, after update) {
    if(trigger.isBefore){
        if(trigger.isInsert){
            Helper_QuotaCredit.quotaCreditOwnerDataSetup(trigger.new);
	    Helper_QuotaCredit.updateConversionRate(trigger.new);
        }
        if(trigger.isUpdate){
           Helper_QuotaCredit.quotaQCDatechange(trigger.new,trigger.oldmap);
            List<Quota_Credit__c> ownerChangedQC= new List<Quota_Credit__c>();
            for(Quota_Credit__c qc : trigger.new){
                if(qc.OwnerId !=null && trigger.oldMap.get(qc.id).ownerId !=qc.OwnerId){
                    ownerChangedQC.add(qc);
                }
            }
            Id currentUserProfileId = UserInfo.getProfileId();
            String profileName = [SELECT Name FROM Profile WHERE Id =: currentUserProfileId Limit 1].Name;
            if((profileName=='Standard Finance User' || profileName=='Marketing Operation') && ownerChangedQC.size()>0){
                Helper_QuotaCredit.quotaCreditOwnerDataSetup(ownerChangedQC);
            }            
        }
        
    }
    if(trigger.isAfter){
        if(trigger.isInsert){
            //Helper_QuotaCredit.createQuotaCreditProduct(trigger.new);
        }
        if(trigger.isUpdate){
            
        }
    }
    Log.get().publish();
}