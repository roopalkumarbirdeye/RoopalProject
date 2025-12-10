({
	doInit : function(component, event, helper){
        var action = component.get("c.getPastDueAmount");
            action.setParams({ accountId: component.get("v.recordId") });
            action.setCallback(this, function(response) {
                var state = response.getState();
                console.log('primaryChurnReasonValue ::' +state);
                if (state === "SUCCESS") {
                    var value = response.getReturnValue();
                    component.set("v.totalAmount", value);
                }
            });
            $A.enqueueAction(action);
		
	}
})