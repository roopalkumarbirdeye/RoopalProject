({
    doInit : function(component, event, helper) {
        
        component.set("v.showConfirmDialog",true);
        
    },
    handleConfirmDialogYes : function(component, event, helper) {
        console.log('Yes');
        component.set('v.confirm', true);
        var userId = $A.get("$SObjectType.CurrentUser.Id");
        
        if(component.get("v.confirm")){
            component.set("v.showConfirmDialog",false);
            
            var action = component.get("c.getCase");
            var contactId=component.get("v.recordId");
            action.setParams({ caseId : component.get("v.recordId") 
                             });
            action.setCallback(this, function(response) {
                var state = response.getState();
                var wrapperObj=response.getReturnValue();
                console.log('Wrapper Data-->'+JSON.stringify(wrapperObj));
               // console.log('Wrapper Data-->'+JSON.stringify(wrapperObj.caseObj.contact.Email));
                
                if (state === "SUCCESS") {
                    if( wrapperObj.profileName == 'System Administrator' || userId== '00536000001zNpT'){
                        
                        
                        if(wrapperObj.caseObj.IsClosed == '1' && (wrapperObj.caseObj.NPS_Score__c== '9' || wrapperObj.caseObj.NPS_Score__c== '10') ){
                            
                            
                            if(wrapperObj.caseObj.Account_Status__c == 'Active'){
                                
                                if( wrapperObj.caseObj.Contact != null && ( wrapperObj.caseObj.Contact.Email != null || (wrapperObj.smsconfig == true && (caseObj.Contact.MobilePhone!= null || caseObj.Contact.Phone!= null)) ) ){
                                    
                                    if ( ( wrapperObj.caseObj.Case_Reason_dependent__c == 'Onboard' && wrapperObj.caseObj.Modules__c == 'New Onboard' &&wrapperObj.caseObj.Reopen_Case_Counter__c == '0' )
                                        || ( wrapperObj.caseObj.Case_Reason_dependent__c != 'Onboard' && wrapperObj.caseObj.Case_Reason_dependent__c != 'Billing' && wrapperObj.caseObj.Case_Reason_dependent__c != 'Cancellation' && wrapperObj.caseObj.Reopen_Case_Counter__c <= '2') )
                                    {
                                        helper.closedCheckin(component,event);
                                    }
                                    else{
                                        window.setTimeout(
                                            $A.getCallback(function() {
                                                component.set("v.returnMessage",'Case category and module should be Onboard, New Onboard \nor Case category should not be Onboard, Billing, Cancellation, Training.');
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
                                            component.set("v.returnMessage",'Contact\'s Email or Phone/Mobile are required to send check in request.');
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
                                        component.set("v.returnMessage",'Account status should be active.');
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
                                    component.set("v.returnMessage",'Case should be closed and NPS score should be 9 or 10 to send check in request.');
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
                                component.set("v.returnMessage",'You are not authorized to send check-in request!');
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
                        window.setTimeout(
                            $A.getCallback(function() {
                                component.set("v.returnMessage",'Some Error has occured .Please Contact System Administrator');
                            }), 1000
                        ); 
                        window.setTimeout(
                            $A.getCallback(function() {
                                $A.get("e.force:closeQuickAction").fire()
                            }), 3000
                        ); 
                    }
            });
            $A.enqueueAction(action);
        }
    },
    
    handleConfirmDialogNo : function(component, event, helper) {
        console.log('No');
        component.set('v.confirm', false);
        component.set('v.showConfirmDialog', false);
        $A.get("e.force:closeQuickAction").fire();
        
    },
    
})