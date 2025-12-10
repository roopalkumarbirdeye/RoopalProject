({
    getRetentionScore: function(component, event) {  
        var recordId =component.get("v.recordId");
        var objCode = recordId.substring(0, 3);
        var objName = 'Lead';
        if(objCode=='00Q'){            
            objName='Lead';
        }else if(objCode=='001'){
            objName='Account';            
        }else if(objCode=='006'){
            objName='Opportunity';           
        }
        component.set("v.objName",objName);
        var action = component.get("c.getRetentionScoreData");
		action.setAbortable();
        action.setParams({
            "recId":recordId,
            "objectName":objName
        });
        action.setCallback(this, function(res){
            var state = res.getState();
			if (state === "SUCCESS"){
                var varArray = [];
                var result = res.getReturnValue();
                if(result!=""){
                    var retentionObject = JSON.parse(result);
                    retentionObject.advice = retentionObject.advice.replaceAll('<br\\>', '<br>');
                    const myArray = retentionObject.advice.split("<br>-");                    
                    component.set("v.objAdvice",myArray);
                    component.set("v.retentionObject",retentionObject);
                    component.set("v.isDisplay",true);
                }
             
            }else if (state === 'ERROR'){
				var errors = res.getError();
				if(errors.length>0){
                  
				}
			}
        });
		$A.enqueueAction(action);
    },
    getAnnualOnlyCondition: function(component, event) {  
        var recordId =component.get("v.recordId");
        var objCode = recordId.substring(0, 3);
        var objName = 'Lead';
        if(objCode=='00Q'){            
            objName='Lead';
        }else if(objCode=='001'){
            objName='Account';            
        }else if(objCode=='006'){
            objName='Opportunity';           
        }
        component.set("v.objName",objName);
        var action = component.get("c.getIndustryReviewThreshold");
		action.setAbortable();
        action.setParams({
            "recId":recordId,
            "objectName":objName
        });
        action.setCallback(this, function(res){
            var state = res.getState();
			if (state === "SUCCESS"){
                var varArray = [];
                var result = res.getReturnValue();
                console.log('result-->'+result);
                if(result!=""){
                    if(result=='ustrue'){
                      component.set("v.displayAnnualOnlyUs",true);  
                    } 

                    if(result=='autrue'){
                      component.set("v.displayAnnualOnlyAu",true);  
                    }                     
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