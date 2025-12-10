trigger Trigger_Campaign on Campaign (after insert, after update, after Delete){
    String campfieldValues;
    Map<Id, String> camIdToValueMap = new Map<Id, String>();
    if(Trigger.isAfter){
        if(Trigger.isinsert){
            for(Campaign cam : trigger.New){
                campfieldValues = cam.isActive+';'+cam.IsDeleted+';'+cam.Name+';'+cam.status+';'+cam.type+';'+cam.ParentId;
                camIdToValueMap.put(cam.Id,campfieldValues);
            }
            if(camIdToValueMap.size() > 0){
                CampaignCalloutClass.invokeCampaign(camIdToValueMap);
            }
        }
        
        if(Trigger.isUpdate){
            for(Campaign cam : trigger.New){
                if(cam.isActive != Trigger.oldMap.get(cam.Id).isActive 
                   || cam.Name != Trigger.oldMap.get(cam.Id).Name 
                   || cam.Status != Trigger.oldMap.get(cam.Id).Status 
                   || cam.Type != Trigger.oldMap.get(cam.Id).Type 
                   || cam.ParentId != Trigger.oldMap.get(cam.Id).ParentId){
                       campfieldValues = cam.isActive+';'+cam.IsDeleted+';'+cam.Name+';'+cam.status+';'+cam.type+';'+cam.ParentId;
                       camIdToValueMap.put(cam.Id,campfieldValues);
                   }                
            }
            if(camIdToValueMap.size() > 0){
                CampaignCalloutClass.invokeCampaign(camIdToValueMap);
            }
        }
    }
    
    if(Trigger.isAfter){
        if(Trigger.isdelete){
            for(Campaign cam : Trigger.oldMap.values()){
                campfieldValues = cam.isActive+';'+'true'+';'+cam.Name+';'+cam.status+';'+cam.type+';'+cam.ParentId;
                camIdToValueMap.put(cam.Id,campfieldValues);
            }
            if(camIdToValueMap.size() > 0){
                CampaignCalloutClass.invokeCampaign(camIdToValueMap);
            }
        }
    }
}