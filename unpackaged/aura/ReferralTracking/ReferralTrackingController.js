({
    doInit : function(component, event, helper) {
        component.set("v.showConfirmDialog",true);
    },
     handleConfirmDialogYes : function(component, event, helper) {
        component.set('v.confirm', true);
        component.set('v.showConfirmDialog', false);

         if(component.get("v.confirm")){
            var action = component.get("c.getContact");
            var contactId=component.get("v.recordId");
            action.setParams({ contactId : component.get("v.recordId") 
                             });
            action.setCallback(this, function(response) {
                var state = response.getState();
                var contactObj=response.getReturnValue();
                if (state === "SUCCESS") {
                    if(contactObj != null && (contactObj.Account.Account_Status__c == 'Active' && contactObj.Account.RecordType.Name == 'Customer')){
                        if( contactObj != null && ( contactObj.Email != null && contactObj.FirstName!=null && contactObj.LastName!=null )){
                            if(contactObj != null && ( contactObj.Email != null && contactObj.Email.indexOf('birdeye')==-1)){
                                
                                helper.sendReferral(component, event, helper);
                            }
                            else{
                                component.set("v.errorMessage",'Referral is not allowed for email with birdeye.com.');
                                window.setTimeout(
                                    $A.getCallback(function() {
                                        $A.get("e.force:closeQuickAction").fire()
                                    }), 3000
                                );       
                                
                             
                                
                            }
                            
                        }
                        else{
                            component.set("v.errorMessage",'Contact\'s First Name, Last Name and Email is required to send Referral request.');
                            window.setTimeout(
                                $A.getCallback(function() {
                                    $A.get("e.force:closeQuickAction").fire()
                                }), 3000
                            );  
                            
                           
                            
                        }
                        
                    }
                    else{
                        component.set("v.errorMessage",'You can only send Referral to Active customer Account');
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
                        component.set("v.errorMessage",'Some Error has occured .Please Contact System Administrator'+errors);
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