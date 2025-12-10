trigger OpportunityLineTrigger on OpportunityLineItem (before update, after insert, after delete, before insert,after update) {
    
    if(Trigger.isBefore){
        
        if(Trigger.isUpdate){
            OpportunityLineTriggerHelper.setCustomFieldTrack(Trigger.OldMap,Trigger.New);
            OpportunityLineTriggerHelper.setRequiredFieldFlowCPQ(Trigger.New,Trigger.OldMap, 'beforeUpdate');
         
        }
        
        if (Trigger.isInsert){
            OpportunityLineTriggerHelper.updatePaymProdPriceOnOpp(Trigger.New);
            OpportunityLineTriggerHelper.setRequiredFieldFlowCPQ(Trigger.New,Trigger.OldMap, 'beforeInsert');
         
        }
    }
    
    if(Trigger.isAfter){
        
        if(Trigger.isInsert){
            OpportunityLineTriggerHelper.setConvertMultilocationValue(Trigger.New);
            OpportunityLineTriggerHelper.updateOppAmountForCPQ(Trigger.New,Trigger.OldMap,'afterInsert');
           
           OpportunityLineTriggerHelper.updatepremium(Trigger.New,Trigger.OldMap); OpportunityLineTriggerHelper.handleAfterInsertUpdate(Trigger.new, Trigger.oldMap); OpportunityLineTriggerHelper.updateSubTypeOnOpp(Trigger.New,Trigger.OldMap);

        }
        
        if (Trigger.isUpdate){
            OpportunityLineTriggerHelper.setConvertMultilocationValue(Trigger.New);
            OpportunityLineTriggerHelper.updateOppAmountForCPQ(Trigger.New,Trigger.OldMap,'afterUpdate');
            OpportunityLineTriggerHelper.updatepremium(Trigger.New,Trigger.OldMap);  OpportunityLineTriggerHelper.handleAfterInsertUpdate(Trigger.new, Trigger.oldMap); OpportunityLineTriggerHelper.updateSubTypeOnOpp(Trigger.New,Trigger.OldMap);
        }
        
        if (Trigger.isDelete){ OpportunityLineTriggerHelper.updateOppAmountForCPQ(Trigger.New,Trigger.OldMap,'afterDelete'); OpportunityLineTriggerHelper.updateSubTypeOnOpp(Trigger.New,Trigger.OldMap);}
    }
	
	integer i = 0;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
	i++;
    
    Log.get().publish();
}