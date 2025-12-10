({
    closedCheckin :function(component, event, accId,reason) {
        
        var action1 = component.get("c.closedCaseCheckInAction");
        
        action1.setParams({caseIds : component.get("v.recordId")
                          });
        
        action1.setCallback(this, function(response) {
            var state = response.getState();
            var messageValue=response.getReturnValue();
            if (state === "SUCCESS") {
                if(messageValue==''){
                    window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage",'Check-in Request has been sent.');
                        }), 1000
                    );    
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire()
                        }), 3000
                    );         
                    
                }
                else if(messageValue.startsWith("Checked In Failed")){
                    window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage",messageValue);
                        }), 1000
                    );         
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire()
                        }), 3000
                    );         
                    
                }
                
            }
            else if (state === "INCOMPLETE") {
                //alert("failure"+response);
                $A.get("e.force:closeQuickAction").fire();
                
            }
                else if (state === "ERROR") {
                    $A.get("e.force:closeQuickAction").fire();
                    
                }
        });
        
        $A.enqueueAction(action1);     
    }
})