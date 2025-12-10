({
	doInit : function(component, event, helper) {
        helper.getCRMdetailHelper(component, event);
        helper.noTextingRegistration(component,event,helper);
		helper.getCPQData(component, event,'doinit');
	},
    
    handlechangeCRM: function (component, event, helper) {
        var selectedOptionValue = event.getParam("value");
        var selectedOptionId = component.get("v.mapofCRMNameId")[selectedOptionValue];
        component.set("v.crmId",selectedOptionId);
        helper.handleChangeCRMHelper(component, event, selectedOptionValue, selectedOptionId);
    },
    
    handleSave : function(component, event, helper) {
    	component.set("v.showSpinner",true);
        helper.onSaveImpDetails(component, event);
    },

    handleExit : function(component, event, helper) {
    $A.get("e.force:closeQuickAction").fire();
    },
    
    handleDlcTypeChange : function(component, event, helper){
        var selectedOptionValue = event.getParam("value");
        console.log('selectedOptionValue',selectedOptionValue);
        component.set("v.dlcType",selectedOptionValue);
    },
    
    handleBlur: function(component, event, helper){
        var selectedOptionValue = event.getSource().get("v.value");
        console.log('selectedOptionValue',selectedOptionValue);
        component.set("v.azbnNumber",selectedOptionValue);
    },
    
    closeModal : function(component, event, helper) {
        // Close the modal
        component.set("v.showContractModal", false);
    },
    
    sendDocument : function(component, event, helper){
        helper.sendDocusign(component, event);
    },
    
    sendSbWebFlowInfo : function (component, event, helper){
        var quoteId = component.get("v.recordId");
        component.set("v.showSpinner",true);
        var action = component.get("c.getCPQWrapper");
        action.setParams({
            "quoteId":quoteId
        });
        action.setCallback(this, function(res){
            var state = res.getState();           
            if(state === 'SUCCESS'){
                
                var cpqWrapper = JSON.parse(res.getReturnValue());
                component.set("v.cpqWrapper",cpqWrapper);
                component.set("v.oppId",cpqWrapper.objOpp.Id);
                
                var implAvlbl = cpqWrapper.objOpp.Implementation_Details_Stored__c;
                var businessContact = cpqWrapper.objOpp.Business_Contact__c;
                if (businessContact !== null && businessContact !== undefined)
                {
                    var businessContactAccount = cpqWrapper.objOpp.Business_Contact__r.AccountId;
                }
                var productsDemoed = cpqWrapper.objOpp.Prioritized_Requirements__c;
                var currentDocusignStatus = cpqWrapper.objOpp.Docusign_Status__c;
                var oppAccountId = cpqWrapper.objAcc.Id; 
                
                
                if (implAvlbl==false){
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "PLease fill the Implementation Details before sending the Contract");
                } else if(!($A.util.isUndefined(cpqWrapper.objOpp.Onboard_Status__c) || $A.util.isEmpty(cpqWrapper.objOpp.Onboard_Status__c)) && !($A.util.isUndefined(cpqWrapper.objOpp.Payment_Status__c) || $A.util.isEmpty(cpqWrapper.objOpp.Payment_Status__c) || cpqWrapper.objOpp.Payment_Status__c == 'Failed')){
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "Payment Status and Onboard status should be blank while processing the Payment");
                } else if(!($A.util.isUndefined(cpqWrapper.objOpp.Onboard_Status__c) || $A.util.isEmpty(cpqWrapper.objOpp.Onboard_Status__c))){
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "Onboard status should be blank while processing the Payment");
                } else if(!($A.util.isUndefined(cpqWrapper.objOpp.Payment_Status__c) || $A.util.isEmpty(cpqWrapper.objOpp.Payment_Status__c) || cpqWrapper.objOpp.Payment_Status__c == 'Failed')){
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "Payment Status should be blank while processing the Payment");
                } else if (businessContact === null || businessContact === undefined){
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "The Business Contact is missing on Opportunity. Please add the business contact on the Opportunity to Send Contract");
                } else if (productsDemoed === null || productsDemoed === undefined) {
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "Please fill in the Products Demoed under Key fields on Opportunity before sending the Contract");
                } else if (currentDocusignStatus === 'Sent' || currentDocusignStatus==='Completed') {
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "The Contract link has already been sent to the customer, Please refresh the page.");
                } else if(businessContactAccount !== oppAccountId)  {
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "Business Contact is related to different Account");   
                } else if(cpqWrapper.isPrimaryQuoteMismatch==true)  {
                    component.set("v.showSpinner",false);
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showErrorToast(component, event, "This quote is not marked as primary, please update the quote to primary.");
                }else {
                    helper.sendWebFlow(component, event, helper);
                }
            }
            else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts ' + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
            component.set("v.showSpinner",false);
        });
        $A.enqueueAction(action);
    },
    
})