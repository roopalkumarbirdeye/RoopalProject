({
    doInit : function (component, event, helper) {
        
        //helper.getStageValuesHelper(component, event, helper);
        var toggleText = component.find("text");
        $A.util.addClass(toggleText, 'toggle');
        helper.doInitHelper(component, event, helper);
    },
    handleComponentEvent : function (component, event, helper){
        //alert(" handleComponentEvent comp event...");
        component.find("recordEditor").reloadRecord(true);
    },
    
    handleSelect : function (component, event, helper){
        component.set("v.showSpinner", true);
        component.find("recordEditor").reloadRecord(true);
        var stepName = event.getParam("detail").value;
        console.log(":: handleSelect--stepName:: "+stepName);
        var currentRecord = component.get("v.record");
        var oppRec = component.get("v.oppRec");
        /*if(currentRecord.fields.StageName.value == 'Discovery' && stepName == 'Dead' && !currentRecord.fields.Demo_Held__c.value){
            console.log('----Reshow Demo Held------');
            component.set("v.currentStage", 'Discovery');
            component.set("v.isContactModalScreen", true);
            component.set("v.reShowDemoHeldComp", true);
            component.set("v.lostStage", stepName);
            component.set("v.showSpinner", false);
       		return;
        }  
        else if(currentRecord.fields.StageName.value == 'Qualify' && stepName == 'Dead' && !currentRecord.fields.Meeting_Held__c.value){
            console.log('----Reshow Disco Held------');
            component.set("v.currentStage", 'Qualify');
            component.set("v.isContactModalScreen", true);
            component.set("v.reShowDiscoHeldComp", true);
            component.set("v.lostStage", stepName);
            component.set("v.showSpinner", false);
       		return;
        }*/
        
        if(stepName !='Closed Lost'){
            component.set("v.showReOpenButton", false);
        }
	if(stepName =='Closed Lost' && oppRec.Payment_Status__c=='In progress'){
            
            component.set("v.isCloselostwarning", true);
        }
        
        component.set("v.currentStage", stepName);
        component.set("v.isViewWinLoss", true);
        //Calling Helper function to get Opportunity Field Set
        helper.getOpportunityFieldSetHelper(component, event, stepName);
    },
    closeLostWarning : function (component, event, helper) {
        component.set("v.isCloselostwarning", false);
    },
    cancelLostWarning : function (component, event, helper) {
        location.reload();
        component.set("v.isCloselostwarning", false);
    },
	
    handleClick : function (component, event, helper) {
        console.log(":: handleClick set icon name :: ");
        helper.handleClickHelper(component, event);
    },
    openModel: function(component, event, helper) {
        var buttonName = component.get("v.buttonName");
        
        console.log(":: buttonName :: "+buttonName);
        
        if(buttonName.includes("Close")){
            component.set("v.isOpen", true);
        }else{
            var currentStage = component.get("v.currentStage");
            helper.updateOpportunityHelper(component, event, currentStage);
            component.set("v.isOpen", false);
         }
     },
    
    closeModel: function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.isOpen", false);
    },
    
    updateOppAndClose: function(component, event, helper) {
        var stagValue = component.find("selectStage").get("v.value");
        helper.updateOpportunityHelper(component, event, stagValue);
        component.set("v.isOpen", false);
    },
    reloadRecord:function(component, event, helper) {
       component.find("recordEditor").reloadRecord(true);
    },
    handleSaveRecord: function(component, event, helper){
        component.set("v.showSpinner", true); 
        
        component.find("recordEditor").reloadRecord(true);
        
        var currentStage = component.get("v.currentStage");
        var profileName = component.get("v.profileName");
        var stagVal = currentStage;
        
        console.log(":: handleSaveRecord~currentStage :: "+currentStage);
        //console.log('authority'+component.get("v.simpleRecord.Authority_qualify__c"));
        
        var fieldSetStageValues = component.get("v.fieldSetStageValues");
        console.log(":: fieldSetStageValues length :: "+fieldSetStageValues.length);
        var index = fieldSetStageValues.indexOf(currentStage);
        var buttonName = component.get("v.buttonName");
        
        
        console.log(":: index :: "+index);
        console.log(":: buttonName :: "+buttonName);
        console.log(":: fieldSetStageValues :: "+fieldSetStageValues);
        console.log("next index value :: "+fieldSetStageValues[index+1]);
        
        if(!($A.util.isUndefined(currentStage) && $A.util.isEmpty(currentStage)) && currentStage.includes("Closed")){
            //component.set("v.buttonName", "Select Closed Stage");
            if(!($A.util.isUndefined(component.get("v.simpleRecord.StageName")) && $A.util.isEmpty(component.get("v.simpleRecord.StageName"))) && component.get("v.simpleRecord.StageName") != null){
                component.set("v.simpleRecord.StageName", currentStage);
            }else{
                component.set("v.showSpinner", false);
            }
        }else if(buttonName == "Mark as Current Stage"){
            //component.set("v.buttonName", "Mark Stage as Complete");
            if(!($A.util.isUndefined(component.get("v.simpleRecord.StageName")) && $A.util.isEmpty(component.get("v.simpleRecord.StageName"))) && component.get("v.simpleRecord.StageName") != null){
                component.set("v.simpleRecord.StageName", currentStage);
            }else{
                component.set("v.showSpinner", false);
            }
            console.log(":: Inside buttonName:: "+buttonName);
        }else if(buttonName == "Mark Stage as Complete"){
            console.log("inside Mark Stage as Complete:: ");
            stagVal = fieldSetStageValues[index+1];
            console.log(":: stagVal next :: "+stagVal)
            if(!($A.util.isUndefined(stagVal) && $A.util.isEmpty(stagVal)) && stagVal.includes("Closed")){
                //component.set("v.buttonName", "Select Closed Stage");
                if(!($A.util.isUndefined(component.get("v.simpleRecord.StageName")) && $A.util.isEmpty(component.get("v.simpleRecord.StageName"))) && component.get("v.simpleRecord.StageName") != null){
                    component.set("v.simpleRecord.StageName", stagVal);
                }else{
                    component.set("v.showSpinner", false);
                }
                //helper.getOpportunityFieldSetHelper(component, event, stagVal);
            }else{
                if(!($A.util.isUndefined(component.get("v.simpleRecord.StageName")) && $A.util.isEmpty(component.get("v.simpleRecord.StageName"))) && component.get("v.simpleRecord.StageName") != null){
                    component.set("v.simpleRecord.StageName", stagVal);
                }else{
                    component.set("v.showSpinner", false);
                }
                
            }
        }
        
        console.log(":: recordEditor :: "+component.find("recordEditor"));
        component.find("recordEditor").saveRecord($A.getCallback(function(saveResult) {
            //console.log(":: saveResult.error[0].fieldErrors :::"+saveResult.error[0].fieldErrors[0]); 
            console.log("::  saveResult.state 11122:: "+saveResult.state)
            if (saveResult.state === "SUCCESS" || saveResult.state === "DRAFT") {
                console.log("Save completed successfully."+saveResult.state);
                
                component.set("v.markcurrentStage", currentStage);
                console.log("::  markcurrentStage:: "+currentStage);

                //$A.get('e.force:refreshView').fire();


                if(!($A.util.isUndefined(currentStage) && $A.util.isEmpty(currentStage)) && currentStage.includes("Closed")){
                    component.set("v.buttonName", "Select Closed Stage");
                    var msg = "Opportunity has been moved to "+currentStage+" successfully.";
                    if(!profileName.includes("Admin")){
                        component.set("v.disabled", true);
                    }
                }else if(buttonName == "Mark Stage as Complete"){
                    var msg = "Opportunity has been moved to "+fieldSetStageValues[index+1]+" successfully.";
                }else{
                    var msg = "Opportunity has been moved to "+currentStage+" successfully.";
                }
                
                if(buttonName == "Mark as Current Stage"){
                    component.set("v.buttonName", "Mark Stage as Complete");
                }else if(buttonName == "Mark Stage as Complete"){
                    console.log("inside Mark Stage as Complete:: ");
                    console.log(":: stagVal next :: "+stagVal)
                    if(!($A.util.isUndefined(stagVal) && $A.util.isEmpty(stagVal)) && stagVal.includes("Closed")){
                        component.set("v.buttonName", "Select Closed Stage");
                        component.set("v.simpleRecord.StageName", stagVal);
                        if(!($A.util.isUndefined(profileName) && $A.util.isEmpty(profileName)) && !profileName.includes("Admin")){
                            component.set("v.disabled", true);
                        }
                        //helper.getOpportunityFieldSetHelper(component, event, stagVal);
                    }else{
                        component.set("v.simpleRecord.StageName", stagVal);  
                        component.set("v.currentStage", stagVal);
                        //helper.getOpportunityFieldSetHelper(component, event, stagVal); 
                    }
                }
                console.log("Calling getOpportunityFieldSetHelper to get fields ::");
                helper.getOpportunityFieldSetHelper(component, event, stagVal);
                helper.showSuccessToast(component, event, helper, msg);
                //$A.get('e.force:refreshView').fire();
                component.set("v.showSpinner", false);
            } else if (saveResult.state === "INCOMPLETE") {
                console.log("User is offline, device doesn't support drafts.");
            }else if (saveResult.state === "ERROR") {
                //console.log(":: error inside :: "+saveResult.error[0].fieldErrors[0].message)
                var errors='\n';
                
                for (var key in saveResult.error[0].fieldErrors) {
                    if (saveResult.error[0].fieldErrors.hasOwnProperty(key)) {
                        console.log(key + ': Key + saveResult.error[0]' + saveResult.error[0].fieldErrors[key][0].message);
                        errors=errors+saveResult.error[0].fieldErrors[key][0].fieldLabel+' : '+saveResult.error[0].fieldErrors[key][0].message+'\n';
                    }                    
                }
                
                for (var key in saveResult.error[0].pageErrors) {
                   
                        console.log(key + ': Key + saveResult.error[0]' + saveResult.error[0].pageErrors[key].message);
                        errors=errors+saveResult.error[0].pageErrors[key].message+'\n';
                                        
                }
                
                if(errors!=''){
                    console.log(":: errors :: "+errors);
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        "title": "You encountered some errors when trying to save this record\n", 
                        "message": errors, 
                        "type": "error",
                        "duration":' 5000',
                        "key": 'info_alt',
                        "mode": 'dismissible'
                    }); 
                    toastEvent.fire();                      
                }
                console.log('Problem saving record, error: ' + 
                            JSON.stringify(saveResult.error)); 
                component.set("v.showSpinner", false);
            }else{
                console.log('Unknown problem, state: ' + saveResult.state + ', error: ' + JSON.stringify(saveResult.error));
            }
        }));
        
    },
    
 /*   handleStageChange_Event : function (component, event, helper){
        component.set("v.showSpinner", true);
        component.set("v.isContactModalScreen", false);
        component.set("v.reShowDemoHeldComp", false);
        component.set("v.reShowDiscoHeldComp", false);
        var stepName = event.getParam("stage");
        
        component.set("v.currentStage", stepName);
        
        component.set("v.isViewWinLoss", true);
        //Calling Helper function to get Opportunity Field Set
        helper.getOpportunityFieldSetHelper(component, event, stepName);
    },*/
    handleOpportunity_ContactsEvnt : function(component, event, helper) {
        if(event.getParam("stage")){
            component.set("v.showSpinner", true);
            component.set("v.isContactModalScreen", false);
            component.set("v.reShowDemoHeldComp", false);
            component.set("v.reShowDiscoHeldComp", false);
            component.set("v.lostStage", "");
            var stepName = event.getParam("stage");
            
            component.set("v.currentStage", stepName);
            
            component.set("v.isViewWinLoss", true);
            //Calling Helper function to get Opportunity Field Set
            helper.getOpportunityFieldSetHelper(component, event, stepName);
        }
        else{
            component.set("v.isContactModalScreen", false);
            component.set("v.reShowDemoHeldComp", false);
            component.set("v.reShowDiscoHeldComp", false);
            component.set("v.lostStage", "");
        //    $A.get('e.force:refreshView').fire(); 
        	window.location.reload();
        }
         
    }, 
    
    handleRecordChange : function(component, event, helper) {
        var opportunity = component.get("v.record");
        var showReOpen = component.get("v.showReOpenButton");
        var currentStage = component.get("v.currentStage");
        
        if((opportunity && opportunity.fields) && opportunity.fields.StageName.value == 'Closed Lost' && (!currentStage || currentStage == 'Closed Lost') && opportunity.fields.Type.value == 'New Business'){
        	helper.checkToReOpen(component, event, helper);
            component.set("v.closeDate", opportunity.fields.CloseDate.value);
        }
        else{
            component.set("v.showReOpenButton", false);
            component.set("v.prevStage", "");
        }

	}
})