({
    doInit : function(component, event, helper) {
        var oppId=component.get("v.recordId");
        var action = component.get("c.getQueryString");
        
        action.setParams({ oppId : oppId 
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var queryStr=response.getReturnValue();
                //alert('Response Value'+queryStr);
                if(queryStr=='No Lead/Account found linked to Opportunity.'){
                    window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","No Lead/Account found linked to Opportunity.");
                        }), 1000
                    );
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire()
                        }), 3000
                    );
                }
                else if(queryStr=='Some Error Occurred'){
                     window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","Some Error Occurred");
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
                            window.open('http://www.google.com/search?q='+queryStr,'_blank','toolbar=no, location=yes, status=no, menubar=no, scrollbars=yes'); 
                        }), 3000
                    );
                }
            }
            else if (state === "INCOMPLETE") {
                // do something
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    //alert('Some Error has occured .Please Contact System Administrator');
                }
        });
        $A.enqueueAction(action);
    }
})