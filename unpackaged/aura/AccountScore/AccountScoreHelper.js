({
	getAccountScore: function(component, event) {  
        var recordId =component.get("v.recordId");
        var action = component.get("c.accountScore");
		action.setAbortable();
        action.setParams({
            "accId":recordId,
        });
        action.setCallback(this, function(res){
            var state = res.getState();
			if (state === "SUCCESS"){
                var result = res.getReturnValue();
                if(result!=""){
                    var accountScoreObject = JSON.parse(result);
                    var sumofScore = 0;
                    for(var i=0; i<accountScoreObject.length; i++){
                        if(accountScoreObject[i].sectionName=='Contract Score' && accountScoreObject[i].mainSectionscore<60){
                            sumofScore=0;
                            break;
                        }
                        if(accountScoreObject[i].sectionName!='Support Score' && accountScoreObject[i].sectionName!='Contract Score'){
                        	sumofScore+=accountScoreObject[i].mainSectionscore;
                        }
                    }
                    component.set("v.accScore",Math.floor(sumofScore/3));
                    component.set("v.accountScoreObject",accountScoreObject);
                }
             
            }else if (state === 'ERROR'){
				var errors = res.getError();
				if(errors.length>0){
                  
				}
			}
        });
		$A.enqueueAction(action);
    },
})