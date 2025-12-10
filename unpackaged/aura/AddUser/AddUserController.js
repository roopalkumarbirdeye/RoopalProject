({
    doInit : function(component, event, helper) {
        var leadId=component.get("v.recordId");
        var userId = $A.get("$SObjectType.CurrentUser.Id");
        
        var action = component.get("c.getUserLeadDetails");
        action.setParams({ userId : userId,
                          leadId:leadId
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var queryStr=response.getReturnValue();
                component.set('v.wrapperClass',response.getReturnValue());
                if(queryStr !=null && (queryStr.profileName=='System Administrator' || userId==queryStr.LeadObj.Owner.Id)){
                    var Lead_BirdeyeURI = queryStr.LeadObj.BirdEye_URL__c;
                    var birdeyeURI = "https://birdeye.com/";
                    if((queryStr.LeadObj.BirdEye_URL__c!=null && ( queryStr.LeadObj.BirdEye_URL__c).trim().length > 0) && Lead_BirdeyeURI.startsWith(birdeyeURI)){//queryStr.LeadObj.FreeTrial__c &&
                    /*    if (queryStr.LeadObj.Birdeye_Employee_Username__c!=null && queryStr.LeadObj.Birdeye_Employee_Username__c.trim().length > 0 && queryStr.LeadObj.Owner.Email==queryStr.LeadObj.Birdeye_Employee_Username__c) { 
                            window.setTimeout(
                                $A.getCallback(function() {
                                    component.set("v.returnMessage","User is already added for this business.");
                                }), 1000
                            );
                            window.setTimeout(
                                $A.getCallback(function() {
                                    $A.get("e.force:closeQuickAction").fire()
                                }), 3000
                            );
                        } */ 
                   //     else{
                            
                            if(queryStr.Response.startsWith('Signup Failed:')){
                                window.setTimeout(
                                    $A.getCallback(function() {
                                        component.set("v.returnMessage",queryStr.Response);
                                    }), 1000
                                );
                                window.setTimeout(
                                    $A.getCallback(function() {
                                        $A.get("e.force:closeQuickAction").fire()
                                    }), 3000
                                );
                            }
                            else if(queryStr.Response.startsWith('Success')){
                                window.setTimeout(
                                    $A.getCallback(function() {
                                        component.set("v.returnMessage",'User has been added successfully.');
                                    }), 1000
                                );
                                window.setTimeout(
                                    $A.getCallback(function() {
                                        $A.get("e.force:closeQuickAction").fire()
                                    }), 3000
                                );
                                
                            }
                                else if(queryStr.Response.startsWith('error')){
                                    window.setTimeout(
                                        $A.getCallback(function() {
                                            component.set("v.returnMessage",queryStr.Response);
                                        }), 1000
                                    );
                                    window.setTimeout(
                                        $A.getCallback(function() {
                                            $A.get("e.force:closeQuickAction").fire()
                                        }), 3000
                                    );
                                }
                    //    }
                    }
                    else{
                        window.setTimeout(
                            $A.getCallback(function() {
                                component.set("v.returnMessage",'This feature is only available for the leads coming through Free-Trial.');
                            }), 1000
                        );
                        window.setTimeout(
                            $A.getCallback(function() {
                                $A.get("e.force:closeQuickAction").fire()
                            }), 3000
                        );
                    }               
                }
                else{
                     window.setTimeout(
                        $A.getCallback(function() {
                               component.set("v.returnMessage",'You are not authorized to perform this operation. Only the lead owner or system admin can be added as the user to this business.');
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
                $A.get("e.force:closeQuickAction").fire();
                
                // do something
            }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    $A.get("e.force:closeQuickAction").fire();
                    
                }
        });
        $A.enqueueAction(action);
    },
    
    
})