({
    doInit : function(component, event, helper) { 
        
        var action = component.get("c.getCase");
        action.setParams({ caseId : component.get("v.recordId") 
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            var caseObj=response.getReturnValue();
            
            if (state === "SUCCESS") {
                
                if(caseObj.JIRA_Ticket_Created__c == '0'){
                    
               //     if(caseObj.Modules__c=null  || caseObj.modules=='undefined' || caseObj.Modules__c==''){
               		if(!caseObj.Modules__c){
                        window.setTimeout(
                            $A.getCallback(function() {
                                component.set("v.returnMessage","Please select Modules before creating JIRA Issue.");
                            }), 1000
                        );
                        window.setTimeout(
                            $A.getCallback(function() {
                                $A.get("e.force:closeQuickAction").fire()
                            }), 3000
                        );
                        
                    }
                    else{
                        component.set("v.isModalOpen", true);
                  	}
                    
                }
                else{
                    window.setTimeout(
                        $A.getCallback(function() {
                            component.set("v.returnMessage","JIRA Task already created");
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
                    			 component.set("v.returnMessage",response.getError());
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
    },
    
  	closeModal: function(component, event, helper) {
    	component.set("v.isModalOpen", false);
    	$A.get('e.force:refreshView').fire();
   },
  
	createTicket: function(component, event, helper) {
    	helper.createJira(component,event);
		window.setTimeout($A.getCallback(function() {
        	component.set("v.returnMessage","JIRA Task is created, please refresh the page");
            }), 1000);
                        
		window.setTimeout($A.getCallback(function() {
             $A.get("e.force:closeQuickAction").fire()
             }), 3000); 
       
      component.set("v.isModalOpen", false);
   }
    
    
})