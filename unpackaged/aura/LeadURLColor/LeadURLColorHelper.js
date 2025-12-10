({
    getLeads: function(component, event) {  
        var leadId=component.get("v.recordId");
        var action = component.get("c.getLeadRecord");
		action.setAbortable();
        action.setParams({
            "leadId":leadId
        });
        action.setCallback(this, function(res){
            var state = res.getState();
			if (state === "SUCCESS"){
                var varArray = [];
                var result = res.getReturnValue();  
                if(result.length>0){
                    console.log(result);
                    var recObj = JSON.parse(result);
                    console.log(recObj);
                    if(recObj.length>0 &&  recObj[0].Lead_Color_Data__c!=null && recObj[0].Lead_Color_Data__c!=''){
                        var  colorObjList= JSON.parse(recObj[0].Lead_Color_Data__c);
                        var finalColorObjList = [];
                        for(var i=0; i<colorObjList.length; i++){
                            if(colorObjList[i].fieldName == 'Lead Sub Campaign' || colorObjList[i].fieldName == 'LeadSubCampaign'){
                                colorObjList[i].fieldName = 'Campaign Name';
                            }else if(colorObjList[i].fieldName == 'Lead Campaign' || colorObjList[i].fieldName == 'LeadCampaign'){
                                colorObjList[i].fieldName = 'Campaign Source';
                            }else if(colorObjList[i].fieldName == 'Industry1'){
                                colorObjList[i].fieldName = 'Industry';
                            }else if(colorObjList[i].fieldName == 'BuyingIntent'){
                                colorObjList[i].fieldName = 'Buying Intent';
                            }
                            if(!(colorObjList[i].fieldName == 'BusinessLocations' || colorObjList[i].fieldName == 'Business Locations') ){
                                finalColorObjList.push(colorObjList[i]);
                            } 
                            
                        }
                        
                   //     component.set("v.colorList",colorObjList);
                   	//BIRD-31086
                    component.set("v.colorList",finalColorObjList);
                        
//component.set("v.colorList",JSON.parse(recObj[0].Lead_Color_Data__c));
                    }
                }
            }else if (state === 'ERROR'){
				var errors = res.getError();
				if(errors.length>0){
                    //this.showToast(component, event,"Error", errors[0].message,'error');					
				}
			}
        });
		$A.enqueueAction(action);
    },
})