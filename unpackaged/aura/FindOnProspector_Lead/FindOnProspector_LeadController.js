({
    doInit : function(component, event, helper) {
        var leadId=component.get("v.recordId");
        var action = component.get("c.getLeadDetails");
        
        action.setParams({ leadId : leadId
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var leadobj=response.getReturnValue();
                //alert('Response Value'+JSON.stringify(leadobj));
				if(leadobj.Status=='New' || leadobj.Status=='Working'){
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire();
                        }), 1000
                    );
                    window.setTimeout(
                        $A.getCallback(function() {
                            window.open("https://success.birdeye.com/#/prospector?lead_id="+leadobj.Id+"&type="
                                        +encodeURIComponent('customer')+
                                        "&state="+encodeURIComponent(leadobj.State)+
                                        "&city="+encodeURIComponent(leadobj.City)+"&industry="+encodeURIComponent(leadobj.Industry__c));

                            //window.open('http://www.google.com/search?q='+queryStr,'_blank','toolbar=no, location=yes, status=no, menubar=no, scrollbars=yes'); 
                        }), 3000
                    );
                }
                else{
                     window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","Action is not allowed for this Status "+leadobj.Status);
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