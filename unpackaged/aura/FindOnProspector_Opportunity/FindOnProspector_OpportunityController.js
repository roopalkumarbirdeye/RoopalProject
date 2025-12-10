({
    doInit : function(component, event, helper) {
        var oppId=component.get("v.recordId");
        var action = component.get("c.getOppDetails");
        
        action.setParams({ oppId : oppId
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var oppObj=response.getReturnValue();
                //alert('Response Value'+JSON.stringify(leadobj));
				if(oppObj.StageName!='Closed Won' && oppObj.StageName!='Closed Lost' && oppObj.StageName!='Finalize'){
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire();
                        }), 1000
                    );
                    window.setTimeout(
                        $A.getCallback(function() {
                            window.open("https://success.birdeye.com/#/prospector?opportunity_id="+oppObj.Id+"&type="+encodeURIComponent('customer')+"&state="+encodeURIComponent(oppObj.Account.BillingState)+
							"&city="+encodeURIComponent(oppObj.Account.BillingCity)+"&industry="+encodeURIComponent(oppObj.Industry__c));
                        }), 3000
                    );
                }
                else{
                     window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","Action is not allowed for this stage "+oppObj.StageName);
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