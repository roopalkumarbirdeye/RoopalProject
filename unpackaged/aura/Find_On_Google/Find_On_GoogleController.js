({
    
    doInit : function(component, event, helper) {
        
        var action = component.get("c.getsearchText");
        action.setParams({ leadId : component.get("v.recordId") 
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log("From server: " + response.getReturnValue());
                var searchText=encodeURIComponent(response.getReturnValue());
                if(searchText=='Some Error Occurred'){
                    window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","Some Error Occurred.");
                        }), 1000
                    );
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire()
                        }), 3000
                    );
                }
                else{
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire();
                        }), 1000
                    );
                    window.setTimeout(
                        $A.getCallback(function() {
                            window.open('http://www.google.com/search?q='+searchText,"_blank"); 
                        }), 3000
                    );
                }
            }
          });
        $A.enqueueAction(action);
    },
})