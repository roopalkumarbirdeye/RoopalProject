({
    doInitHelper : function(component, event, helper){
        var action = component.get("c.getOppStage");
        action.setParams({
            "oppId":component.get("v.recordId")
        });
        
        action.setCallback(this, function(res){
            
            var state = res.getState();
            console.log(":: state :: "+state);
            
            if(state == "SUCCESS"){
                var objWrapp = res.getReturnValue();
                
                console.log(":: objWrapp :: "+JSON.stringify(objWrapp));
                component.set("v.fieldSetStageValues", objWrapp.listStageValues);
                component.set("v.profileName", objWrapp.profileName);
                var profileName = objWrapp.profileName;
                var stepName = objWrapp.stageValue;
                
                component.set("v.oppRec", objWrapp.opp);
                component.set("v.currentStage", stepName);
                component.set("v.stageValue", stepName);
                console.log(":: stepName :: "+stepName);
                
                component.set("v.markcurrentStage", stepName);

                
                var currentStage = component.get("v.currentStage");
                console.log(":: currentStage :: "+currentStage);
                
                this.getOpportunityFieldSetHelper(component, event, currentStage);
                this.handleClickHelper(component, event);
                if(stepName.includes("Closed")){
                    component.set("v.buttonName", "Select Closed Stage");
                    if(!profileName.includes("Admin")){
                        component.set("v.disabled", true);
                    }
                }else if(($A.util.isUndefined(currentStage) || $A.util.isEmpty(currentStage)) || currentStage == stepName){
                    component.set("v.buttonName", "Mark Stage as Complete");
                }else{
                    component.set("v.buttonName", "Mark as Current Stage");
                }
            }
        });
        $A.enqueueAction(action);
    },
    getOpportunityFieldSetHelper : function(component, event, stepName){
        console.log(':: getOpportunityFieldSetHelper stepName ::'+stepName);
        $A.get('e.force:refreshView').fire();
        var action = component.get("c.getFieldSetName");
        console.log(":: action :: "+action);
        action.setParams({
            "stageName": stepName,
            "recordId" : component.get("v.recordId")
        });
        
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log(":: state :: "+state);
            
            if(state == "SUCCESS"){
                
                //this.getStageValuesHelper(component, event);
                var fieldSet = res.getReturnValue();
                
                if(!($A.util.isUndefined(fieldSet) && $A.util.isEmpty(fieldSet))){
                    component.set("v.isKeyFields", true);
                }else{
                    component.set("v.isKeyFields", false);
                }
                console.log(":: getOpportunityFieldSetHelper fieldSet :: "+fieldSet);
                component.set("v.selectedfieldSet", fieldSet);
                var selectedfieldSet = component.get("v.selectedfieldSet");
                console.log("*********selectedfieldSet*******"+selectedfieldSet)
                this.getStageValuesHelper(component, event);

                component.set("v.showSpinner", false);
            }else if(state == "ERROR"){
                console.log(":: inside Else of helperChnageServiceType ::")
                component.set("v.fieldSetName", "");
                component.set("v.showSpinner", false);
            }
        });
        $A.enqueueAction(action);
    },
    updateOpportunityHelper : function(component, event, stagValue){
        
        console.log(":: stagValue :: "+stagValue);
        
        var action = component.get("c.updateOppStageValue"); 
        action.setParams({
            "stageName": stagValue,
            "oppId":component.get("v.recordId")
        });
        
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log(":: state :: "+state);
            
            if(state == "SUCCESS" && res.getReturnValue()==true){
                component.set("v.stageValue", stagValue);
                //Refresh view with updated values
                //$A.get('e.force:refreshView').fire();
                var currentStage = component.get("v.currentStage");
                console.log(":: currentStage :: "+currentStage);
                
                if(stagValue.includes("Closed")){
                    component.set("v.buttonName", "Select Closed Stage");
                }else if(($A.util.isUndefined(currentStage) || $A.util.isEmpty(currentStage)) || currentStage == stagValue){
                    component.set("v.buttonName", "Mark Stage as Complete");
                }else{
                    component.set("v.buttonName", "Mark as Current Stage");
                }
                
                var toastEvent = $A.get("e.force:showToast"); 
                toastEvent.setParams({ 
                    "title": "Success!", 
                    "message": "Record is successfully updated!", 
                    "type": "success" 
                }); 
                toastEvent.fire();
                component.set("v.showSpinner", false);
            }else{
                
             var toastEvent = $A.get("e.force:showToast"); 
                toastEvent.setParams({ 
                    "title": "Error!", 
                    "message": "Please complete keyfields of previous stage.", 
                    "type": "error" 
                }); 
                toastEvent.fire();  
                component.set("v.showSpinner", false);
            }    
        });
        $A.enqueueAction(action);
    },
    
    handleClickHelper : function(component, event){
        console.log(":: handleClickHelper toggle :: ");
        var iconName = component.get("v.iconName");
        var toggleText = component.find("text");
        //$A.util.toggleClass(toggleText, "toggle");
        if(iconName == "utility:down"){
            component.set("v.iconName", "utility:right");
            $A.util.addClass(toggleText, 'toggle');
        }else{
            component.set("v.iconName", "utility:down");
            $A.util.removeClass(toggleText, 'toggle');
        }
    },
    
    getStageValuesHelper : function(component, event){
        
        console.log(":: calling getStageValuesHelper :: ");
        var action = component.get("c.getOppStage");
        action.setParams({
            "oppId":component.get("v.recordId")
        });
        
        action.setCallback(this, function(res){
            
            var state = res.getState();
            console.log(":: statevalue-->> "+state);
            
            if(state == "SUCCESS"){
                var objWrapp = res.getReturnValue();
                
                console.log(":: objWrapp :: "+JSON.stringify(objWrapp));
                
                var stepName = objWrapp.stageValue;
                
                console.log(":: stepName getStageValuesHelper :: "+stepName);
                
                var currentStage = component.get("v.currentStage");
                //component.set("v.selectedfieldSet", currentStage);
                console.log(":: currentStage getStageValuesHelper :: "+currentStage);
                if(stepName.includes("Closed") && currentStage.includes("Closed")){
                    component.set("v.buttonName", "Select Closed Stage");
                }else if(($A.util.isUndefined(currentStage) || $A.util.isEmpty(currentStage)) || currentStage == stepName){
                    component.set("v.buttonName", "Mark Stage as Complete");
                }else{
                    component.set("v.buttonName", "Mark as Current Stage");
                }
                component.set("v.showSpinner", false);
            }else{
                component.set("v.showSpinner", false);
            }
        });
        $A.enqueueAction(action);
    },
    
    showSuccessToast : function(component, event, helper, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success Message',
            message: message,
            messageTemplate: 'Record {0} created! See it {1}!',
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'dismissible'
        });
        toastEvent.fire();
    },
    
    checkToReOpen : function(component, event, helper) {
        
        var action = component.get("c.getPreviousStageName");
        action.setParams({
            "oppId":component.get("v.recordId")
        });
        
        action.setCallback(this, function(response){
            
            var state = response.getState();
            console.log("---state-----",state);
            
            console.log('response.getReturnValue()',response.getReturnValue());
            if(state == "SUCCESS"){
                var wrapper = response.getReturnValue();
                if(wrapper.prevStage && wrapper.userTimeZone){
                    component.set("v.showReOpenButton", true);
                    component.set("v.prevStage", wrapper.prevStage);
                    component.set("v.userTimeZone", wrapper.userTimeZone);
                    
                }
                else{
                    component.set("v.showReOpenButton", false);
                    component.set("v.prevStage", "");
                    component.set("v.userTimeZone", "");
                }
            }
            else{
                console.log('response.getError()[0]',response.getError()[0]);
            }
        });
        $A.enqueueAction(action);
    }
})