({
	createJira : function(component,event) {
        
       var action = component.get("c.createJIRATask");

       action.setParams({ caseId : component.get("v.recordId") 
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            var caseObj=response.getReturnValue();
            if (state === "SUCCESS") {              
			   //$A.get("e.force:closeQuickAction").fire();

            }
            else if (state === "INCOMPLETE") {
                // do something
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                   // alert('Some Error has occured .Please Contact System Administrator');
                }
        });
        $A.enqueueAction(action);
		
	}
})