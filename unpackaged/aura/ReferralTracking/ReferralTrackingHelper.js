({
    sendReferral :function(component, event, accId,reason) {
        
        var action1 = component.get("c.sendReferral");
        
        action1.setParams({contactId : component.get("v.recordId")
                          });
        
        action1.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                component.set("v.returnMessage",response.getReturnValue());
                window.setTimeout(
                    $A.getCallback(function() {
                        $A.get("e.force:closeQuickAction").fire()
                    }), 3000
                );  
                //component.set("v.spinner",false);
                /*var toastEvent = $A.get("e.force:showToast");
                                toastEvent.setParams({
                                    title: "Success!",
                                    message: response.getReturnValue()
                                    
                                });
                                toastEvent.fire();
                //alert(response.getReturnValue());
                $A.get("e.force:closeQuickAction").fire();*/
                
            }
            else if (state === "INCOMPLETE") {
                //alert("failure"+response);
            }
                else if (state === "ERROR") {
                    //alert("failure"+response);
                    
                }
        });
        
        $A.enqueueAction(action1);     
    }
})