({
    doInit : function(component, event, helper) {
        var accId=component.get("v.recordId");
        var action = component.get("c.getAccountDetails");
        
        action.setParams({ accId : accId
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var accObj=response.getReturnValue();
                //alert('Response Value'+JSON.stringify(leadobj));
				if(accObj.RecordType.Name=='Customer' && accObj.Account_Status__c=='Active'){
                    window.setTimeout(
                        $A.getCallback(function() {
                            $A.get("e.force:closeQuickAction").fire();
                        }), 1000
                    );
                    window.setTimeout(
                        $A.getCallback(function() {
                            window.open("https://success.birdeye.com/#/prospector?customer_id="+accObj.Id+"&type="+encodeURIComponent('lead|opportunity')+"&state="+encodeURIComponent(accObj.BillingState)+"&city="+encodeURIComponent(accObj.BillingCity)+"&industry="+encodeURIComponent(accObj.Industry));
                        }), 3000
                    );
                }
                else{
                     window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","This is not an Active Customer Account");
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