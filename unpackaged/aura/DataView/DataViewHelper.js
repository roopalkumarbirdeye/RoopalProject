({
	helperMethod : function() {
		
	},
    AccDataMisMatchVSContract : function(component, event){
		component.set("v.isLoader", true);
        
        var action = component.get("c.getAccountDataMisMatchVSContract");
        //action.setParams({});
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();               
                component.set("v.DataView_WrapClass", wrapper);
               
            }else {
                console.log("Inside error");
            }
            component.set("v.isLoader", false);
        });
        $A.enqueueAction(action);
	},
    
    viewDataResult : function(component, event,objectData){
    	component.set("v.isLoader", true);
        var action = component.get("c.viewData");
        action.setParams({
            "wrapObject": JSON.stringify(objectData)
        });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();
                
                component.set("v.headerTitle", objectData.displaylabel);
                component.set("v.objectName", objectData.objectAPIName);
                
                component.set("v.resultList", wrapper);
                component.set("v.showData", true);
            }else {
                console.log("Inside error");
            }
            component.set("v.isLoader", false);
        });
        $A.enqueueAction(action);
	},
    
})