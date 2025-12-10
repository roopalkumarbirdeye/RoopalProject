({
    doInit : function(component, event, helper){
        console.log('Do init markcurrentStage=='+component.get("v.markcurrentStage"));
        //Sent payment Link- Start
         // BIRDEYE-100480 SFDC:Automate a way to send payment link to clients
        //var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
       // component.set('v.today', today);
       //Sent payment Link- End
        
        helper.checkAccountNumberHelper(component, event, helper);
        helper.getCRMdetailHelper(component, event, helper);
        helper.showContract(component, event, helper);
        helper.checkRecordLevelAccess(component,event,helper);
        helper.noTextingRegistration(component,event,helper);
        //helper.syncOppandQuoteData(component,event,helper);
    },
    
    init: function (cmp) {
        
    },
    
    submitButton: function (cmp, event, helper) {

        /*var currentStage = cmp.get("v.currentStage");
        if(currentStage=='Discovery'){
            const fields = event.getParam('fields');
            var message = '';
            if(fields.Challenges__c=='' || fields.Challenges__c==null){
				message += ' Benefit: Customer Pain,';                
            }
            if(fields.Benefit_Attempts_to_fix__c=='' || fields.Benefit_Attempts_to_fix__c==null){
                message += ' Benefit: Attempts to fix,';
            }
            if(fields.Economic_Impact__c=='' || fields.Economic_Impact__c==null ){
                message += ' RoI: Quantified Cost of Pain,';
            }
            if(fields.ROI_Budget__c=='' || fields.ROI_Budget__c==null){
                message += ' RoI: Budget,';
            }
            if(fields.Personal_Priority__c=='' || fields.Personal_Priority__c==null ){
                message += ' Intent: Personal Priority/Critical event,';
            }
            if(fields.Intent_Timing__c=='' || fields.Intent_Timing__c==null ){
                message += ' Intent: Timing,';
            }
            if(fields.Decision_Process__c=='' || fields.Decision_Process__c==null){
                message += ' Decision Process,';
            }
            
            if(message!=''){
                event.preventDefault();
                message = message.substring(0, message.length - 1);
                message = 'Please enter value in required fields : '+message;
                var toastEvent = $A.get("e.force:showToast"); 
                toastEvent.setParams({ 
                    "message": message, 
                    "type": 'error' 
                }); 
                toastEvent.fire();
            }

        }*/
    },
    
    handleConfirmYes: function(component, event, helper) {
        component.set("v.showRenewCloseLostModal", false);
        component.set("v.confirmClosureOfRenewalOpp", true);
    },

    handleConfirmNo: function(component, event, helper) {
        component.set("v.showRenewCloseLostModal", false);
        component.set("v.isViewWinLoss",true);
    },
    
    handleLoad: function (component, event, helper) {
        component.find("stageNameid").set("v.value", component.get("v.currentStage"));
        component.find("stageNameid").set("v.disabled", true);
    },

    handleOnLoad: function (component, event, helper) {
        const fields = event.getParam('fields');
        console.log(fields);
        var opptype;
        if(component.get("v.objCommonWrap")!=null && component.get("v.objCommonWrap").objOpp!=null){
            opptype = component.get("v.objCommonWrap").objOpp.Type;
        }
        console.log('opptype :: '+opptype);
        if(component.get("v.currentStage") == 'Closed Lost' && opptype != null && opptype == 'Renewal'){
            helper.fetchChurnReasonPicklist(component);
            
            var action = component.get("c.getPrimaryChurnReasons");
            action.setParams({ oppId: component.get("v.recordId") });
            action.setCallback(this, function(response) {
                var state = response.getState();
                console.log('primaryChurnReasonValue ::' +state);
                if (state === "SUCCESS") {
                    var value = response.getReturnValue();
                    console.log('primaryChurnReasonValue ::' +value);
                    component.set("v.primaryChurnReasonValue", value);
                }
            });
            $A.enqueueAction(action);
        }
        //fields.LastName = 'My Custom Last Name'; // modify a field
        //cmp.find('myRecordForm').submit(fields);
    },
    
    winlossCancel: function (component, event, helper) {
        component.set("v.isViewWinLoss",true);
    },
    
    inlineStageEdit: function (component, event, helper) {
        var opptype;
        if(component.get("v.objCommonWrap")!=null && component.get("v.objCommonWrap").objOpp!=null){
            opptype = component.get("v.objCommonWrap").objOpp.Type;
        }
        console.log('opptype :: '+opptype);
        var fieldList = component.get("v.fieldsList");
        console.log('fieldList :: '+fieldList);
        if(component.get("v.currentStage") == 'Closed Lost' && opptype != null && opptype == 'Renewal'){
            var index = fieldList.indexOf('Primary_Churn_Reason__c');
            if (index > -1) {fieldList.splice(index, 1);}
            console.log('fieldsList (after removal) :: ', fieldList);
            component.set("v.fieldsList", fieldList);
        }
        component.set("v.isViewWinLoss",false);
    },

    /*submitWinloss: function (component, event, helper) {
        var isCpqRenewalAsIsopp = component.get("v.isCpqRenewalAsIs");
        var selectedfieldSet = component.get("v.selectedfieldSet");

        if(isCpqRenewalAsIsopp && selectedfieldSet.toLowerCase().includes('lost')){
            var isYesClicked = component.get("v.confirmClosureOfRenewalOpp");
            if(!isYesClicked){
                event.preventDefault();
                component.set("v.showRenewCloseLostModal", true); 
            }
        }
                                                        
        //component.set("v.showSpinner",true);
    },*/
    
    submitWinloss: function (component, event, helper) {
        var isCpqRenewalAsIsopp = component.get("v.isCpqRenewalAsIs");
        var selectedfieldSet = component.get("v.selectedfieldSet");
        var showPrimary = component.get("v.showPrimaryChurnReason");
        var currentOppStage = component.get("v.currentStage");
        var objWrap = component.get("v.objCommonWrap");
        var fieldList = component.get("v.fieldsList");
        var opptype;
        if(component.get("v.objCommonWrap")!=null && component.get("v.objCommonWrap").objOpp!=null){
            opptype = component.get("v.objCommonWrap").objOpp.Type;
        }
        if (showPrimary && currentOppStage == 'Closed Lost' && opptype == 'Renewal'){
           var primaryReason = component.find("primaryChurnReason").get("v.value");
            if (!primaryReason) {
                var churnReasonOptions = component.get("v.churnReasonOptions");
                primaryReason = churnReasonOptions[0].value;
                //event.preventDefault();
                //alert("Primary Churn Reason is required.");
                //return;
            }
            
            var fields = event.getParam("fields");
            fields.Primary_Churn_Reason__c = primaryReason;
            var formCmp = component.find("winLossRecordForm");
            if (formCmp) {formCmp.submit(fields);}
            
            var index = fieldList.indexOf('Primary_Churn_Reason__c');
            if (index > -1) {fieldList.splice(index, 1);}
            
            if (fieldList.indexOf('Primary_Churn_Reason__c') === -1) {
                fieldList.push('Primary_Churn_Reason__c');
            }
            component.set("v.fieldsList", fieldList);
        }else{
            var formCmp = component.find("winLossRecordForm");
            if (formCmp) {formCmp.submit(event.getParam("fields"));}
        }
       
        console.log('opptype :: '+opptype);
        
        // ✅ CPQ Renewal-as-is Confirmation Logic
        if (isCpqRenewalAsIsopp && selectedfieldSet && selectedfieldSet.toLowerCase().includes('lost')) {
            var isYesClicked = component.get("v.confirmClosureOfRenewalOpp");
            if (!isYesClicked) {
                event.preventDefault();
                component.set("v.showRenewCloseLostModal", true); 
                return;
            }
        }
    },
    
    showresell:function(component, event, helper){
       // alert('reseller');
        
    },
    
    //Modified by Naresh, To set field dependancy
    handlechangeCRM: function (component, event, helper) {
       // alert('i am in change');

        var items=[];
        var itemsVersion=[];
        var selectedOptionValue = event.getParam("value");
        var selectedOptionId = component.get("v.mapofCRMNameId")[selectedOptionValue];
        component.set("v.intType","");
        component.set("v.crmId",selectedOptionId);
        console.log('crmId : '+component.get("v.crmId"));
        var objCommonWrap=component.get("v.objCommonWrap");
        component.set("v.objCommonWrap.objAcc.Implementation_Plan__c","");

        helper.handleChangeCRMHelper(component, event, selectedOptionValue, selectedOptionId);
    },
    
    handleChange: function (cmp, event) {
        // This will contain the string of the "value" attribute of the selected option
        var selectedOptionValue = event.getParam("value");
    },
    
    convertoMultiLoca:function(component, event, helper){
        var objCommonWrap=component.get("v.objCommonWrap");
        
        /*New Change for placing Validation on recordtype*/
        //if(objCommonWrap.objOpp.Account_Segment__c=='Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation")
        if(objCommonWrap.objOpp.Account_Segment__c=='Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct - Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct - UpMarket' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation")
        {
                    var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                }
        
        //else if((objCommonWrap.objOpp.Account_Segment__c=='Mid Market' || objCommonWrap.objOpp.Account_Segment__c=='Enterprise') && objCommonWrap.objOpp.RecordType.Name!='Direct' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User"  && objCommonWrap.profileName != "Sales Operation")
    	else if((objCommonWrap.objOpp.Account_Segment__c=='Mid Market' || objCommonWrap.objOpp.Account_Segment__c=='Enterprise') && objCommonWrap.objOpp.RecordType.Name!='Direct - UpMarket'&& objCommonWrap.objOpp.RecordType.Name!='Direct - Small Business' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User"  && objCommonWrap.profileName != "Sales Operation")

        {
                    var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                    
                }else if(objCommonWrap.objOpp.Account_Segment__c=='Channel' && objCommonWrap.objOpp.RecordType.Name!='Channel' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                    var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                }
                /*New Change for placing Validation on recordtype*/

        
       else if(objCommonWrap.objOpp.Type=='Existing Business'){
            if(!objCommonWrap.activeContract){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        "message": 'There is no active Contract for this Account', 
                        "type": 'warning' 
                    }); 
                    toastEvent.fire();
                }
        }
        else{
            component.set("v.showConfirmConversion",true);
            component.set("v.showConfirmConversionBtn",true);
        }

     },
    
    handleConfirmConversionYes : function(component, event, helper) {
        console.log('Yes'); 
        helper.converttomultiloc(component, event, helper);
        //helper.submitforApprovalHelper(component, event);
        component.set('v.showConfirmConversion', false);
    },
     
    handleConfirmConversionNo : function(component, event, helper) {
        console.log('No');
        component.set('v.showConfirmConversion', false);
    },
 
    doSelectChange : function(component, event, helper) {
        var action = component.get("c.getFieldSetValues");
        var selectedObject = component.find('selectObject').get('v.value');
        console.log(":: selectedObject :: "+selectedObject);
        action.setParams({
            "sObjectName":selectedObject
        });
        
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log(":: state :: "+state);
            var response = res.getReturnValue();
            console.log(":: response :: "+response);
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var fieldsSetList = response;
                var listOptions = [];
                listOptions.push({
                    label : '--Select One--',
                    value : ''
                });
                for(var i=0; i < fieldsSetList.length; i++){
                    listOptions.push({
                        label : fieldsSetList[i].split('####')[1],
                        value : fieldsSetList[i].split('####')[0]
                    });
                }
                component.set('v.fieldSetList', listOptions);
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }else{
                
            }
        });
        
        $A.enqueueAction(action);
    },
    
    doFieldSetChange : function(component, event, helper) {
        console.log('markcurrentStage=='+component.get("v.markcurrentStage"));
        component.set("v.showEditSection", false);
        var selectedfieldSet = component.get("v.selectedfieldSet");
        var paymentFlow = component.get("v.smbSelfServeOpp");
        //alert("::selectedfieldSet;:"+selectedfieldSet);
        var oppId = component.get("v.recordId");
        console.log(":: selectedfieldSet :: "+selectedfieldSet); 
        console.log(":: oppId :: "+oppId); 
        if (selectedfieldSet.includes("Qualify") || selectedfieldSet.includes("Discovery") || selectedfieldSet.includes("Align") || selectedfieldSet.includes("Acceptance")){
            component.set("v.isCreateBusiness", true);
            component.set("v.ShowhideonStage",true);
        }
        else{
            component.set("v.isCreateBusiness", false);
        }
        
        if (selectedfieldSet.includes("Align"))
        {
            component.set("v.showProposalOnAcceptance", true);
            //component.set("v.showImplementationOnFinalize", false); 
        }
        
        if (selectedfieldSet.includes("Acceptance")){
            
            helper.showContract(component, event, helper);
            component.set("v.showProposalOnAcceptance", true);
            component.set("v.showGenerateDoc", false);
        }
        else {
            //component.set("v.showProposalOnAcceptance", false);
        }
        
        if (selectedfieldSet.includes("Negotiate")){
            component.set("v.isCreateBusiness", true);
            component.set("v.ShowhideonStage",false);
            helper.showContract(component, event, helper);
            component.set("v.showGenerateDoc", true);
            component.set("v.showProposalOnAcceptance", false);
        }
        else{
            component.set("v.showGenerateDoc", false);
        }

        if(selectedfieldSet.includes("Finalize"))
        {
            component.set("v.showPaymentAction",true);
            if(selectedfieldSet != 'Direct_SMB_Finalize')
            {
                component.set("v.showImplementationOnFinalize", true);
            }
            
        }
        else
        {            
         component.set("v.showPaymentAction",false);
         component.set("v.showImplementationOnFinalize", false);
        }
        
        if (selectedfieldSet=='Direct_SMB_Align')
        {
            helper.showContract(component, event, helper);
            component.set("v.showGenerateDoc", true);
            component.set("v.showProposalOnAcceptance", false);
            component.set("v.showImplementationOnFinalize", true);
            //component.set("v.showProposalOnAcceptance", true);
        }
        
        if (selectedfieldSet.includes("Won"))
        {
          component.set("v.showImplementationOnFinalize", false);
        }
        
        if (selectedfieldSet.includes("Lost"))
        {
          component.set("v.showImplementationOnFinalize", false);
        }
        
        if (selectedfieldSet.includes("Dead"))
        {
          component.set("v.showImplementationOnFinalize", false);
        }
        
        if (selectedfieldSet.includes("Direct_SMB") && !selectedfieldSet.includes ('Direct_SMB_Finalize'))
        {
            component.set("v.showConGenButton",false);
        }
        
        if (selectedfieldSet == 'Direct_SMB_Finalize' && paymentFlow)
        {
            component.set("v.showConGenButton",true); 
        }
        
        /*Changes done to generate contract for closed won web checkout opps*/
        if (selectedfieldSet == 'Direct_SMB_Closed_Won' && paymentFlow)
        {
            component.set("v.showConGenButton",true); 
        }
        /*Changes done to generate contract for closed won web checkout opps*/
        
        
        var action = component.get("c.getFieldSetMember");  
        //action.setStorable();
        action.setParams({
            "objectName":"Opportunity",
            "fieldSetName":selectedfieldSet,
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            var state = res.getState(); 
            console.log(":: state :: "+state);
            var response = res.getReturnValue();
            console.log(":: response 11:: "+response);
            if(!($A.util.isUndefined(response) || $A.util.isEmpty(response))){
                //alert(response);
                console.log('value of wrapper'+component.get("v.objCommonWrap"));
                var opptype = '';
                if(component.get("v.objCommonWrap")!=null && component.get("v.objCommonWrap").objOpp!=null){
                    opptype = component.get("v.objCommonWrap").objOpp.Type;
                }
                if(opptype!='Renewal' && selectedfieldSet.includes("Closed_Lost")){
                    if(response.indexOf('Account_Update__c')>=0){
                        response.splice(response.indexOf('Account_Update__c'), 1);
                    }
                    //BIRDEYE-112323
                 /*   if(response.indexOf('Termination_Notes__c')>=0){
                        response.splice(response.indexOf('Termination_Notes__c'), 1);
                    } */
                    
                }

                //BIRD-66710
                if(opptype == 'New Business'){
                    if(response.indexOf('Primary_Churn_Reason__c')>=0){
                        response.splice(response.indexOf('Primary_Churn_Reason__c'), 1);
                    }
                    if(response.indexOf('Secondary_Churn_Reason__c')>=0){
                        response.splice(response.indexOf('Secondary_Churn_Reason__c'), 1);
                    }
                }
                
                if (opptype === 'Renewal' && selectedfieldSet.includes("Closed_Lost")) {
                    if (response.indexOf('Primary_Churn_Reason__c') === -1) {
                        response.push('Primary_Churn_Reason__c');
                    }
                }
                
                component.set("v.fieldsList", response);
                component.set("v.showEditSection", true);
                component.set("v.noKeyFields", false);
            }else{
                component.set("v.noKeyFields", true);
                component.set("v.showEditSection", false);
            }
            
            console.log(":: fieldsList :: "+component.get("v.fieldsList"));
            
        });
        
        $A.enqueueAction(action);
    },
	
    handlePress : function(component, event, helper){
        var objectName = component.get('v.sObjectName');
        //alert(JSON.stringify(objectName));
        helper.onUpserObject(component, event, helper);
    },
    myAction : function(component, event, helper){
        component.set("v.showSpinner",false);
        component.set("v.isViewWinLoss",true);
        var toastEvent = $A.get("e.force:showToast"); 
        toastEvent.setParams({
            "title": "Success!", 
            "message": "Opportunity has been updated successfully!", 
            "type": "success" 
        }); 
        toastEvent.fire();
        
        var cmpEvent = component.getEvent("cmpEvent");
        //alert("firing event..."+cmpEvent);
        cmpEvent.fire();
        //alert("::ReloadRecord :: ");
        
        var selectedfieldSet = component.get("v.selectedfieldSet");

        if(selectedfieldSet=='Direct_SMB_Align')
        {
            var fields = event.getParam("fields");
            var fieldValue  = fields.Prioritized_Requirements__c.value;
            component.set("v.productsDemoed",fieldValue);
        }
    },
    submitAccountForm : function(component, event, helper){
        console.log('In submitAccountForm --> ');
        event.preventDefault();               
        const fields = event.getParam('fields');
        let ABN = fields['ABN_NZBN_VAT_Number__c'];
        console.log('value --> '+fields['ABN_NZBN_VAT_Number__c']);
        console.log('fields --> '+JSON.stringify(fields));
        var regExp = /[a-zA-Z]/g;
        var testString = "john";
        var toastEvent = $A.get("e.force:showToast"); 
            
        if(regExp.test(ABN)){
            toastEvent.setParams({
                "title": "Error!", 
                "message": "ABN Number can not have alphabets", 
                "type": "error" 
            }); 
            toastEvent.fire();    
        }
        else if(ABN.length != 11){
            toastEvent.setParams({
                "title": "Error!", 
                "message": "ABN Number should be 11 digits", 
                "type": "error" 
            }); 
            toastEvent.fire();    
        }
        
            else if (!($A.util.isUndefined(ABN) && $A.util.isEmpty(ABN)) && (ABN==='11-1111111' || ABN==='00-0000000'))
            {
                toastEvent.setParams({
                    "title": "Error!", 
                    "message": "Please enter a valid Business/Tax Registration Number", 
                    "type": "error" 
                }); 
                toastEvent.fire();
            }
                else{
                    component.find('accountForm').submit(fields);
                }
    },
    handleError : function(component, event, helper){
       var toastEvent = $A.get("e.force:showToast"); 
        var errorMessages='';
        if(event.getParam('output')['errors'][0]){
            errorMessages = event.getParam('output')['errors'][0]['message'];
        }else if(event.getParam('output').fieldErrors){
            const fieldErrors = event.getParam('output').fieldErrors;
            const fieldErrorsKey = Object.keys(fieldErrors);
            errorMessages = fieldErrors[fieldErrorsKey[0]][0].message;
            
        }
        toastEvent.setParams({ 
            "message": errorMessages, 
            "type": 'error' 
        }); 
        toastEvent.fire();
        
        /*component.find('notifLib').showToast({
            "title": "Error!", 
            "message": errorMessages, 
            "type": "error" 
        });*/ 
     //   toastEvent.fire();
        
       // var cmpEvent = component.getEvent("cmpEvent");
        //alert("firing event..."+cmpEvent);
       // cmpEvent.fire();
        //alert("::ReloadRecord :: ");
    },
    
    setMode : function(component, event, helper){
        //alert("set mode pp...");
        component.set("v.mode", "edit");
    },
    
    showModal : function(component, event, helper){
        helper.checkContactHelper(component, event, helper);

    },
    closeModel : function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.showCB", false);
    },
    
   /* approvalRequest : function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.showApproval", true);
    },
    updateAccAndClose : function(component, event, helper){
        console.log(":: calling updateAccAndClose :: ");
        var validate = helper.validateInputHelper(component, event);
        console.log(":: validate . :: JS :: "+validate);
        if(!validate){
            component.set("v.showSpinner", true);
            //helper.helperGetAccount(component, event, helper);
        }else{
            component.set("v.showSpinner", false);
            /*var toastEvent = $A.get("e.force:showToast"); 
            toastEvent.setParams({ 
                "title": "Error!", 
                "message": "Required fields are missing", 
                "type": "Error" 
            }); 
            toastEvent.fire();
        }
     },*/
    changeLocation : function(component, event, helper){
        var selLocation = component.find("selLocation").get("v.value");
        console.log(":: selLocation :: "+selLocation);
        component.set("v.currentLocation", selLocation);
    },
    launchFlow : function(component, event, helper){
        component.set("v.launchOrderFlow", true);
    },
      checkApprovalStausHelper : function(component, event){
        // alert('After');
        var oppId = component.get("v.recordId");
        component.set("v.OpportunitId",oppId);
        var action = component.get("c.checkContractStatus");
        
        action.setParams({
            "oppId":oppId
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                
                var response = res.getReturnValue();
                var objCommonWrap = component.get("v.objCommonWrap");
                
                component.set("v.ApprovalStatus",response);
                if(component.get("v.ApprovalStatus")=="In Progress"){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": 'Opportunity is already in Approval !Please recall Approval Process if you want change plan', 
                        "type": 'warning' 
                    }); 
                    toastEvent.fire();
                    
                }
                /*New Change for placing Validation on recordtype*/
                
                //else if(objCommonWrap.objOpp.Account_Segment__c=='Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager'  && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                else if(objCommonWrap.objOpp.Account_Segment__c=='Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct - UpMarket' && objCommonWrap.objOpp.RecordType.Name!='Direct - Small Business' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager'  && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }
                    
                //else if((objCommonWrap.objOpp.Account_Segment__c=='Mid Market' || objCommonWrap.objOpp.Account_Segment__c=='Enterprise') && objCommonWrap.objOpp.RecordType.Name!='Direct' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                else if((objCommonWrap.objOpp.Account_Segment__c=='Mid Market' || objCommonWrap.objOpp.Account_Segment__c=='Enterprise') && objCommonWrap.objOpp.RecordType.Name!='Direct - UpMarket' && objCommonWrap.objOpp.RecordType.Name!='Direct - Small Business' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){

                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                    }else if(objCommonWrap.objOpp.Account_Segment__c=='Channel' && objCommonWrap.objOpp.RecordType.Name!='Channel' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                            var toastEvent = $A.get("e.force:showToast"); 
                            toastEvent.setParams({ 
                                "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                                "type": 'error' 
                            }); 
                            toastEvent.fire();
                        }
                /*New Change for placing Validation on recordtype*/
                
                            else{
                                //   var objCommonWrap = component.get("v.objCommonWrap");
                                
                                if(!($A.util.isUndefined(objCommonWrap.objAcc.AccountNumber) && $A.util.isEmpty(objCommonWrap.objAcc.AccountNumber)) && component.get("v.recordTypeName")!="Channel"){
                                    
                                    window.location.href ="/apex/LaunchSelectProducts?"+"id="+component.get("v.recordId");
                                }else if(!($A.util.isUndefined(objCommonWrap.objAcc.AccountNumber) && $A.util.isEmpty(objCommonWrap.objAcc.AccountNumber)) && component.get("v.recordTypeName")=="Channel"){
                                    //alert('Reseller Flow');
                                    window.location.href ="/apex/LaunchResellerFlow?"+"id="+component.get("v.recordId");
                                }else{
                                    var errMsg = "Please Create business before launching select product";
                                    helper.showErrorToast(component, event, errMsg);
                                }
                            }
            }
            else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }
                else if(state ==='ERROR'){
                    
                }
        });
        $A.enqueueAction(action);
        
    },

    selectProduct : function(component, event, helper){
        /* Change starts for Reactivation  */
		var objCommonWrap=component.get("v.objCommonWrap");
        //alert(":: objCommonWrap.objAcc.Account_Status__c :: "+objCommonWrap.objAcc.Account_Status__c);
        if(objCommonWrap.objOpp.Type == 'New Business' && objCommonWrap.objOpp.Upsell_Type__c=='Reactivation' && objCommonWrap.objAcc.Account_Status__c=='Inactive'){//part changes condition added #BIRDEYE-113448
			component.set("v.showReactivationDialog",true);
            component.set("v.showReactivationDialogMsg","You can only select a plan on demo accounts, would you like to activate this account ?");
			component.set("v.showConfirmReactivationBtn",true);
            return;
		}
        /* Change ends  for Reactivation  */
        var a = component.get('c.checkApprovalStausHelper');
        $A.enqueueAction(a);

        /*  if(component.get("v.ApprovalStatus")=="In Progress"){
            var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                           // "title": warning, 
                            "message": 'Opportunity is already in Approval,Please recall Approval Process if you want change plan', 
                            "type": 'warning' 
                        }); 
                        toastEvent.fire();
            //alert('Opportunity is already in Approval !Please recall Approval Process if you want change plan');
        }
        //if(component.get("v.approverStatus")=="In Progress" || component.get("v.approverStatus")=="Approved"){
        else{
            var objCommonWrap = component.get("v.objCommonWrap");
            
            if(!($A.util.isUndefined(objCommonWrap.objAcc.AccountNumber) && $A.util.isEmpty(objCommonWrap.objAcc.AccountNumber)) && component.get("v.recordTypeName")!="Channel"){
                window.location.href ="/apex/LaunchSelectProducts?"+"id="+component.get("v.recordId");
            }
            else if(!($A.util.isUndefined(objCommonWrap.objAcc.AccountNumber) && $A.util.isEmpty(objCommonWrap.objAcc.AccountNumber)) && component.get("v.recordTypeName")=="Channel"){
                //alert('Reseller Flow');
                window.location.href ="/apex/LaunchResellerProducts?"+"id="+component.get("v.recordId");
            }
            else{
                var errMsg = "Please Create business before launching select product";
                helper.showErrorToast(component, event, errMsg);
            }
        }
        //window.open("/apex/LaunchSelectProducts?"+"id="+component.get("v.recordId"));
        //component.set("v.launchProdSelect", true);*/
    },

    // This function will launch Upsell Flow
    upsellProduct : function(component, event, helper){

        var oppId = component.get("v.recordId");
        var action = component.get("c.checkAccountNumber");
        
        action.setParams({
            "oppId":oppId
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                component.set("v.objCommonWrap", response);
                
                var objCommonWrap = component.get("v.objCommonWrap");
                //alert('objCommonWrap.activeResellerBilling :: '+response.activeResellerBilling);
               //alert(":: objCommonWrap.serviceContractPMode :: "+objCommonWrap.serviceContractPMode);
               
             /*   if(objCommonWrap.noContract){
                      var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": 'There is no active Service Contract for this Account', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }
                else if(!objCommonWrap.activeContract  && ( objCommonWrap.objOpp.Type=='Existing Business' || (objCommonWrap.objOpp.RecordType.Name=='Channel' && objCommonWrap.objOpp.Type=='Renewal'))){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": 'There is no active Service Contract for this Account', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }*/
               
              /*  if(!objCommonWrap.activeContract){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": 'There is no active Service Contract for this Account', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }*/
               if(!objCommonWrap.activeResellerBilling && objCommonWrap.objOpp.RecordType.Name=='Channel'){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": 'There is no active Reseller Billing for this Account', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }/*else if(objCommonWrap.serviceContractQty <= 0 && objCommonWrap.objOpp.Account_Segment__c!='Channel' ){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": $A.get("$Label.c.Upsell_Next_Qty_error_message"), 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }else if(objCommonWrap.serviceContractMRR <= 0 ){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": $A.get("$Label.c.Upsell_MRR_error_message"), 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }else if(($A.util.isUndefined(objCommonWrap.serviceContractPMode) || $A.util.isEmpty(objCommonWrap.serviceContractPMode))){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({
                        // "title": warning, 
                        "message": $A.get("$Label.c.Upsell_PaymentMode_error_message"), 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }else if(!($A.util.isUndefined(objCommonWrap.serviceContractPMode) || $A.util.isEmpty(objCommonWrap.serviceContractPMode)) && (objCommonWrap.serviceContractPMode == "Manual Invoice" && ($A.util.isUndefined(objCommonWrap.serviceContractPTerm) || $A.util.isEmpty(objCommonWrap.serviceContractPTerm)))){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({
                        // "title": warning, 
                        "message": $A.get("$Label.c.Upsell_PaymentTerm_error_message"), 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }*/else if(objCommonWrap.contractApprovalStatus=='In Progress'){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        // "title": warning, 
                        "message": 'Opportunity is already in Approval !Please recall Approval Process if you want change plan', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                }
               /*New Change for placing Validation on recordtype*/
               //else if(objCommonWrap.objOpp.Account_Segment__c=='Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
              else if(objCommonWrap.objOpp.Account_Segment__c=='Small Business' && objCommonWrap.objOpp.RecordType.Name!='Direct - UpMarket' && objCommonWrap.objOpp.RecordType.Name!='Direct - Small Business' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){

                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                }
                  
                //else if((objCommonWrap.objOpp.Account_Segment__c=='Mid Market' || objCommonWrap.objOpp.Account_Segment__c=='Enterprise') && objCommonWrap.objOpp.RecordType.Name!='Direct' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                    
                else if((objCommonWrap.objOpp.Account_Segment__c=='Mid Market' || objCommonWrap.objOpp.Account_Segment__c=='Enterprise') && objCommonWrap.objOpp.RecordType.Name!='Direct - UpMarket' && objCommonWrap.objOpp.RecordType.Name!='Direct - Small Business' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){    
                    var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                }else if(objCommonWrap.objOpp.Account_Segment__c=='Channel' && objCommonWrap.objOpp.RecordType.Name!='Channel' && objCommonWrap.profileName!='System Administrator' && objCommonWrap.profileName!='Support Manager' && objCommonWrap.profileName!='CSM Support User' && objCommonWrap.profileName!='Standard Support User'  && objCommonWrap.profileName!='Onboard Support Rep' && objCommonWrap.profileName!='Channel CSM Support Manager' && objCommonWrap.profileName != "Advanced Support User" && objCommonWrap.profileName != "Sales Operation"){
                    var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                }
              /*New Change for placing Validation on recordtype*/
                
                    else{
                        console.log(":: launching upsellProduct objCommonWrap :: "+objCommonWrap);
                        if(!($A.util.isUndefined(objCommonWrap.objOpp.Business_Contact__c) && $A.util.isEmpty(objCommonWrap.objOpp.Business_Contact__c))){
                            if(!($A.util.isUndefined(objCommonWrap.objAcc.AccountNumber) && $A.util.isEmpty(objCommonWrap.objAcc.AccountNumber))){
                                if(objCommonWrap.objOpp.RecordType.Name=='Channel' && objCommonWrap.objOpp.Type=='Existing Business'){
                                    //Put validation to check Active Service Contract And Active Reseller Billing data before launch Reseller Upsell
                                    
                                    window.location.href ="/apex/LaunchResellerUpsellFlow?"+"id="+component.get("v.recordId");
                                }else if(objCommonWrap.objOpp.Type=='Renewal' && objCommonWrap.objOpp.RecordType.Name=='Channel'){
                                    window.location.href ="/apex/LaunchResellerRenewalFlow?"+"id="+component.get("v.recordId");
                                }
                                    else if(objCommonWrap.objOpp.Type=='Renewal'){
                                        window.location.href ="/apex/LaunchRenewProducts?"+"id="+component.get("v.recordId");
                                    }
                                        else{
                                            window.location.href ="/apex/LaunchUpsellProducts?"+"id="+component.get("v.recordId");
                                        }
                            }else{
                                var errMsg = "Please Create business before launching upsell product";
                                helper.showErrorToast(component, event, errMsg);
                            }
                        }else{
                            var errMsg = "Please select business contact before launching upsell product";
                            helper.showErrorToast(component, event, errMsg);
                        }
                    }
            }
            else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        $A.enqueueAction(action);
    },
    
   generateProposal : function(component, event, helper){
        
        var oppId = component.get("v.recordId");
        console.log(":: oppId ::"+oppId);
        
        var action = component.get("c.getOpportunityDetails");
        action.setParams({
            "oppId":oppId,
            "callType": 'generateProposal'
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log("::  state :: "+state)
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var oppWraper = res.getReturnValue();
                
                component.set("v.generateProposalWrapper",oppWraper);
                
                var isLaunch = false;
                var inProgress = false;
                var approvalStatus = oppWraper.objOpp.Contract_Approval_Status__c;
                
                if((approvalStatus == 'Approved' || approvalStatus == 'Pre Approved')){
                    isLaunch = true;
                }else if(approvalStatus == 'In Progress'){
                    inProgress = true;
                    isLaunch = false;
                    helper.showErrorToast(component, event, "This  Opportunity is submitted for approval, please contact to approver");
                }else if((($A.util.isUndefined(approvalStatus) || $A.util.isEmpty(approvalStatus))|| approvalStatus == 'Rejected')){
                    inProgress = true;
                    isLaunch = false;
                    helper.showErrorToast(component, event, "This Opportunity is not approved, Please submit it for approval");
                }
                
                
             /*   if(oppWraper.objOpp.Type=='Renewal' && oppWraper.objServiceContract.Status=='Expired' && oppWraper.objOpp.Upsell_Billing_Type__c=='Immediately'){
                    helper.showErrorToast(component, event, "As Contract End date is in the past, please modify plan and select Start Date to be equal to Contract End Date instead of Immediately to proceed sending the contract/proposal");
                } */
            //    else{
                    if(isLaunch){
                        helper.validateBefore(component, event,helper,'generateProposal');
                        
                    }else if(!isLaunch && !inProgress){
                        //alert("Opportunity should be approved, before document generation");
                        helper.showErrorToast(component, event, "Opportunity should be approved, before document generation");
                    }
           //     }
                
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        $A.enqueueAction(action);
    },    
    generateProposalQuote : function(component, event, helper){
        
        var oppId = component.get("v.recordId");
        console.log(":: oppId ::"+oppId);
        
        var action = component.get("c.getOpportunityDetails");
        action.setParams({
            "oppId":oppId,
            "callType": 'generateProposal'
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log("::  state :: "+state)
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var oppWraper = res.getReturnValue();
                
                component.set("v.generateProposalWrapper",oppWraper);
                
                var isLaunch = false;
                var inProgress = false;
                var approvalStatus = oppWraper.objOpp.Contract_Approval_Status__c;
                var primaryQuoteid = oppWraper.objOpp.SBQQ__PrimaryQuote__c;
                
                if((approvalStatus == 'Approved' || approvalStatus == 'Pre Approved')){
                    isLaunch = true;
                }else if(approvalStatus == 'In Progress'){
                    inProgress = true;
                    isLaunch = false;
                    helper.showErrorToast(component, event, "This  Opportunity is submitted for approval, please contact to approver");
                }else if((($A.util.isUndefined(approvalStatus) || $A.util.isEmpty(approvalStatus))|| approvalStatus == 'Rejected')){
                    inProgress = true;
                    isLaunch = false;
                    helper.showErrorToast(component, event, "This Opportunity is not approved, Please submit it for approval");
                }
                
                
            /*    if(oppWraper.objOpp.Type=='Renewal' && oppWraper.objServiceContract.Status=='Expired' && oppWraper.objOpp.Upsell_Billing_Type__c=='Immediately'){
                    helper.showErrorToast(component, event, "As Contract End date is in the past, please modify plan and select Start Date to be equal to Contract End Date instead of Immediately to proceed sending the contract/proposal");
                } */
           //     else{
                    if(isLaunch){
                        var findChildComp=component.find('sendProposalforCPQId');
                       findChildComp.auraCmpCall(primaryQuoteid);
                       // helper.validateBefore(component, event,helper,'generateProposal');
                        
                    }else if(!isLaunch && !inProgress){
                        //alert("Opportunity should be approved, before document generation");
                        helper.showErrorToast(component, event, "Opportunity should be approved, before document generation");
                    }
           //     }
                
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        $A.enqueueAction(action);
    }, 
    sendDocument : function(component, event, helper){
        //window.open("/apex/LaunchSelectProducts?"+"oppId="+component.get("v.recordId"));
        //component.set("v.launchSendDoc", true);
        console.log(":: sendDocument ::");
        component.set("v.showContractModal", false);
        
        var oppId = component.get("v.recordId");
        console.log(":: oppId ::"+oppId);
        var action = component.get("c.getOpportunityDetails");
        action.setParams({
            "oppId":oppId,
            "callType": 'sendDocument'
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log("::  state :: "+state)
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var oppWraper = res.getReturnValue();
                component.set("v.generateProposalWrapper",oppWraper);
                if(oppWraper.objOpp.Manual_Contract__c==true){
                    if(!(oppWraper.objOpp.Manual_Contract_Status__c =='Approved' || oppWraper.objOpp.Manual_Contract_Status__c =='Resolved')){
                    	helper.showErrorToast(component, event, "This is manual Contract opportunity.Please make sure the Deal support request for manual contract associated to this opportunity is Approved and add Final updated document");
                    }else{
                        helper.callManualContract(component, event);
                    }
                    
                }else{
                    if(oppWraper.isValidationFailed == true){
                        helper.showErrorToast(component, event, oppWraper.message);
                    }else{
                        console.log(":: oppWraper :: "+JSON.stringify(oppWraper));
                        var newDat = new Date();
                        var isLaunch = false;
                        var inProgress = false;
                        var approvalStatus = oppWraper.objOpp.Contract_Approval_Status__c;
                        console.log(":::: oppWraper.templateId_NKS:::: "+oppWraper.templateId);
                        
                        //BIRDEYE-125472 - Automation for Opp field - Reason for Non-Annual Billing - Start
                        var reasonAnnualBilling = oppWraper.objOpp.Reason_for_Non_Annual_Billing__c;
                        var opportunnitytype = oppWraper.objOpp.Type;
                        var opptySalesSegment = oppWraper.objOpp.Opportunity_Sales_Segment__c;
                        var billingFrequency = oppWraper.objOpp.Billing_Frequency__c;
                        
                        //BIRD-22947-Sushant Bug Fix-Start
                        var businessContact = oppWraper.objOpp.Business_Contact__c;
                        if (businessContact !== null && businessContact !== undefined)
                        {
                           var businessContactAccount = oppWraper.objOpp.Business_Contact__r.AccountId;
                        }
                        var oppAccountId = oppWraper.objAcc.Id;
                        
                        if(businessContactAccount !== oppAccountId)
                        {
                            helper.showErrorToast(component, event, "Business Contact is related to different Account");   
                        	isLaunch = false; 
                            inProgress = true;
                        }
                        //BIRD-22947-Sushant Bug Fix-End
                        
                        else if (($A.util.isUndefined(reasonAnnualBilling) || $A.util.isEmpty(reasonAnnualBilling)) && opportunnitytype=='New Business' && opptySalesSegment != 'Channel' && billingFrequency != 'Annual')
                        {
                            helper.showErrorToast(component, event, "Before sending for Contract , give the reason for non-annual billing");
                            isLaunch = false; 
                            inProgress = true;
                        }
                        //BIRDEYE-125472 - Automation for Opp field - Reason for Non-Annual Billing - End
                        
                        else if((approvalStatus == 'Approved' || approvalStatus == 'Pre Approved')){
                            isLaunch = true;
                        }else if(approvalStatus == 'In Progress'){
                            inProgress = true;
                            isLaunch = false;
                            //alert('This is Opportunity is submitted for approval, please contact to approver');
                            helper.showErrorToast(component, event, "This  Opportunity is submitted for approval, please contact to approver");
                        }else if((($A.util.isUndefined(approvalStatus) || $A.util.isEmpty(approvalStatus))|| approvalStatus == 'Rejected')){
                            inProgress = true;
                            isLaunch = false;
                            helper.showErrorToast(component, event, "This Opportunity is not approved, Please submit it for approval");
                            
                        }
                        
                        console.log(":: isLaunch :: "+isLaunch);
                        var todayDate = $A.localizationService.formatDate(new Date().toUTCString(), "YYYY-MM-DD");
                        var dateContractValue = oppWraper.objOpp.Contract_Start_Date__c;
                        var contractEndDate = oppWraper.objOpp.Account.Current_Contract_End_Date__c;
                        
                        
                      /*  if(oppWraper.objOpp.Type=='Renewal' && oppWraper.objServiceContract.Status=='Expired' && oppWraper.objOpp.Upsell_Billing_Type__c=='Immediately'){
                            helper.showErrorToast(component, event, "As Contract End date is in the past, please modify plan and select Start Date to be equal to Contract End Date instead of Immediately to proceed sending the contract/proposal");
                        }*/
                        if((oppWraper.objOpp.Type=='Renewal' || oppWraper.objOpp.Type=='Existing Business') && oppWraper.objOpp.Account.Auto_Renew__c == true && ( oppWraper.objOpp.Upsell_Billing_Type__c=='Next Billing Date' || oppWraper.objOpp.Upsell_Billing_Type__c=='Contract End Date') && dateContractValue<todayDate){
                            helper.showErrorToast(component, event, "Start date has passed, please modify plan to update the start date.");
                        }else if((oppWraper.objOpp.Type=='Renewal' || oppWraper.objOpp.Type=='Existing Business') && oppWraper.objOpp.Account.Auto_Renew__c == false && ((oppWraper.objOpp.Upsell_Billing_Type__c=='Next Billing Date' && dateContractValue<todayDate) || (oppWraper.objOpp.Upsell_Billing_Type__c=='Immediately' && contractEndDate<todayDate ))){
                            helper.showErrorToast(component, event, "Start date has passed, please modify plan to update the start date.");
                        }
                            else{
                                if(isLaunch){
                                    helper.validateBefore(component, event,helper,'sendDocument');
                                }else if(!isLaunch && !inProgress){
                                    //alert("Opportunity should be approved, before document generation");
                                    helper.showErrorToast(component, event, "Opportunity should be approved, before document generation");
                                }
                            }
                    }
                }
                
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        $A.enqueueAction(action);
    },
   /* closeSendDoc : function(component, event, helper) {
        component.set("v.launchSendDoc", false);
    },
    sendForDocuSign : function(component, event, helper) {
        helper.helperSendForDocuSign(component, event, helper);
    },*/
    scheduleOnboard : function(component, event, helper) {
        

        var objCommonWrap = component.get("v.objCommonWrap");
        var impDetailsAvl = true;
		console.log(objCommonWrap.objAcc.Id);
        console.log(objCommonWrap.businessContactAccount);
        if(objCommonWrap.objAcc.Id!=objCommonWrap.businessContactAccount){
           impDetailsAvl = false; 
            helper.showErrorToast(component, event, "Business Contact is related to different Account.");
        }
        else{
                    helper.validateBefore(component, event,helper,'scheduleOnboard');

        }
        
       /* if(($A.util.isUndefined(objCommonWrap.objAcc.CRM__c)) && $A.util.isEmpty(objCommonWrap.objAcc.CRM__c)){
        console.log('CRM-->Type'+JSON.stringify(objCommonWrap.objAcc.CRM__c));

            impDetailsAvl = false;
            //alert("Implementation Details are missing, Please enter CRM name");
            helper.showErrorToast(component, event, "Implementation Details  are missing, please enter CRM name. You can find the Implementation Details Section under Acceptance Sales Path");
        }
        else if(($A.util.isUndefined(objCommonWrap.objAcc.Implementation_Type__c)) && $A.util.isEmpty(objCommonWrap.objAcc.Implementation_Type__c)){
            console.log('test-->Type=='+JSON.stringify(objCommonWrap.objAcc.Implementation_Type__c));

            impDetailsAvl = false;
            helper.showErrorToast(component, event, "Implementation details are missing, please enter Implementation Type");
        }
        
        if(impDetailsAvl){
            var urlTolaunch = "http://demo-biilling-new.birdeye.com:8080/billing/bizapp/onboarding?opportunityId="+component.get("v.recordId");
            //var urlTolaunch = "http://billingui.birdeye.com/billing/bizapp/onboarding?opportunityId="+component.get("v.recordId");
            console.log(component.get("v.recordId"));
            window.open(urlTolaunch);
        }*/
    },
    
    sendForRecurly : function(component, event, helper){
        component.set("v.billingSelectedOption",'');
        component.set("v.childLocationName",'');
        var oppId = component.get("v.OpportunitId");
        var objCommonWrap = component.get("v.objCommonWrap");
        if(objCommonWrap.hasPilotManualContract && objCommonWrap.objOpp.Opportunity_Sales_Segment__c == 'Channel'){
            helper.showErrorToast(component, event, "This is Channel Pilot Opp. Please work with Billing team via case to process billing manually");
       		return;
        }
		var actionForTiering = component.get("c.checkRecutlySubAddOnsBeforePayment");
        actionForTiering.setParams({
            "oppId":oppId,
        });
        actionForTiering.setCallback(this, function(respT){
			var state = respT.getState();
            console.log("::  state :: "+state)
            if(state === 'SUCCESS'){
                var returnRespT = respT.getReturnValue();
				console.log('returnRespT ' + JSON.stringify(returnRespT));
                if(returnRespT){
                    helper.showErrorToast(component, event, "Automated payment is not possible in this case.Please create a billing case for manual ordering process");
                }else{
					console.log('before sendForRecurlyHelper ');
					helper.sendForRecurlyHelper(component, event,helper);
				}
			}
		});
        $A.enqueueAction(actionForTiering);
    },
    //BIRDEYE-100480 -SFDC:Automate a way to send payment link to clients
    opencontactforpayment: function(component, event, helper){
        helper.validateBefore(component, event,helper,'sendPaymentLink');
        //component.set("v.ShowContactforpayment", true);
   },
    onSaveImpDetails : function(component, event, helper){

        component.set("v.showSpinner", true);
        var accountdata = component.get("v.objCommonWrap.objAcc");
        var clientName = component.find("crmName").get("v.value");
        var clientId = component.get("v.crmId");
        var intType = component.find("intType").get("v.value");
        var OpportunitId = component.get("v.OpportunitId");
        var selectedVersion = component.find("selectedVersion").get("v.value");
        var selectedRecord = component.get("v.selectedLookUpRecord");
        var versionOption = component.get("v.versionOption");
        var intgerationOption = component.get("v.intgerationOption");
        var website=component.find("website").get("v.value");
        //var expectedCheckin=component.get("v.objCommonWrap.objAcc.Number_of_New_Customers_Month__c");
        
        var expectedCheckin=component.get("v.chekingExpected");
        var desiredOutCome=component.find("desiredOutCome").get("v.value");
        var Industry = component.get("v.objCommonWrap.objAcc.Industry");
        //Tradeshow change
        var LeadSource =component.get("v.objCommonWrap.objOpp.LeadSource");
        var campaignSource = component.get("v.objCommonWrap.objOpp.Lead_Campaign__c"); 
         // BIRDEYE-91867 -Bypass the channel record type from Implementation Details validation
        var Recordtype =component.get("v.objCommonWrap.objOpp.RecordType.Name");
        console.log(":: Recordtype change :: "+component.get("v.objCommonWrap.objOpp.RecordType.Name"));
        console.log(":: Tradeshow change :: "+component.get("v.objCommonWrap.objOpp.LeadSource"));
        var crmOther='';
        var implementationPlan='';
        //var billingSystem = component.find("billingSystem").get("v.value");
        //var paymentSystem = component.find("paymentSystem").get("v.value");
        var validABN = true;
        var opptyType =component.get("v.objCommonWrap.objOpp.Type");
        var salesSegment = component.get("v.objCommonWrap.objOpp.Opportunity_Sales_Segment__c");
        
        
        
        
        if(intType=='Manual Check-in' || intType=='Google Sheet' || intType=='Manual Excel Upload'){
            implementationPlan=component.find("implementationPlan").get("v.value");
        }
                  //  alert('CRM Name'+clientName);

        if(clientName=='Others'){
             crmOther=component.find("crmOther").get("v.value");
          //  alert('CRM Other'+crmOther);
        }
        //alert('implement type'+intType);
        var validationCheck = true;
        // BIRDEYE-91867 -Bypass the channel record type from Implementation Details validation
        if(Recordtype != 'Channel'){
        if(($A.util.isUndefined(desiredOutCome) || $A.util.isEmpty(desiredOutCome))){
            validationCheck = false;	
            helper.showErrorToast(component, event, "Please enter Desired Outcome");
        }

        else if(!(opptyType=='Existing Business' && salesSegment != 'Small Business') && Industry =='Dental' && ($A.util.isUndefined(expectedCheckin) || $A.util.isEmpty(expectedCheckin))){
            validationCheck = false;	
            helper.showErrorToast(component, event, "Please enter New Patients Every Month");
        }
         else if(!(opptyType=='Existing Business' && salesSegment != 'Small Business') && Industry !='Dental' && ($A.util.isUndefined(expectedCheckin) || $A.util.isEmpty(expectedCheckin))){
            validationCheck = false;	
            helper.showErrorToast(component, event, "Please enter New Customer Every Month");
        }

       else if(($A.util.isUndefined(clientName) && $A.util.isEmpty(clientName)) || clientName == "--None--"){
            validationCheck = false;
            helper.showErrorToast(component, event, "Please select CRM Name");
        }else if(intgerationOption.length >=2 && (($A.util.isUndefined(intType) || $A.util.isEmpty(intType)) || intType == "--None--")){
            validationCheck = false;
            helper.showErrorToast(component, event, "Please select Integration Type");
        }else if(campaignSource != 'tradeshow' && versionOption.length >= 2 && (($A.util.isUndefined(selectedVersion) || $A.util.isEmpty(selectedVersion)) || selectedVersion == "--None--")){
            validationCheck = false;
            helper.showErrorToast(component, event, "Please select CRM Version");
        }
        else if((intType=='Manual Check-in' || intType=='Google Sheet' || intType=='Manual Excel Upload') && ($A.util.isUndefined(implementationPlan) || $A.util.isEmpty(implementationPlan))){
            validationCheck = false;
            helper.showErrorToast(component, event, "Please enter Onboarding Plan");
            }

        else if(clientName=='Others' && ($A.util.isUndefined(crmOther) || $A.util.isEmpty(crmOther))){
            validationCheck = false;	
            helper.showErrorToast(component, event, "Please enter Crm(Other)");
        }
        else if($A.util.isUndefined(website) || $A.util.isEmpty(website)){
            validationCheck = false;	
            helper.showErrorToast(component, event, "Please enter Website");

        }
 		
        /*else if ($A.util.isUndefined(billingSystem) || $A.util.isEmpty(billingSystem))
            {
                validationCheck = false;
                helper.showErrorToast(component, event, "Please enter Billing System Details");
            }
            
                else if ($A.util.isUndefined(paymentSystem) || $A.util.isEmpty(paymentSystem))
                {
                    validationCheck = false;
                    helper.showErrorToast(component, event, "Please enter Payment System Details");
                } */
            
                    else if (!($A.util.isUndefined(accountdata.ABN_NZBN_VAT_Number__c) && $A.util.isEmpty(accountdata.ABN_NZBN_VAT_Number__c)) && (accountdata.ABN_NZBN_VAT_Number__c==='11-1111111' || accountdata.ABN_NZBN_VAT_Number__c==='00-0000000'))
                    {
                        validationCheck = false;
                        validABN = false;
                        helper.showErrorToast(component, event, "Please enter a valid Business/Tax Registration Number");
                    }
                    
                    else if(!($A.util.isUndefined(accountdata.ABN_NZBN_VAT_Number__c) || $A.util.isEmpty(accountdata.ABN_NZBN_VAT_Number__c))){
                    validationCheck = false;
                    var controlAuraInputIds = ["ABN_NZBN_VAT"];
                    var allValid = controlAuraInputIds.reduce(function (isValidSoFar, controlAuraId) {
                        var inputCmp = component.find(controlAuraId);
                        if(!$A.util.isUndefined(inputCmp)){
                            if(inputCmp.length>0){
                                var isvalidcheck = true;
                                for(var i=0; i<inputCmp.length; i++){
                                    inputCmp[i].reportValidity();
                                    console.log('inputCmp[i].label'+inputCmp[i].get("v.label"));
                                    if((isValidSoFar && inputCmp[i].checkValidity()) ==false ){
                                        isvalidcheck= false;
                                    }
                                }
                                return isvalidcheck;
                            }else{
                                inputCmp.reportValidity();
                                return isValidSoFar && inputCmp.checkValidity(); 
                            }
                        }else{
                            return true;
                        }
                    }, true);
                    if (allValid && validABN) {
                        validationCheck = true;
                    }
                }else if (!($A.util.isUndefined(accountdata.No_Texting_Registration__c) || $A.util.isEmpty(accountdata.No_Texting_Registration__c)))
                {
                    if(accountdata.No_Texting_Registration__c=='EIN' || accountdata.No_Texting_Registration__c=='CBN'){
                        validationCheck = false;
                    	helper.showErrorToast(component, event, "Please enter Business/Tax Registration Number");
                    }
                }
        }
        console.log(":: validationCheck :: "+validationCheck);
        if(validationCheck == true){
			
           var action = component.get("c.saveImplementationDetails");
            action.setParams({
                "clientName":clientName,
                "clientId":clientId,
                "intType":intType,
                "selectedVersion":selectedVersion,
                "selectedRecord":selectedRecord.Id,
                "oppId":OpportunitId,
                "expectedCheckin":expectedCheckin,
                "implementationPlan":implementationPlan,
                "website":website,
                "crmOther":crmOther,
                "desiredOutCome":desiredOutCome,
                /*"paymentSystem":paymentSystem,
                "billingSystem":billingSystem,*/
                "accountdata" :accountdata
                /*"contractType":contractType*/
            });
            
            action.setCallback(this, function(res){
                var state = res.getState();
                console.log(":: state :: "+state);
                var response = res.getReturnValue();
                console.log(":: response :: "+response);
                if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                    var msg = "Implementation Details are saved successfully";
                    helper.showSuccessToast(component, event, msg);
                    component.set("v.isImpEditable", false);
                    component.set("v.showSpinner", false);
                    component.set("v.nameEditMode", false);
                    
                    component.set("v.crmName", clientName);
                    component.set("v.crmId", clientId);
                    component.set("v.crmVersion", selectedVersion);
                    component.set("v.intType", intType);
                    component.set("v.implAdvisor", selectedRecord.Name);
                    //component.set("v.paymentSystem",paymentSystem);
                    //component.set("v.billingSystem",billingSystem);
                    helper.checkAccountNumberHelper(component, event, helper);
                    helper.getCRMdetailHelper(component, event, helper);
                    
                    if (Recordtype==='Direct - Small Business' && opptyType==='New Business')
                    {
                       window.location.reload();
                    }
                    
                }else if(state==='INCOMPLETE'){
                    console.log('User is Offline System does not support drafts '
                                + JSON.stringify(res.getError()));
                }else if(state ==='ERROR'){
                    //var errMsg = "Something went wrong, Please contact to system admin";
                    var errMsg = res.getError()[0].message;
                    helper.showErrorToast(component, event, errMsg);
                    component.set("v.showSpinner", false);
                }else{
                    
                }
            });
            $A.enqueueAction(action);
        
    }
		else if(validationCheck == false){
            component.set("v.showSpinner", false);
        }
        
    },
    
    onCancelImpDetails : function(component,event,helper){
    	component.set("v.isImpEditable", false);
    	component.set("v.showSpinner", false);
   	    component.set("v.nameEditMode", false);
        
    },
    inlineEditName : function(component,event,helper){
        component.set("v.nameEditMode", true);
        var selectedOptionValue = component.get("v.objCommonWrap.objAcc.CRM_Detail__r.Name");
        var selectedOptionId = component.get("v.objCommonWrap.objAcc.CRM_Detail__c");
        var crmVersionValue = component.get("v.objCommonWrap.objAcc.CRM_Version__c");
        var integrationValue = component.get("v.objCommonWrap.objAcc.Integration_Type__c");
        //var billingSystem = component.get("v.objCommonWrap.objOpp.Billing_System__c");
        //var paymentSystem = component.get("v.objCommonWrap.objOpp.Payment_System__c");
        //var billingSystem = component.get("v.objCommonWrap.objAcc.Billing_System_Acc__c");
        //var paymentSystem = component.get("v.objCommonWrap.objAcc.Payment_System_Acc__c");
        var onboardCall = component.get("v.objCommonWrap.objAcc.Onboard_Scheduled_For__c");

        
        var web=component.get("v.objCommonWrap.objAcc.Website");
        var desi=component.get("v.objCommonWrap.objAcc.Desired_Outcome__c");
        var expectedCheckin=component.get("v.objCommonWrap.objAcc.Number_of_New_Customers_Month__c");
        
        component.set("v.chekingExpected",expectedCheckin);
        component.set("v.website",web);
        component.set("v.desiredOutCome",desi);

        component.set("v.crmName",selectedOptionValue);
        component.set("v.crmId",selectedOptionId);
        console.log('selectedOptionValue : '+selectedOptionValue);
        component.set("v.implementationPlan",component.get("v.objCommonWrap.objAcc.Implementation_Plan__c"));
        component.set("v.crmVersion",crmVersionValue);
        component.set("v.intType",integrationValue);
        //component.set("v.paymentSystem",paymentSystem);
        //component.set("v.billingSystem",billingSystem);
        component.set("v.onboardCall",onboardCall);

        

        console.log(":: edit plan :: "+selectedOptionValue);
        helper.handleChangeCRMHelper(component, event, selectedOptionValue, selectedOptionId);
    },
    
    handleConfirmDialogYes : function(component, event, helper) {
        console.log('handleConfirmDialogYes :: Yes'); 
        
        var validationCheck = true;
        var clientName = component.get("v.objCommonWrap.objAcc.CRM_Detail__c");
         var clientName = component.get("v.objCommonWrap.objAcc.CRM_Detail__c");
        var opportunityType = component.get("v.objCommonWrap.objOpp.Type");
        //var lowqality =component.get("v.objCommonWrap.objOpp.Low_Quality_Deals__c");
         var birdeyeEntity =component.get("v.objCommonWrap.objAcc.Birdeye_Entity__c");
		var opportunitySalesSegment = component.get("v.objCommonWrap.objOpp.Opportunity_Sales_Segment__c"); 
        
        if((($A.util.isUndefined(clientName) && $A.util.isEmpty(clientName)) || clientName == "--None--") && opportunityType=='New Business' && opportunitySalesSegment=='Small Business'){
            validationCheck = false;
            helper.showErrorToast(component, event, "Please fill Implementation Details before submitting the Opportunity for Approval");
                  component.set('v.showConfirmDialog', false);
              }
        
        if (validationCheck) 
        {
            helper.submitforApprovalHelper(component, event);
            setTimeout(function(){ component.set('v.showConfirmDialog', false); }, 3000);  
        } 
    },
     
    handleConfirmDialogNo : function(component, event, helper) {
        console.log('No');
        component.set('v.showConfirmDialog', false);
    },
    handleReactivationYes : function(component, event, helper) {
        console.log('Inside Yes');        
        helper.callRestoreHelper(component, event);
        setTimeout(function(){ component.set('v.showReactivationDialog', false); }, 3000);
    },
     
    handleReactivationNo : function(component, event, helper) {
        console.log('Inside No');
        component.set('v.showReactivationDialog', false);
    },
    submitforApproval: function(component, event,helper){
        
        var oppId = component.get("v.recordId");

         var action = component.get("c.getOpportunityDetails");
        action.setParams({
            "oppId":oppId,
            "callType": 'submitforApproval'
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log("::  state :: "+state)
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var oppWraper = res.getReturnValue();
                console.log(":: oppWraper :: "+JSON.stringify(oppWraper));
                
                var isLaunch = false;
                var inProgress = false;
                var approvalStatus = oppWraper.objOpp.Contract_Approval_Status__c;
                var levelofapproval=oppWraper.objOpp.Levels_of_approval_Needed__c;
                //alert('Level of Approver'+levelofapproval);
                component.set('v.showConfirmDialog',true);
                component.set('v.showConfirmDialogBtn',false);

 				//BIRDEYE-125472 - Automation for Opp field - Reason for Non-Annual Billing - Start
				var reasonAnnualBilling = oppWraper.objOpp.Reason_for_Non_Annual_Billing__c;
				var opportunnitytype = oppWraper.objOpp.Type;
                var opptySalesSegment = oppWraper.objOpp.Opportunity_Sales_Segment__c;
                var billingFrequency = oppWraper.objOpp.Billing_Frequency__c;
                var partnerClientLocation = oppWraper.objAcc.Partner_s_Clients_Locations__c;
                
                var solutionEngineer = oppWraper.objOpp.Solution_Engineer__c;
                var solutionEngineerNotes = oppWraper.objOpp.Solution_Engineer_Note__c;
               
                if(opportunnitytype=='New Business' && (opptySalesSegment=='Commercial' || opptySalesSegment=='Enterprise' || opptySalesSegment=='Channel')){
                    
                    if ( $A.util.isUndefined(solutionEngineer)){
                        component.set('v.showConfirmDialog',false);
                        console.log('Please Fill Solution Engineer On Opportunity.');
                        helper.showErrorToast(component, event, "Please Fill Solution Engineer On Opportunity.");
                    }
                    if (!$A.util.isUndefined(solutionEngineer) && $A.util.isUndefined(solutionEngineerNotes)){
                        component.set('v.showConfirmDialog',false);
                        console.log('Please get pre-sales review done by OB/SE team');
                        helper.showErrorToast(component, event, "Please get pre-sales review done by OB/SE team");  
                    }
                    
                }
                
		if (($A.util.isUndefined(partnerClientLocation) || $A.util.isEmpty(partnerClientLocation)) && opptySalesSegment=='Channel' && opportunnitytype=='New Business')
                {
                    component.set('v.showConfirmDialog',false);
                    console.log('Partner’s Clients Locations is required to submit this Opportunity for Approval');
                    helper.showErrorToast(component, event, "Partner’s Clients Locations is required to submit this Opportunity for Approval");  
                }
                
                if (($A.util.isUndefined(reasonAnnualBilling) || $A.util.isEmpty(reasonAnnualBilling)) && opportunnitytype=='New Business' && opptySalesSegment != 'Channel' && billingFrequency != 'Annual')
                {
                    var errMsg = "Before submitting for approval, give the reason for non-annual billing";
                    helper.showErrorToast(component, event, errMsg);
                    component.set('v.showConfirmDialog',false); 
                }
                //BIRDEYE-125472 - Automation for Opp field - Reason for Non-Annual Billing - End
                
                if($A.util.isUndefined(levelofapproval) || $A.util.isEmpty(levelofapproval)){
                    component.set('v.showConfirmDialogMsg','No Approval Required');
                    setTimeout(function(){ component.set('v.showConfirmDialog', false); }, 3000);
                }
                else{
              
                if(approvalStatus == 'Approved'){
                  component.set('v.showConfirmDialogMsg','This Opportunity is already Approved.');
                  setTimeout(function(){ component.set('v.showConfirmDialog', false); }, 3000);
                }
              else if(approvalStatus == 'In Progress'){
                    component.set('v.showConfirmDialogMsg','This Opportunity is already submitted for approval, please contact approver.');
              	    setTimeout(function(){ component.set('v.showConfirmDialog', false); }, 3000);  
              }
               else if(approvalStatus == 'Pre Approved'){
                      component.set('v.showConfirmDialogMsg','No approval required for this Opportunity.');
 					  setTimeout(function(){ component.set('v.showConfirmDialog', false); }, 3000);
                  }
                
             else if(($A.util.isUndefined(approvalStatus) || $A.util.isEmpty(approvalStatus))|| approvalStatus == 'Rejected'){                 
                 component.set('v.showConfirmDialogMsg','This Opportunity is not approved, Do you want to submit it for approval?');
                 component.set('v.showConfirmDialogBtn', true);
                  
                }
              }
            }
            else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        $A.enqueueAction(action);
    },
    editImpDetails : function(component, event, helper) {
        component.set("v.isImpEditable", true);
        var selectedOptionValue = component.get("v.objCommonWrap.objAcc.Implementation_Plan__c");
        console.log(":: edit plan :: "+selectedOptionValue);
        helper.handleChangeCRMHelper(component, event, selectedOptionValue);
    },
    
    //BIRDEYE-100480
    //  BIRDEYE-104596-Ability to send multiple payment links->Salesforce
    getpaymentupdate : function(component, event) {
        // var event = component.getEvent("cmpEvent"); 
     //  component.set("v.DisablepaymentLink", true);
//fire the event    
  //  event.fire();
         
    },
    /*--- contact popup -----*/
    
    closeContactModel: function(component, event, helper) {
        //window.location.reload();
        component.set("v.isContactModalScreen", false);
        component.set("v.lostStage", "");
        if(component.get("v.reShowDemoHeldComp") || component.get("v.reShowDiscoHeldComp")){
            component.set("v.showSpinner",true);
            window.location.reload();
        } 
    },
    saveContactRows: function(component, event, helper) {
        var oppContactComponent = component.find("OppContactId");
        var message = oppContactComponent.oppContactComponentMethod();
    },
    
    SALVPApprovalResponse: function(component, event, helper) {
        var OppSALVPFormId = component.find("OppSALVPFormId");
        var message = OppSALVPFormId.saveSALVPApproval();
    },
    
 /*   handleOpportunity_ContactsEvnt : function(component, event, helper) {
        window.location.reload();       
    }, */
    discoHeldAction: function(component, event, helper) {
        component.set("v.isContactModalScreen", true);
    },
    SQLVPApproval: function(component, event, helper) {
        component.set("v.confirmSQLScreen", true);
    },
    cancelSQLApproval: function(component, event, helper) {
        component.set("v.confirmSQLScreen", false);
    },
    SALVPApproval: function(component, event, helper) {
        
        helper.oppSALVPdata(component, event,'VPApproval');
        component.set("v.confirmSQLScreen", false);
    },
    ViewSALVPApproval: function(component, event, helper) {
		helper.helperValidSALUser(component, event);
        //component.set("v.viewSalesVPApproval", true);
    },
    
    closeSalesVPApproval: function(component, event, helper) {
		//helper.oppSALVPApproval(component, event);
        component.set("v.viewSalesVPApproval", false);
    },
    
    demoHeldAction: function(component, event, helper) {
	
	    var oppWrap = component.get("v.objCommonWrap");
        var currentStage = component.get("v.currentStage");
        
		if(oppWrap.objOpp.Type=='New Business' && 
           (oppWrap.objOpp.Opportunity_Sales_Segment__c=='Small Business' || oppWrap.objOpp.Opportunity_Sales_Segment__c=='Mid Market') && currentStage=='Discovery'){
			helper.oppSALVPdata(component, event,'demoHeld');
		}else{
			component.set("v.isContactModalScreen", true);
		}
    },

    demoApprovalAction: function(component, event, helper) {
        
        helper.sendForDemoApprovalValidation(component, event);
        
    },
    
    
    /*--- contact popup End -----*/
    
    openModal : function(component, event, helper) {
		component.set("v.isModalOpenForReOpenOpp", true);
	}, 
    reOpenOpp : function(component, event, helper) {
        helper.reOpenOpportunity(component, event, helper);
	},
    closeModal: function(component, event, helper) {
    	component.set("v.isModalOpenForReOpenOpp", false);

   },
    
    submitPatnerClientForm : function(component, event, helper){
        component.set("v.showSpinner", true);
        console.log('In submitPatnerClientForm --> ');
        event.preventDefault();               
        const fields = event.getParam('fields');
        let partnerClientField = fields['Partner_s_Clients_Locations__c'];
        var partnerValue;
        
        if($A.util.isUndefined(partnerClientField) || $A.util.isEmpty(partnerClientField)){
            partnerValue = 8;
        }
        else {
            partnerValue = partnerClientField;
        }
        var approvalStatus = component.get("v.objCommonWrap").objOpp.Contract_Approval_Status__c;
        console.log('value --> '+fields['Partner_s_Clients_Locations__c']);
        console.log('fields --> '+JSON.stringify(fields));
        var regExp = /[a-zA-Z]/g;
        var testString = "john";
        var objCommonWrap=component.get("v.objCommonWrap"); 
        var toastEvent = $A.get("e.force:showToast"); 
            
        if(regExp.test(partnerClientField)){
            toastEvent.setParams({
                "title": "Error!", 
                "message": "Partner Client Location can not have alphabets", 
                "type": "error" 
            }); 
            toastEvent.fire();
            component.set("v.showSpinner", false);
        }
        else if (approvalStatus=='In Progress') {
            toastEvent.setParams({
                "title": "Error!", 
                "message": "Partner Client Location cannot be modified while the Opportunity is in Approvals. Please recall the approval to update the locations.", 
                "type": "error" 
            }); 
            toastEvent.fire();
            component.set("v.showSpinner", false);
        }
        else{
            
            var action = component.get("c.updateApprovalsOnPartnerClientChange");
            
            action.setParams({
                "oppId":objCommonWrap.objOpp.Id,
                "partnerClientLocation":partnerValue
            });
            
            action.setCallback(this, function(res){
                
                var state = res.getState();
                if(state === 'SUCCESS' || state === 'DRAFT'){
					component.set("v.showSpinner", false);
                }
                
                else if(state==='INCOMPLETE'){
                    console.log('User is Offline System does not support drafts '
                                + JSON.stringify(response.getError()));
                }
                    else if(state ==='ERROR'){
                        
                    }
                 component.find('partnerClientForm').submit(fields);
                component.set("v.showSpinner", false);
                $A.get('e.force:refreshView').fire();
                //window.location.reload();
                
            });
            $A.enqueueAction(action);
        }
    },
    
    refreshSubmitForm : function(component, event, helper){
        
	       $A.get('e.force:refreshView').fire(); 
    },
    
    submitAccEmployeeFields : function(component, event, helper){
        
        component.set("v.showSpinner", true);
        console.log('In submitAccEmployeeFields --> ');
        event.preventDefault();               
        const fields = event.getParam('fields');
        let employeeCount = fields['NumberOfEmployees'];

        var regExp = /[a-zA-Z]/g;
        var testString = "john";
        var objCommonWrap=component.get("v.objCommonWrap"); 
        var toastEvent = $A.get("e.force:showToast"); 
        
        if(regExp.test(employeeCount)){
            toastEvent.setParams({
                "title": "Error!", 
                "message": "Number of Employees cannot have alphabets", 
                "type": "error" 
            }); 
            toastEvent.fire();
            component.set("v.showSpinner", false);
        }
        
        else if ($A.util.isUndefined(employeeCount) || $A.util.isEmpty(employeeCount))
        {
            toastEvent.setParams({
                "title": "Error!", 
                "message": "Number of Employees cannot be blank", 
                "type": "error" 
            }); 
            toastEvent.fire();
            component.set("v.showSpinner", false); 
        }
        
        else if (!($A.util.isUndefined(employeeCount) && $A.util.isEmpty(employeeCount)) && employeeCount<=0 )
        {
           toastEvent.setParams({
                "title": "Error!", 
                "message": "Number of Employees should be greater than 0", 
                "type": "error" 
            }); 
            toastEvent.fire();
            component.set("v.showSpinner", false); 
        }
        
            else
            {
                component.find('employeeCountForm').submit(fields);
                component.set("v.showSpinner", false);
                $A.get('e.force:refreshView').fire();
            }
    },
    
    submitOppOnbordingFields : function(component, event, helper){
        component.set("v.showSpinner", true);
        event.preventDefault();               
        const fields = event.getParam('fields');
        
        var toastEvent = $A.get("e.force:showToast");
        component.find('onboardingPreSales').submit(fields);
        component.set("v.showSpinner", false);
        $A.get('e.force:refreshView').fire();
    },
    
    sendSbWebFlowInfo : function (component, event, helper)
    {
        component.set("v.showContractModal", false);
        var oppId = component.get("v.recordId");
        var action = component.get("c.validateBeforeSending");
        
        action.setParams({
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            
            var objCommonWrap = res.getReturnValue();
            var clientName;
                if(objCommonWrap.objAcc.CRM_Detail__c != undefined){
                    clientName =objCommonWrap.objAcc.CRM_Detail__r.Name;
                }
                var intType =objCommonWrap.objAcc.Integration_Type__c;                    
                var selectedVersion = objCommonWrap.objAcc.CRM_Version__c;
                
                //var paymentSystem = objCommonWrap.objAcc.Payment_System_Acc__c;
                //var billingSystem = objCommonWrap.objAcc.Billing_System_Acc__c;
                var onboardCall = objCommonWrap.objAcc.Onboard_Scheduled_For__c;
               
                var website =objCommonWrap.objAcc.Website;
                var expectedCheckin = objCommonWrap.objAcc.Number_of_New_Customers_Month__c;
                var desiredOutCome = objCommonWrap.objAcc.Desired_Outcome__c;
                var Industry = objCommonWrap.objAcc.Industry;
                var businessType=objCommonWrap.objAcc.Business_Type__c;
                var crmOther='';
                var implementationPlan='';
                
                let abnNumber = objCommonWrap.objAcc.ABN_NZBN_VAT_Number__c;
                var Recordtype =component.get("v.objCommonWrap.objOpp.RecordType.Name");
            	var recordTypeName = component.get("v.recordTypeName");
            
            var currentDocusignStatus = objCommonWrap.objOpp.Docusign_Status__c;
            var businessContactId = objCommonWrap.objOpp.Business_Contact__c;
            var productsDemoed = component.get("v.productsDemoed");
            
            //BIRD-22947-Sushant Bug Fix-Start
            var businessContact = objCommonWrap.objOpp.Business_Contact__c;
            if(businessContact !== null && businessContact !== undefined)
            {
              var businessContactAccount = objCommonWrap.objOpp.Business_Contact__r.AccountId;
            }
            var oppAccountId = objCommonWrap.objAcc.Id;      
            //BIRD-22947-Sushant Bug Fix-End
            
           if(intType=='Manual Check-in' || intType=='Google Sheet' || intType=='Manual Excel Upload'){
                    implementationPlan=objCommonWrap.objAcc.Implementation_Plan__c;
                }
                
                if(clientName=='Others'){
                    crmOther=objCommonWrap.objAcc.Other_CRM__c;
                }
            
            
            
            if (businessContactId === null || businessContactId === undefined)
            {
                 helper.showErrorToast(component, event, "The Business Contact is missing on Opportunity. Please add the business contact on the Opportunity to Send Contract");
            }
            else if(!($A.util.isUndefined(objCommonWrap.objOpp.Onboard_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Onboard_Status__c)) && !($A.util.isUndefined(objCommonWrap.objOpp.Payment_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Payment_Status__c) || objCommonWrap.objOpp.Payment_Status__c == 'Failed')){
                helper.showErrorToast(component, event, "Payment Status and Onboard status should be blank while processing the Payment");
            }
            else if(!($A.util.isUndefined(objCommonWrap.objOpp.Onboard_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Onboard_Status__c))){
            	helper.showErrorToast(component, event, "Onboard status should be blank while processing the Payment");
            }
            else if(!($A.util.isUndefined(objCommonWrap.objOpp.Payment_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Payment_Status__c) || objCommonWrap.objOpp.Payment_Status__c == 'Failed')){
            	helper.showErrorToast(component, event, "Payment Status should be blank while processing the Payment");
            }
            else if (productsDemoed === null || productsDemoed === undefined)
            {
                helper.showErrorToast(component, event, "Please fill in the Products Demoed under Key fields before sending the Contract");
            }
            
            else if (currentDocusignStatus === 'Sent' || currentDocusignStatus==='Completed')
            {
                helper.showErrorToast(component, event, "The Contract link has already been sent to the customer, Please refresh the page.");
            }
            
            else if(recordTypeName == "Direct_Small_Business" && ($A.util.isUndefined(desiredOutCome) || $A.util.isEmpty(desiredOutCome)))
            {
                
                helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Desired Outcome. You can find the Implementation Details Section under Align Sales Path");
            }
            
            else if(recordTypeName == "Direct_Small_Business" && Industry =='Dental' && ($A.util.isUndefined(expectedCheckin) || $A.util.isEmpty(expectedCheckin)))
            {
                
                helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter New Patients Every Month. You can find the Implementation Details Section under Align Sales Path");
            }
                else if(recordTypeName == "Direct_Small_Business" && Industry !='Dental' && ($A.util.isUndefined(expectedCheckin) || $A.util.isEmpty(expectedCheckin)))
                {
                    
                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter New Customer Every Month. You can find the Implementation Details Section under Align Sales Path");
                }
            
                    else if(recordTypeName == "Direct_Small_Business" && ($A.util.isUndefined(website) || $A.util.isEmpty(website)))
                    {
                        
                        helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter website. You can find the Implementation Details Section under Align Sales Path");
                    }
            
                        /*else if(recordTypeName == "Direct_Small_Business" && ($A.util.isUndefined(paymentSystem) || $A.util.isEmpty(paymentSystem)))
                        {
                            
                            helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Payment System. You can find the Implementation Details Section under Align Sales Path"); 
                        }
            
                            else if(recordTypeName == "Direct_Small_Business" && ($A.util.isUndefined(billingSystem) || $A.util.isEmpty(billingSystem)))
                            {
                                
                                helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Billing System. You can find the Implementation Details Section under Align Sales Path"); 
                            }*/
            
                                else if(recordTypeName == "Direct_Small_Business" && ($A.util.isUndefined(clientName) && $A.util.isEmpty(clientName)) || clientName == "--None--")
                                {
                                    
                                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please select CRM Name. You can find the Implementation Details Section under Align Sales Path"); 
                                }  
            
                                    else if(recordTypeName == "Direct_Small_Business" && (($A.util.isUndefined(intType) || $A.util.isEmpty(intType)) || intType == "--None--"))
                                    {
                                        
                                        helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Integration Type. You can find the Implementation Details Section under Align Sales Path"); 
                                    }
            
                                        else if(recordTypeName == "Direct_Small_Business" && (intType=='Manual Check-in' || intType=='Google Sheet' || intType=='Manual Excel Upload') && ($A.util.isUndefined(implementationPlan) || $A.util.isEmpty(implementationPlan)))
                                        {
                                            
                                            helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Onbaording Plan. You can find the Implementation Details Section under Align Sales Path");
                                        }
            
                                            else if(recordTypeName == "Direct_Small_Business" && clientName=='Others' && ($A.util.isUndefined(crmOther) || $A.util.isEmpty(crmOther)))
                                            {
                                                
                                                helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Crm(Other). You can find the Implementation Details Section under Align Sales Path");  
                                            }
            
                                                else if (recordTypeName == "Direct_Small_Business" && objCommonWrap.objOpp.Type=='New Business' && objCommonWrap.objAcc.Birdeye_Entity__c=='Birdeye US' && ($A.util.isUndefined(abnNumber) || $A.util.isEmpty(abnNumber))  && ($A.util.isUndefined( objCommonWrap.objAcc.No_Texting_Registration__c) || $A.util.isEmpty( objCommonWrap.objAcc.No_Texting_Registration__c)))
                                                {
                                                    helper.showErrorToast(component, event, "Please enter business/tax registration number or select an option for 10DLC registration type(US).");
                                                }
            
            //BIRD-22947-Sushant Bug Fix-Start
            else if(businessContactAccount !== oppAccountId)
            {
                helper.showErrorToast(component, event, "Business Contact is related to different Account");   
            }
            //BIRD-22947-Sushant Bug Fix-End
            
            else
            {
                helper.sendWebFlow(component, event, helper);
            }
        });
        
        $A.enqueueAction(action);
    },
    
    voidSentContract : function (component, event, helper) {
        
        var currentDocusignStatus = component.get("v.currentDocusignStatus");
        
        if(currentDocusignStatus !== 'Sent')
        {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":"error",
                "title": "Error!",
                "message": "The Contract can only be voided when it is in Sent status."
            });
            toastEvent.fire();   
        }
        
        else
        {
          var action = component.get("c.voidContract");
            action.setParams({
                "oppId":component.get("v.recordId")
            });
            action.setCallback(this, function(res){
                
                var state = res.getState();
                var responseCode = res.getReturnValue();
                console.log(state);
                if(state === 'SUCCESS'){
                    
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "type":"success",
                            "title": "Success!",
                            "message": "The Contract has been voided successfully."
                        });
                        toastEvent.fire();
                        location.reload();
                }
                
                else if(state==='INCOMPLETE'){
                    console.log('User is Offline System does not support drafts '
                                + JSON.stringify(response.getError()));
                }
                    else if(state ==='ERROR'){
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "type":"error",
                            "title": "Error!",
                            "message": "The Contract cannot be voided, Please contact the system administrator."
                        });
                        toastEvent.fire();
                    }
                $A.get('e.force:refreshView').fire();
            });
            $A.enqueueAction(action);  
        }
    },
    
    openContractModal : function(component, event, helper) {
        
        component.set("v.showContractModal", true);
               
        var opptyType = component.get("v.objCommonWrap.objOpp.Type");
        var oppSalesSegment = component.get("v.objCommonWrap.objOpp.Opportunity_Sales_Segment__c");
        var specialTerms = component.get("v.objCommonWrap.objOpp.Special_Terms__c");
		var freeMonths = component.get("v.objCommonWrap.objOpp.Free_Months_Included__c");
        var pilot = component.get("v.objCommonWrap.objOpp.Pilot_Type__c");
          var PaymentMode = component.get("v.objCommonWrap.objOpp.Payment_Mode__c");
        
        
        if(opptyType=='New Business' && oppSalesSegment=='Small Business' && ((freeMonths==='No' || freeMonths == null || freeMonths == undefined  ) && (specialTerms == null || specialTerms == undefined)))
        {
                component.set("v.isNewDisabled",false);
        }
        if(pilot!=null && pilot!='No Pilot' && oppSalesSegment =='Small Business'  )
        {
            component.set("v.isOldDisabled",true);
        }
        if(oppSalesSegment=='Small Business' && opptyType=='New Business' && (PaymentMode =='BECS' || PaymentMode=='BACS' || PaymentMode =='ACH'))
        {
            component.set("v.isNewDisabled",false);
            component.set("v.isOldDisabled",false);
        }
        
        
    },
    
    closeModal : function(component, event, helper) {
        // Close the modal
        component.set("v.showContractModal", false);
    },
    
    //BIRD-53431
    submitforChurnApproval : function(component, event, helper){
        var oppId = component.get("v.recordId");

         var action = component.get("c.getOpportunityDetails");
        action.setParams({
            "oppId":oppId,
            "callType": 'submitforApproval'
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log("::  state :: "+state)
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var oppWraper = res.getReturnValue();
                var approvalStatus = oppWraper.objOpp.Contract_Approval_Status__c;
                
                var primaryChurnReason = oppWraper.objOpp.Primary_Churn_Reason__c;
                var secondaryChurnReason = oppWraper.objOpp.Secondary_Churn_Reason__c;
          /*      if(!primaryChurnReason || !secondaryChurnReason){
                    
                    helper.showErrorToast(component, event, "Churn Reasons are required");
                    return;
                } */
               
			//	helper.submitforApprovalHelper(component, event);
                
                if(!primaryChurnReason || !secondaryChurnReason){
                    
                    helper.showErrorToast(component, event, "Churn Reasons are required");  
                    return;
                }
                
                
                //BIRDEYE-125472 - Automation for Opp field - Reason for Non-Annual Billing - End
                
                
              
                if(approvalStatus == 'Approved'){
                  
                    helper.showErrorToast(component, event, "This Opportunity is already Approved.");
                    return;
                }
              else if(approvalStatus == 'In Progress'){
                     
                  helper.showErrorToast(component, event, "This Opportunity is already submitted for approval, please contact approver.");
                  return;
              }
               else if(approvalStatus == 'Pre Approved'){
                      
                   helper.showErrorToast(component, event, "No approval required for this Opportunity.");
                   return;
                  }
                
             
              helper.submitforApprovalHelper(component, event);
                
            }
            
        });
        $A.enqueueAction(action);
		        
     
    },
    // BIRD-87419
    salVerification: function(component, event, helper) {
        component.set("v.showSALModal", true);
    },
    closeSALModal: function(component, event, helper) {
        component.set("v.showSALModal", false);
    },
    submitSALFeedbackForm : function(component, event, helper){
         event.preventDefault();
        console.log('In submitSALFeedbackForm --> ');
        const fields = event.getParam('fields');
        component.find('SALFeedbackForm').submit(fields);
    },
    handleSALSuccess : function(component, event, helper){
        console.log('In handleSALSuccess --> ');
        var toastEvent = $A.get("e.force:showToast");
        component.find('notifLib').showToast({
            "variant": "success",
            "title": "SAL Form",
            "message": "SAL Feedback Form Submitted."
        });
        component.set("v.showSALModal", false);
        window.location.reload();
    },
    
    handleLocationLevelComponentEvent : function(component, event, helper) {
        var billingSelectedOption = event.getParam("billingSelectedOption");
        var childLocationName = event.getParam("childLocationName");
        component.set("v.billingSelectedOption",billingSelectedOption);
        component.set("v.childLocationName",childLocationName);
        //alert(billingSelectedOption);
        helper.sendForRecurlyHelper(component, event,helper);
               
    },
	locationPayment: function (component, event, helper) {
        helper.validateBefore(component, event,helper,'openLocationLevelForm');
        //component.set("v.isLocationPayment", true);
    },
    locationPaymentClose: function (component, event, helper) {
        
        component.set("v.isLocationPayment", false);
    },
    
})