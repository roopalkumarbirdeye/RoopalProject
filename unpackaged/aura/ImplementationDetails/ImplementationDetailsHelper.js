({
    getCPQData : function(component, event,callType){
        component.set("v.showSpinner",true);
        var keyFieldsAvailable = true;
        var upMarketKeyFieldsAvailable = true;
        var quoteId = component.get("v.recordId");                
        var action = component.get("c.getCPQWrapper");
        action.setParams({
            "quoteId":quoteId
        });
        action.setCallback(this, function(res){
            var state = res.getState();           
            if(state === 'SUCCESS'){
                
                var cpqWrapper = JSON.parse(res.getReturnValue());
                var implAvlbl = cpqWrapper.objOpp.Implementation_Details_Stored__c;
                var oppType = cpqWrapper.objOpp.Type;
                var freeMonths = cpqWrapper.objOpp.Free_Months_Included__c;
                var specialTerms = cpqWrapper.objOpp.Special_Terms__c;
                var pilot = cpqWrapper.objOpp.Pilot_Type__c;
                var paymentMode = cpqWrapper.objOpp.Payment_Mode__c;
                var stageName = cpqWrapper.objOpp.StageName;
                var pricingConfirmed = cpqWrapper.objOpp.Pricing_Confirmed__c;
                var legalStatus = cpqWrapper.objOpp.Legal_Status__c;
                var demoHeld = cpqWrapper.objOpp.Demo_Held__c;
                var roiBudget = cpqWrapper.objOpp.ROI_Budget__c;
                var nextStep = cpqWrapper.objOpp.NextStep;
                var followUpDate= cpqWrapper.objOpp.Follow_Up_Date__c;
                var roiCostOfPain = cpqWrapper.objOpp.Economic_Impact__c;
                var alignApprovalStatus = cpqWrapper.objOpp.SQL_VP_Approval_Status__c;
                
                var reasonForNonAnnual = cpqWrapper.objOpp.Reason_for_Non_Annual_Billing__c;
                var productsDemoed = cpqWrapper.objOpp.Prioritized_Requirements__c;
                var businessContact = cpqWrapper.objOpp.Business_Contact__c;
                var otherDocuments = cpqWrapper.objOpp.Other_Documents__c;
                var contractType= cpqWrapper.objOpp.Contract_Type__c;
                var campaignSource = cpqWrapper.objOpp.Lead_Campaign__c;
                var opportunityType = cpqWrapper.objOpp.Type;
                var billingFrequency = cpqWrapper.objOpp.Billing_Frequency__c;
                var salesSegment = cpqWrapper.objOpp.Opportunity_Sales_Segment__c;
                
                if((salesSegment == 'Small Business' || salesSegment == 'Mid Market') && stageName != 'Align' && oppType != 'Renewal'){
                    component.set("v.showSpinner",false);
                    this.showErrorToast(component, event, "Please move the Opportunity to Align Stage before Sending Contract");
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                }
                
                else if((salesSegment == 'Small Business' || salesSegment == 'Mid Market') && oppType == 'Renewal' && stageName != 'Negotiate'){
                    component.set("v.showSpinner",false);
                    this.showErrorToast(component, event, "Please move the Opportunity to Negotiate Stage before Sending Contract");
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                }
                
                    else if((salesSegment == 'Commercial' || salesSegment == 'Enterprise') && stageName != 'Negotiate'){
                        this.showErrorToast(component, event, "Please move the Opportunity to Negotiate Stage and fill all the Key fields before Sending Contract.")
                        component.set("v.showSpinner",false);
                        component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",false);
                    }
                
                if(($A.util.isUndefined(productsDemoed) || $A.util.isEmpty(productsDemoed)) && campaignSource != 'tradeshow' && (salesSegment == 'Small Business' || salesSegment == 'Mid Market' )){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please fill Product(s) Demoed under Key Fields on Align Stage of the Opportunity");
                    keyFieldsAvailable = false;  
                }
                
                if(($A.util.isUndefined(reasonForNonAnnual) || $A.util.isEmpty(reasonForNonAnnual)) && opportunityType=='New Business' && salesSegment !='Channel' && billingFrequency!='Annual'){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please fill Reason for Non Annual Billing under Key Fields section on the Opportunity"); 
                    keyFieldsAvailable = false;
                    upMarketKeyFieldsAvailable = false;  
                }
                
                if($A.util.isUndefined(businessContact) && $A.util.isEmpty(businessContact)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Business Contact cannot be blank on the Opportunity."); 
                    keyFieldsAvailable = false;  
                }
                
                if(($A.util.isUndefined(otherDocuments) || $A.util.isEmpty(otherDocuments)) && campaignSource != 'tradeshow' && salesSegment !='Small Business' && salesSegment !='Mid Market'){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please fill Other Document(s) value under the Key Fields section on the Opportunity."); 
                    upMarketKeyFieldsAvailable = false;  
                }
                
                if(($A.util.isUndefined(contractType) && $A.util.isEmpty(contractType)) && campaignSource != 'tradeshow' && salesSegment !='Small Business' && salesSegment !='Mid Market'){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please fill Contract Type value under the Key Fields section on the Opportunity."); 
                    upMarketKeyFieldsAvailable = false;  
                }
                
                /*if(salesSegment != 'Small Business' && stageName != 'Negotiate'){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please move the Opportunity to Negotiate Stage and fill all the Key fields before Sending Contract.");
                }
                
                else if (salesSegment == 'Channel' && stageName == 'Negotiate' && !(pricingConfirmed!=null && nextStep!=null && legalStatus!=null && legalStatus!=null && otherDocuments!=null && contractType!=null && followUpDate!=null)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please fill the Key Fields on the Negotiate Stage before Sending Contract.");
                }
                
                else if (salesSegment != 'Channel' && salesSegment != 'Small Business' && stageName == 'Negotiate' && !(pricingConfirmed!=null && nextStep!=null && legalStatus!=null && legalStatus!=null && otherDocuments!=null && contractType!=null && followUpDate!=null && reasonForNonAnnual!=null)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",false);
                    this.showErrorToast(component, event, "Please fill the Key Fields on the Negotiate Stage before Sending Contract.");
                }
                
                if(demoHeld==false){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    keyFieldsAvailable = false;  
                }
                
                if($A.util.isUndefined(roiBudget) && $A.util.isEmpty(roiBudget)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    keyFieldsAvailable = false;  
                }
                
                if($A.util.isUndefined(nextStep) && $A.util.isEmpty(nextStep)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    keyFieldsAvailable = false;
					upMarketKeyFieldsAvailable = false;  
                }
                
                if($A.util.isUndefined(followUpDate) && $A.util.isEmpty(followUpDate)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    keyFieldsAvailable = false;
					upMarketKeyFieldsAvailable = false;  
                }
                
                if($A.util.isUndefined(roiCostOfPain) && $A.util.isEmpty(roiCostOfPain)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    keyFieldsAvailable = false;  
                }

				if($A.util.isUndefined(pricingConfirmed) && $A.util.isEmpty(pricingConfirmed)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    upMarketKeyFieldsAvailable = false;  
                }

				if($A.util.isUndefined(legalStatus) && $A.util.isEmpty(legalStatus)){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                    upMarketKeyFieldsAvailable = false;  
                }
                
                

				else if(salesSegment == 'Small Business' && stageName == 'Align' && keyFieldsAvailable!= true){
					this.showErrorToast(component, event, "Please fill all the Key fields on Align Stage before Sending Contract.")
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                }
				else if((salesSegment == 'Mid Market' || salesSegment == 'Commercial' || salesSegment == 'Enterprise') && stageName == 'Negotiate' && upMarketKeyFieldsAvailable!= true){
					this.showErrorToast(component, event, "Please fill all the Key fields on Negotiate Stage before Sending Contract.")
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);
                }
                
                else if(salesSegment == 'Small Business' && stageName == 'Align' && keyFieldsAvailable && alignApprovalStatus!='Approved'){
                    component.set("v.showSpinner",false);
                    this.showErrorToast(component, event, "Please complete Align Approvals under Key fields on Align Stage before Sending Contract.");
                    //keyFieldsAvailable = false;
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",false);    
                }*/
                
                else {
                    component.set("v.cpqWrapper",cpqWrapper);
                    component.set("v.oppId",cpqWrapper.objOpp.Id);
                    
					/*if(salesSegment == 'Small Business' && stageName != 'Align'){
                        //component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",false);
                    }*/
                   
					/*else if(salesSegment == 'Small Business' && stageName == 'Align' && keyFieldsAvailable!=true){
                        //component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",false);
                    }*/
                    
                    if((salesSegment == 'Mid Market' || salesSegment == 'Commercial' || salesSegment == 'Enterprise') && stageName == 'Negotiate' && upMarketKeyFieldsAvailable){
                        component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",true);
                    }
                    
                    else if((salesSegment == 'Mid Market' || salesSegment == 'Small Business') && ((stageName == 'Align' && oppType!='Renewal') || (stageName == 'Negotiate' && oppType=='Renewal')) && keyFieldsAvailable && implAvlbl!=true){
                        component.set("v.showImplementationSection",true);
                        component.set("v.showContractModal",false);
                    }
                    
                        else if((salesSegment == 'Mid Market' || salesSegment == 'Small Business') && ((stageName == 'Align' && oppType!='Renewal') || (stageName == 'Negotiate' && oppType=='Renewal')) && keyFieldsAvailable && implAvlbl==true){
                            component.set("v.showImplementationSection",false);
                            component.set("v.showContractModal",true);
                        }
                    
                    if(salesSegment == 'Channel'){
                        component.set("v.showImplementationSection",false);
                        component.set("v.showContractModal",true);
                    }
                    
                    if(pilot!=null && pilot!='No Pilot' && (salesSegment == 'Mid Market' || salesSegment == 'Small Business'))
                    {
                      //  component.set("v.isOldDisabled",true);
                    }
                    
                    if(oppType=='New Business' && (salesSegment == 'Mid Market' || salesSegment == 'Small Business') && (paymentMode =='BECS' || paymentMode=='BACS' || paymentMode=='ACH'))
                    {
                        component.set("v.isNewDisabled",false);
                        component.set("v.isOldDisabled",false);
                    }
                    
                    if(oppType=='New Business' && (salesSegment == 'Mid Market' || salesSegment == 'Small Business') && ((freeMonths==='No' || freeMonths == null || freeMonths == undefined  ) && (specialTerms == null || specialTerms == undefined)))
                    {
                        component.set("v.isNewDisabled",false);
                    }
                    
                    if(salesSegment != 'Small Business'){
                        component.set("v.isNewDisabled",true);
                    }
                    
                    if(oppType!='New Business'){
                        component.set("v.isNewDisabled",true);  
                    }
                    
                    
                    /*if(oppType!='New Business')
                {
                    component.set("v.isNewDisabled",true);
                }
                
                if(oppType=='New Business' && salesSegment !='Small Business')
                {
                    component.set("v.isNewDisabled",true);
                }*/
                    
                    if(cpqWrapper.objAcc.CRM_Detail__c != undefined){                   
                        component.set("v.crmName",cpqWrapper.objAcc.CRM_Detail__r.Name);
                        component.set("v.crmId",cpqWrapper.objAcc.CRM_Detail__c);
                        this.handleChangeCRMHelper(component, event, cpqWrapper.objAcc.CRM_Detail__r.Name, cpqWrapper.objAcc.CRM_Detail__c);
                    }
                    
                    if (cpqWrapper.objOpp.X10DLC_Texting_Type__c != undefined){
                        component.set("v.textingType",cpqWrapper.objOpp.X10DLC_Texting_Type__c);
                    }
                    
                    if (cpqWrapper.objAcc.No_Texting_Registration__c != undefined){
                        component.set("v.dlcType",cpqWrapper.objAcc.No_Texting_Registration__c);
                    }
                    
                    if (cpqWrapper.objAcc.ABN_NZBN_VAT_Number__c != undefined){
                        component.set("v.azbnNumber",cpqWrapper.objAcc.ABN_NZBN_VAT_Number__c);
                    }
                    
              
                    /*if(callType=='savedata' && this.validateImplementationDetails(component, event,cpqWrapper)){
                        var urlTolaunch='http://demo-billing.birdeye.internal:8080/billing/bizapp/onboarding?opportunityId='+component.get("v.recordId");
                        window.location.href = urlTolaunch;
                    }*/
                }
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
            component.set("v.showSpinner",false);
        });
        $A.enqueueAction(action);
    },
    
    onSaveImpDetails:function(component, event){    
        
        var cpqWrapper = component.get("v.cpqWrapper");
        console.log(JSON.stringify(cpqWrapper));
        
        cpqWrapper.objAcc.CRM_Detail__c = component.get("v.crmId");
        
        var validationCheck = true;
        
        var clientName = component.get("v.crmName");
        var intgerationOption = component.get("v.intgerationOption");
        var versionOption = component.get("v.versionOption");
        var selectedVersion = component.find("selectedVersion").get("v.value");
        var textingType = component.get("v.textingType");
        var noTextingRegistration = component.get("v.dlcType");
        var azbn = component.get("v.azbnNumber");
        
        var customerSegment = cpqWrapper.objAcc.Customer_Segment__c;
        var campaignSource = cpqWrapper.objOpp.Lead_Campaign__c;
        var Industry = cpqWrapper.objAcc.Industry;
        var recordTypeName = cpqWrapper.objOpp.RecordType.Name;
        var entity = cpqWrapper.objAcc.Birdeye_Entity__c;
        var type = cpqWrapper.objOpp.Type;
        var crmVersionAcc = cpqWrapper.objAcc.CRM_Version__c;
        var integrationTypeAcc = cpqWrapper.objAcc.Integration_Type__c;
        var storedInfo = true;
        
        var intgerationOptionList =[] ;
        var versionOptionList =[] ;
        
        intgerationOption.forEach(obj => {
            if (!intgerationOptionList.includes(obj.value)) {
            intgerationOptionList.push(obj.value);
        }
                                  });
        
        versionOption.forEach(obj => {
            if (!versionOptionList.includes(obj.value)) {
            versionOptionList.push(obj.value);
        }
                              });
        
        
        if(customerSegment != 'Channel'){
            
            if(textingType!='Disable Texting'){
                
                if (recordTypeName == "Direct - Small Business" && type=='New Business' && entity=='Birdeye US' && ($A.util.isUndefined(azbn) || $A.util.isEmpty(azbn))  && ($A.util.isUndefined(noTextingRegistration) || $A.util.isEmpty(noTextingRegistration)))
                {
                    validationCheck = false;
                    this.showErrorToast(component, event, "Please enter business/tax registration number or select an option for 10DLC registration type(US).");
                }
                
                if (!($A.util.isUndefined(azbn) && $A.util.isEmpty(azbn)) && (azbn==='11-1111111' || azbn==='00-0000000'))
                {
                    validationCheck = false;
                    this.showErrorToast(component, event, "Please enter a valid Business/Tax Registration Number");
                }
                else if (!($A.util.isUndefined(noTextingRegistration) || $A.util.isEmpty(noTextingRegistration)))
                {
                    if((noTextingRegistration=='EIN' || noTextingRegistration=='CBN') && ($A.util.isUndefined(azbn) || $A.util.isEmpty(azbn))){
                        validationCheck = false;
                        this.showErrorToast(component, event, "Please enter Business/Tax Registration Number");
                    }
                } 
            }
            
            if($A.util.isUndefined(clientName) || $A.util.isEmpty(clientName) || clientName == "--None--"){
                validationCheck = false;
                this.showErrorToast(component, event, "Please select CRM Name");
            }
            else if(clientName=='Others' && ($A.util.isUndefined(cpqWrapper.objAcc.Other_CRM__c) || $A.util.isEmpty(cpqWrapper.objAcc.Other_CRM__c))){
                validationCheck = false;	
                this.showErrorToast(component, event, "Please enter Crm(Other)");
            }
                else if(campaignSource != 'tradeshow' && versionOption.length >= 2 && ($A.util.isUndefined(selectedVersion) || $A.util.isEmpty(selectedVersion) || selectedVersion == "--None--" || !versionOptionList.includes(crmVersionAcc))){
                    validationCheck = false;
                    this.showErrorToast(component, event, "Please select CRM Version");
                }
                    else if(intgerationOption.length >=2 && ($A.util.isUndefined(cpqWrapper.objAcc.Integration_Type__c) || $A.util.isEmpty(cpqWrapper.objAcc.Integration_Type__c) || cpqWrapper.objAcc.Integration_Type__c == "--None--" || !intgerationOptionList.includes(integrationTypeAcc))){
                        validationCheck = false;
                        this.showErrorToast(component, event, "Please select Integration Type");
                    }  
                        else if((cpqWrapper.objAcc.Integration_Type__c=='Manual Check-in' || cpqWrapper.objAcc.Integration_Type__c=='Google Sheet' || cpqWrapper.objAcc.Integration_Type__c=='Manual Excel Upload') && ($A.util.isUndefined(cpqWrapper.objAcc.Implementation_Plan__c) || $A.util.isEmpty(cpqWrapper.objAcc.Implementation_Plan__c))){
                            validationCheck = false;
                            this.showErrorToast(component, event, "Please enter Onboarding Plan");
                        }
                            /*else if ($A.util.isUndefined(cpqWrapper.objAcc.Payment_System_Acc__c) || $A.util.isEmpty(cpqWrapper.objAcc.Payment_System_Acc__c))
                            {
                                validationCheck = false;
                                this.showErrorToast(component, event, "Please enter Payment System Details");
                            }
                                else if ($A.util.isUndefined(cpqWrapper.objAcc.Billing_System_Acc__c) || $A.util.isEmpty(cpqWrapper.objAcc.Billing_System_Acc__c))
                                {
                                    validationCheck = false;
                                    this.showErrorToast(component, event, "Please enter Billing System Details");
                                }*/
                                    else if(Industry !='Dental' && ($A.util.isUndefined(cpqWrapper.objAcc.Number_of_New_Customers_Month__c) || $A.util.isEmpty(cpqWrapper.objAcc.Number_of_New_Customers_Month__c))){
                                        validationCheck = false;	
                                        this.showErrorToast(component, event, "Please enter New Customer Every Month");
                                    }
                                        else if(Industry =='Dental' && ($A.util.isUndefined(cpqWrapper.objAcc.Number_of_New_Customers_Month__c) || $A.util.isEmpty(cpqWrapper.objAcc.Number_of_New_Customers_Month__c))){
                                            validationCheck = false;	
                                            this.showErrorToast(component, event, "Please enter New Patients Every Month");
                                        }
                                            else if($A.util.isUndefined(cpqWrapper.objAcc.Website) || $A.util.isEmpty(cpqWrapper.objAcc.Website)){
                                                validationCheck = false;	
                                                this.showErrorToast(component, event, "Please enter Website");
                                            }
                                                else if(($A.util.isUndefined(cpqWrapper.objAcc.Desired_Outcome__c) || $A.util.isEmpty(cpqWrapper.objAcc.Desired_Outcome__c))){
                                                    validationCheck = false;	
                                                    this.showErrorToast(component, event, "Please enter Desired Outcome");
                                                }
        }        
        if(validationCheck){            
            
            component.set("v.cpqWrapper.objAcc.No_Texting_Registration__c",noTextingRegistration);
            component.set("v.cpqWrapper.objAcc.ABN_NZBN_VAT_Number__c",azbn);
            component.set("v.cpqWrapper.objAcc.By_pass_validation__c",true);
            component.set("v.cpqWrapper.objQuote.SBQQ__Opportunity2__r.Implementation_Details_Stored__c",storedInfo);
            var action = component.get("c.saveData");
            action.setParams({
                "cpqWrapperdata":JSON.stringify(cpqWrapper)
            });
            action.setCallback(this, function(res){
                var state = res.getState();
                console.log('state '+state);
                if(state === 'SUCCESS'){
                    component.set("v.showSpinner",false);
                    component.set("v.showImplementationSection",false);
                    component.set("v.showContractModal",true);
                    //$A.get("e.force:closeQuickAction").fire();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success Message',
                        message:'Implementation Details saved successfully!!',
                        duration:'2000',
                        key: 'info_alt',
                        type: 'success',
                    });
                    toastEvent.fire();                
                }else if(state==='INCOMPLETE'){
                    console.log('User is Offline System does not support drafts '
                                + JSON.stringify(res.getError()));
                }else if(state ==='ERROR'){
                    var errors = res.getError();
                    console.log('errors'+JSON.stringify(errors));
                    var errorMsg = res.getError()[0].message;
                    let toastParams = {
                        title: "Error",
                        message: errorMsg,
                        type: "error"
                    };
                    let toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams(toastParams);
                    toastEvent.fire();
                }
                component.set("v.showSpinner",false);
            });
            $A.enqueueAction(action);
        }
    },
    
    showErrorToast : function(component, event, message){
        
        component.set("v.showSpinner",false);
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error Message',
            message:message,
            duration:' 7000',
            key: 'info_alt',
            type: 'error',
        });
        toastEvent.fire();
    },
    
    getCRMdetailHelper:function(component, event){
        var action = component.get("c.getCRMDetail");        
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS')){
                var response = JSON.parse(res.getReturnValue());
                //component.set("v.crmWrapObj", response);
                component.set("v.mapofCRMNameId", response.mapofCRMNameToId);               
                var items = [];
                items.push({"label": "--None--","value": "--None--"});
                var arrayMapKeys = [];                
                for (var key in response.mapofCRMIntgeration) {
                    var item = {
                        "label": key,
                        "value": key
                    };
                    items.push(item);
                }                
                component.set("v.Integrationmap", response.mapofCRMIntgeration);
                component.set("v.Versionmap", response.mapofCRMVersion);
                component.set("v.options",items);
            }
        });
        $A.enqueueAction(action);
    },
    
    handleChangeCRMHelper : function (component, event, selectedOptionValue, selectedOptionId) {
        
        var items=[];
        var itemsVersion=[];
        var integrationMap=component.get("v.Integrationmap");
        var versionMap=component.get("v.Versionmap");
        
        items.push({"label": "--None--", "value": "--None--"});
        //Iteratiing over the Map to get selected Client
        for (var key in integrationMap){
            if(key == selectedOptionValue){
                var listLabel =integrationMap[key];
                listLabel.forEach(function(item){ 
                    var item = {
                        "label": item,
                        "value": item,
                    };
                    items.push(item);
                });
            }
            
        }
        
        itemsVersion.push({"label": "--None--", "value": "--None--"});
        //Iteratiing over the Map to get selected Client
        for (var key in versionMap){
            
            if(key == selectedOptionValue){
                var listLabel =versionMap[key];
                listLabel.forEach(function(item){ 
                    var item = {
                        "label": item,
                        "value": item,
                    };
                    itemsVersion.push(item);
                });
            }
        }
        if(itemsVersion.length > 1){
            component.set("v.isVersionReq",true);
        }else{
            component.set("v.isVersionReq",false);
        }
        
        component.set("v.intgerationOption",items);
        component.set("v.versionOption",itemsVersion);
    },
    
    noTextingRegistration : function(component, event, helper){
        var action = component.get("c.getPicklistOptions");  
        action.setParams({
            "objectName":"Account",
            "fieldName":'No_Texting_Registration__c'
        });
        
        action.setCallback(this, function(res){ 
            var state = res.getState(); 
            console.log(":: state :: "+state);
            
            if(state === 'SUCCESS'){
                var response = res.getReturnValue();
                console.log(":: response 11:: "+response);
                var items = [];
                items.push({"label": "--None--","value": ""});
                if(!($A.util.isUndefined(response) || $A.util.isEmpty(response))){
                    for (var key in response) {
                        var item = {
                            "label": response[key],
                            "value": response[key]
                        };
                        items.push(item);
                    }
                    component.set("v.optionsNoText",items);
                }
            }
            
            else if(state ==='ERROR'){
                component.set("v.showSpinner",false);
                component.set("v.showContractModal", false);
                $A.get("e.force:closeQuickAction").fire();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type":"error",
                    "title": "Error!",
                    "message": "There was an error fetching the DLC Details. Please contact system admin."
                });
                toastEvent.fire();
            }
            
        });
        
        $A.enqueueAction(action);
        
    },
    
    sendDocusign : function(component, event){
        
        console.log(":: sendDocument ::");
        component.set("v.showContractModal", false);
        
        var quoteId = component.get("v.recordId");                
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
                
                var salesSegment = cpqWrapper.objOpp.Opportunity_Sales_Segment__c;
                var implAvlbl = cpqWrapper.objOpp.Implementation_Details_Stored__c;
                var oppType = cpqWrapper.objOpp.type;
                var freeMonths = cpqWrapper.objOpp.Free_Months_Included__c;
                var specialTerms = cpqWrapper.objOpp.Special_Terms__c;
                var pilot = cpqWrapper.objOpp.Pilot_Type__c;
                var paymentMode = cpqWrapper.objOpp.Payment_Mode__c;
                
                var productsDemoed = cpqWrapper.objOpp.Prioritized_Requirements__c;
                var otherDocuments = cpqWrapper.objOpp.Other_Documents__c;
                var contractType = cpqWrapper.objOpp.Contract_Type__c;
                var leadSource = cpqWrapper.objOpp.LeadSource;
                var campaignSource = cpqWrapper.objOpp.Lead_Campaign__c;
                //var cpqOpp = cpqWrapper.objOpp.Is_CPQ_Opp__c;
                var upsellType = cpqWrapper.objOpp.Upsell_Type__c;
                var manualContract = cpqWrapper.objOpp.Manual_Contract__c;
                var manualContractStatus = cpqWrapper.objOpp.Manual_Contract_Status__c;
                var approvalStatus = cpqWrapper.objOpp.Contract_Approval_Status__c;
                var billingFrequency = cpqWrapper.objOpp.Billing_Frequency__c;
                var reasonAnnualBilling = cpqWrapper.objOpp.Reason_for_Non_Annual_Billing__c;
                var businessContact = cpqWrapper.objOpp.Business_Contact__c;
                var dateContractValue = cpqWrapper.objOpp.Contract_Start_Date__c;
                var contractEndDate = cpqWrapper.objOpp.Account.Current_Contract_End_Date__c;
                var oppAccountId = cpqWrapper.objAcc.Id;
                
                
                var quoteId = cpqWrapper.objQuote.Id;
                var quoteChannelDealType=cpqWrapper.objQuote.Channel_deal_type__c;
                var quoteType=cpqWrapper.objQuote.SBQQ__Type__c;
                var quoteStartDate=cpqWrapper.objQuote.SBQQ__StartDate__c;
                var quoteAmendmentType=cpqWrapper.objQuote.Amendment_Start_Date__c;
				var quoteRenewalType=cpqWrapper.objQuote.Renewal_Start_Date__c;
                var quoteRenew = cpqWrapper.objQuote.Auto_renewal__c;
                var templateId='';
                var templateName='';
                var quoteName =cpqWrapper.objQuote.Name;
                var salesRepId = cpqWrapper.objQuote.SBQQ__SalesRep__r.Id;
                var primaryContactId = cpqWrapper.objQuote.SBQQ__PrimaryContact__r.Id;
                var Pilot = cpqWrapper.objQuote.Pilot__c;
                var accountId = cpqWrapper.objQuote.SBQQ__Account__c;
                var extendOptOut = cpqWrapper.objQuote.Extend_Opt_Out__c;
                var optOutPeriod = cpqWrapper.objQuote.Opt_Out_Period__c;
                if (salesSegment =='Channel'){
                  
                    if(extendOptOut == true && Pilot =='Paid Pilot'){
                    	templateId ='0T_037MAK950412';
                    }
                    else if(extendOptOut == true && optOutPeriod > 0 && Pilot =='Free Trial'){
                    	templateId ='0T_037MAK950411';
                    }
                    else if(extendOptOut == true && optOutPeriod > 0 && !Pilot){
                    	templateId ='0T_037MAK950413';
                    }
                    else if ( quoteType=='Amendment' && quoteChannelDealType!='Product agnostic'){
                        templateId ='0T_041MAK327478';
                    }
                    else if (quoteChannelDealType=='Product agnostic' && quoteType!='Amendment'){
                        templateId='0T_048MAK719782';  
                    }
                        else if (quoteChannelDealType=='Product agnostic' && quoteType=='Amendment'){
                            templateId='0T_049MAK891494';  
                        }else {
                            templateId ='0T_040MAK414838';
                        }
                }
                else {
                    
                     if(extendOptOut == true && Pilot =='Paid Pilot'){
                    	templateId ='0T_037MAK950412';
                    }
                    else if(extendOptOut == true && optOutPeriod > 0 && Pilot =='Free Trial'){
                    	templateId ='0T_037MAK950411';
                    }
                    else if(extendOptOut == true && optOutPeriod > 0 && !Pilot){
                    	templateId ='0T_037MAK950413';
                    }
                    else if (Pilot == 'Paid Pilot'){
                        templateId='0T_037MAK950445';
                    }
                    else if (quoteChannelDealType=='Product agnostic'){
                        templateId='0T_022MAK511883';
                    }
                        else if(quoteType=='Amendment'){
                            templateId='0T_020MAK497549';
                        }
                            else if(quoteType=='Renewal'){
                                templateId='0T_022MAK511883';
                            }
                                else{
                                    templateId='0T_022MAK511883';  
                                }
                }
                if (templateId=='0T_040MAK414838' ){
                    var templateName = 'Birdeye Reseller Agreement';
                }
                else if (templateId=='0T_041MAK327478'){
                    var templateName = 'Birdeye Order Form'; 
                }                
                    else if (templateId=='0T_020MAK497549'){
                        var templateName = 'Birdeye Order Form'; 
                    }
                
                        else if (templateId=='0T_022MAK511883'){
                            var templateName = 'Birdeye Main Customer Agreement'; 
                        }
                
                            else if (templateId=='0T_022MAK511883'){
                                var templateName = 'Birdeye Main Customer Agreement'; 
                            }
                                else if (templateId=='0T_037MAK950445'){
                                    var templateName = 'Birdeye Main Customer Agreement Pilot'; 
                                }
                                    else if (templateId=='0T_048MAK719782'){
                                        var templateName = 'Birdeye Reseller Agreement Agnostic'; 
                                    }
                                        else if (templateId=='0T_049MAK891494'){
                                            var templateName = 'Birdeye Order Form Agnostic'; 
                                        }
                else if (templateId=='0T_037MAK950412'){
                	var templateName = 'Pilot Extension'; 
                }
                else if (templateId=='0T_037MAK950411'){
                	var templateName = 'Opt out Extension Free period'; 
                }
                else if (templateId=='0T_037MAK950413'){
                	var templateName = 'Opt out Extension Paid'; 
                }
                
                
                if (businessContact !== null && businessContact !== undefined)
                {
                    var businessContactAccount = cpqWrapper.objOpp.Business_Contact__r.AccountId;
                }
                
                var newDat = new Date();
                var isLaunch = true;
                var inProgress = false;
                var todayDate = $A.localizationService.formatDate(new Date().toUTCString(), "YYYY-MM-DD");               
                
                let contractEndDateObj = new Date(contractEndDate);
                let todayDateObj = new Date(todayDate);
                let quoteStartDateObj = new Date(quoteStartDate);
                     
                
                if(quoteStartDateObj<todayDateObj && ((quoteType=='Amendment' && quoteAmendmentType=='Next Billing Date') || ((quoteType=='Renewal' && quoteRenewalType=='Next Billing Date')))){
                    isLaunch = false;
                    this.showErrorToast(component, event, "The Billing Type on the Quote is set to start on the Next Billing Date but the Start Date of the Quote ("+quoteStartDate+") is in the past. Please reconfigure the Quote to correct the dates.");
                    $A.get("e.force:closeQuickAction").fire();
                }
                
                else if(quoteStartDateObj<todayDateObj && quoteRenew==true && ((quoteType=='Amendment' && quoteAmendmentType=='Contract End Date') || ((quoteType=='Renewal' && quoteRenewalType=='Contract End Date')))){
                    isLaunch = false;
                    this.showErrorToast(component, event, "The Billing Type on the Quote is set to start on the Contract End Date but the Start Date of the Quote ("+quoteStartDate+") is in the past. Please reconfigure the Quote to correct the dates.");
                    $A.get("e.force:closeQuickAction").fire();
                } 

				else if(contractEndDateObj<todayDateObj && quoteRenew!=true && ((quoteType=='Amendment' && quoteAmendmentType=='Immediately') || (quoteType=='Renewal' && quoteRenewalType=='Immediately'))){
                    isLaunch = false;
                    this.showErrorToast(component, event, "The Quote is configured to start Immediately but the Contract End Date on the Account ("+contractEndDate+") is of the past . Please make sure Start date on quote is selected as Contract end date to proceed further on the same.");
                    $A.get("e.force:closeQuickAction").fire();
                }
                
                
                else if(manualContract==true){
                    if(manualContractStatus !='Approved'){
                        isLaunch = false;
                        this.showErrorToast(component, event, "This is manual Contract opportunity.Please make sure the Deal support request for manual contract associated to this opportunity is Approved and add Final updated document");
                    }else if(cpqWrapper.isPrimaryQuoteMismatch==true)  {
                        isLaunch = false;
                        $A.get("e.force:closeQuickAction").fire();
                        this.showErrorToast(component, event, "This quote is not marked as primary, please update the quote to primary.");
                        
                    }else{
                        console.log('What to do here?');
                        this.callManualContract(component, event);
                    }
                }
                else {
                    
                    let sowID = '';
                    if(cpqWrapper.objOpp.SOW_Required__c && cpqWrapper.objQuote.SBQQ__Primary__c){
                        if(!cpqWrapper.sowID){
                            /*    $A.get("e.force:closeQuickAction").fire();
                        	this.showErrorToast(component, event, "SOW is required for this quote. Please generate SOW first then proceed");
                            return; */
                        } 
                        else{
                            sowID = ','+cpqWrapper.sowID;
                        }
                    }
                    
                    
                    
                    if(cpqWrapper.isPrimaryQuoteMismatch==true)  {
                        isLaunch = false;
                        $A.get("e.force:closeQuickAction").fire();
                        this.showErrorToast(component, event, "This quote is not marked as primary, please update the quote to primary.");
                        
                    }else if (($A.util.isUndefined(reasonAnnualBilling) || $A.util.isEmpty(reasonAnnualBilling)) && oppType=='New Business' && salesSegment != 'Channel' && billingFrequency != 'Annual')
                    {
                        isLaunch = false;
                        $A.get("e.force:closeQuickAction").fire();
                        this.showErrorToast(component, event, "Before sending for Contract , give the reason for non-annual billing");
                    }
                    
                    /*else if(oppType=='Renewal' && oppWraper.objServiceContract.Status=='Expired' && oppWraper.objOpp.Upsell_Billing_Type__c=='Immediately')
                        {
                            this.showErrorToast(component, event, "As Contract End date is in the past, please modify plan and select Start Date to be equal to Contract End Date instead of Immediately to proceed sending the contract/proposal");
                        }
                            else if((oppType=='Renewal' || oppType=='Existing Business') && oppWraper.objOpp.Account.Auto_Renew__c == true && ( oppWraper.objOpp.Upsell_Billing_Type__c=='Next Billing Date' || oppWraper.objOpp.Upsell_Billing_Type__c=='Contract End Date') && dateContractValue<todayDate)
                            {
                                this.showErrorToast(component, event, "Start date has passed, please modify plan to update the start date.");
                            }
                                else if((oppType=='Renewal' || oppType=='Existing Business') && oppWraper.objOpp.Account.Auto_Renew__c == false && ((oppWraper.objOpp.Upsell_Billing_Type__c=='Next Billing Date' && dateContractValue<todayDate) || (oppWraper.objOpp.Upsell_Billing_Type__c=='Immediately' && contractEndDate<todayDate )))
                                {
                                    this.showErrorToast(component, event, "Start date has passed, please modify plan to update the start date.");
                                }*/
                    
                        else if (salesSegment == "Small Business" && campaignSource != 'tradeshow' && ($A.util.isUndefined(productsDemoed) || $A.util.isEmpty(productsDemoed)))
                        {
                            isLaunch = false;
                            $A.get("e.force:closeQuickAction").fire();
                            this.showErrorToast(component, event,'Please fill Product(s) Demoed under Opportunity Key Fields before Sending Contract');
                        }
                    
                            else if(salesSegment != "Small Business" && salesSegment != "Mid Market" && campaignSource != 'tradeshow' && (($A.util.isUndefined(otherDocuments) && $A.util.isEmpty(otherDocuments)) || ($A.util.isUndefined(contractType) && $A.util.isEmpty(contractType))))
                            {
                                isLaunch = false;
                                $A.get("e.force:closeQuickAction").fire();
                                this.showErrorToast(component, event, 'Please fill Other Documents under Opportunity Key Fields on Negotiate Stage before Sending Contract');
                                this.showErrorToast(component, event, 'Please fill Contract Type under Opportunity Key Fields on Negotiate Stage before Sending Contract');
                            }
                    
                                else {
                                    $A.get("e.force:closeQuickAction").fire();
                                    var opendURL;
                                    if(cpqWrapper.objQuote.Tradeshow_flow__c){
                                        //		opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&templateid="+templateId+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DocuSignVisible=1&DocuSignR1Id="+salesRepId+"&DocuSignR1Type=Sign+In+Person&DocuSignR1SignNow=1&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";
                                        let contactname = cpqWrapper.objQuote.SBQQ__SalesRep__r.Name;
                                        //     opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&templateid="+templateId+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DS4=1&&DocusignR1SIPName="+contactname+"&DocuSignVisible=1&DocuSignR1Id="+salesRepId+"&DocuSignR1Type=Sign+In+Person&DocuSignR1SignNow=1&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";
                                    	opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[SearchAIProduct]0Q_410MAP576634,[oppfieldsSOW]0Q_172MAK029236,[MassProductss]0Q_410MAP576636,[isTrueUpRequired]0Q_172MAK029233,[BirdeyePrime]0Q_403MAB175255,[ManagePages]0Q_153MAK163125,[ManageBundle]0Q_402MAB291892,[ManageLocReviews]0Q_153MAK163023,[ManageAccReviews]0Q_153MAK163123,[ManageSocial]0Q_153MAK163124,[ManageListings]0Q_153MAK163121,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[YelpProdDiscountCPQ]0Q_153MAK163037,[isSOWRequiredOpp]0Q_172MAK029239,[PaidPilotSetup]0Q_114MAK169474&templateid="+templateId+sowID+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DS4=1&&DocusignR1SIPName="+contactname+"&DocuSignVisible=1&DocuSignR1Id="+salesRepId+"&DocuSignR1Type=Sign+In+Person&DocuSignR1SignNow=1&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";
                                        
                                    }
                                    else{
                                        //	opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&templateid="+templateId+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DocuSignVisible=1&DocuSignR1Id="+primaryContactId+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2Id="+salesRepId+"&DocuSignR2Type=Carbon+Copy&DocuSignR2Role=Carbon+Copy&DocuSignR2RoutingOrder=2&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";              
      									opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[SearchAIProduct]0Q_410MAP576634,[oppfieldsSOW]0Q_172MAK029236,[MassProductss]0Q_410MAP576636,[isTrueUpRequired]0Q_172MAK029233,[BirdeyePrime]0Q_403MAB175255,[ManagePages]0Q_153MAK163125,[ManageBundle]0Q_402MAB291892,[ManageLocReviews]0Q_153MAK163023,[ManageAccReviews]0Q_153MAK163123,[ManageSocial]0Q_153MAK163124,[ManageListings]0Q_153MAK163121,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[YelpProdDiscountCPQ]0Q_153MAK163037,[isSOWRequiredOpp]0Q_172MAK029239,[PaidPilotSetup]0Q_114MAK169474&templateid="+templateId+sowID+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DocuSignVisible=1&DocuSignR1Id="+primaryContactId+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2Id="+salesRepId+"&DocuSignR2Type=Carbon+Copy&DocuSignR2Role=Carbon+Copy&DocuSignR2RoutingOrder=2&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";              
                                    }
                                    window.location.href = opendURL;
                                    
                                }
                    
                }
                
                
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts ' + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                alert('Error State');
                $A.get("e.force:closeQuickAction").fire();
            }
            component.set("v.showSpinner",false);
        });
        $A.enqueueAction(action);
    },
    
    sendWebFlow :  function(component, event, helper){
        
        var oppId = component.get("v.oppId");
        var action = component.get("c.sendSbFlowInfo");
        action.setParams({
            "oppId":component.get("v.oppId")
        });
        action.setCallback(this, function(res){
            
            var state = res.getState();
            var responseCode = res.getReturnValue();
            console.log(state);
            console.log('Response code -'+responseCode);
            if(state === 'SUCCESS'){
                
                if(responseCode === 202)
                {
                    component.set("v.showSpinner",false);
                    component.set("v.showContractModal", false);
                    $A.get("e.force:closeQuickAction").fire();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "type":"success",
                        "title": "Success!",
                        "message": "The Contract link has been sent successfully to the customer."
                    });
                    toastEvent.fire();
                }
                
                else
                {
                    $A.get("e.force:closeQuickAction").fire();
                    component.set("v.showSpinner",false);
                    component.set("v.showContractModal", false);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "type":"error",
                        "title": "Error!",
                        "message": "The Contract link cannot be sent to the customer, Please contact the system administrator."
                    });
                    toastEvent.fire(); 
                    component.set("v.showSpinner",false);
                }
            }
            
            else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts ' + JSON.stringify(response.getError()));
            }
                else if(state ==='ERROR'){
                    component.set("v.showSpinner",false);
                    component.set("v.showContractModal", false);
                    $A.get("e.force:closeQuickAction").fire();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "type":"error",
                        "title": "Error!",
                        "message": "The Contract link cannot be sent to the customer, Please contact the system administrator."
                    });
                    toastEvent.fire();
                }
            $A.get('e.force:refreshView').fire();
        });
        $A.enqueueAction(action);
    },
    callManualContract : function(component, event){
        
        var quoteId = component.get("v.recordId");
        //BIRD-84983
        var newDat = new Date();
   //     var oppWraper =component.get("v.generateProposalWrapper");
        
    /*    var cpqWrapper = JSON.parse(res.getReturnValue());
                component.set("v.cpqWrapper",cpqWrapper);
                component.set("v.oppId",cpqWrapper.objOpp.Id); */
        
        var cpqWrapper = component.get("v.cpqWrapper");
                
                var salesSegment = cpqWrapper.objOpp.Opportunity_Sales_Segment__c;
                var implAvlbl = cpqWrapper.objOpp.Implementation_Details_Stored__c;
                var oppType = cpqWrapper.objOpp.type;
                var freeMonths = cpqWrapper.objOpp.Free_Months_Included__c;
                var specialTerms = cpqWrapper.objOpp.Special_Terms__c;
                var pilot = cpqWrapper.objOpp.Pilot_Type__c;
                var paymentMode = cpqWrapper.objOpp.Payment_Mode__c;
                
                var productsDemoed = cpqWrapper.objOpp.Prioritized_Requirements__c;
                var otherDocuments = cpqWrapper.objOpp.Other_Documents__c;
                var contractType = cpqWrapper.objOpp.Contract_Type__c;
                var leadSource = cpqWrapper.objOpp.LeadSource;
                var campaignSource = cpqWrapper.objOpp.Lead_Campaign__c;
                //var cpqOpp = cpqWrapper.objOpp.Is_CPQ_Opp__c;
                var upsellType = cpqWrapper.objOpp.Upsell_Type__c;
                var manualContract = cpqWrapper.objOpp.Manual_Contract__c;
                var manualContractStatus = cpqWrapper.objOpp.Manual_Contract_Status__c;
                var approvalStatus = cpqWrapper.objOpp.Contract_Approval_Status__c;
                var billingFrequency = cpqWrapper.objOpp.Billing_Frequency__c;
                var reasonAnnualBilling = cpqWrapper.objOpp.Reason_for_Non_Annual_Billing__c;
                var businessContact = cpqWrapper.objOpp.Business_Contact__c;
                var dateContractValue = cpqWrapper.objOpp.Contract_Start_Date__c;
                var contractEndDate = cpqWrapper.objOpp.Account.Current_Contract_End_Date__c;
                var oppAccountId = cpqWrapper.objAcc.Id;
                
                
                var quoteId = cpqWrapper.objQuote.Id;
                var quoteChannelDealType=cpqWrapper.objQuote.Channel_deal_type__c;
                var quoteType=cpqWrapper.objQuote.SBQQ__Type__c;
                var templateId='';
                var templateName='';
                var quoteName =cpqWrapper.objQuote.Name;
                var salesRepId = cpqWrapper.objQuote.SBQQ__SalesRep__r.Id;
                var primaryContactId = cpqWrapper.objQuote.SBQQ__PrimaryContact__r.Id;
                var Pilot = cpqWrapper.objQuote.Pilot__c;
                var accountId = cpqWrapper.objQuote.SBQQ__Account__c;
                if (salesSegment =='Channel'){
                  if ( quoteType=='Amendment'){
 templateId ='0T_041MAK327478';
}else {
templateId ='0T_040MAK414838';
}
                }
                else {
                if (Pilot == 'Paid Pilot'){
                     templateId='0T_037MAK950445';
                }
                else if (quoteChannelDealType=='Product agnostic'){
                    templateId='0T_022MAK511883';
                }
                else if(quoteType=='Amendment'){
                    templateId='0T_020MAK497549';
                }
                    else if(quoteType=='Renewal'){
                    templateId='0T_022MAK511883';
                }
                        else{
                          templateId='0T_022MAK511883';  
                        }
                }
                if (templateId=='0T_040MAK414838' ){
                    var templateName = 'Birdeye Reseller Agreement';
                }
                else if (templateId=='0T_041MAK327478'){
                   var templateName = 'Birdeye Order Form'; 
                }
                
                else if (templateId=='0T_020MAK497549'){
                   var templateName = 'Birdeye Order Form'; 
                }
                
                else if (templateId=='0T_022MAK511883'){
                   var templateName = 'Birdeye Main Customer Agreement'; 
                }
                
                else if (templateId=='0T_022MAK511883'){
                    var templateName = 'Birdeye Main Customer Agreement'; 
                }
                else if (templateId=='0T_037MAK950445'){
                   var templateName = 'Birdeye Main Customer Agreement Pilot'; 
                }
                
                if (businessContact !== null && businessContact !== undefined)
                {
                    var businessContactAccount = cpqWrapper.objOpp.Business_Contact__r.AccountId;
                }
                
                var newDat = new Date();
                var isLaunch = true;
                var inProgress = false;
                var todayDate = $A.localizationService.formatDate(new Date().toUTCString(), "YYYY-MM-DD");
                        
        		let sowID = '';
                    if(cpqWrapper.objOpp.SOW_Required__c && cpqWrapper.objQuote.SBQQ__Primary__c){
                        if(!cpqWrapper.sowID){
                        /*    $A.get("e.force:closeQuickAction").fire();
                        	this.showErrorToast(component, event, "SOW is required for this quote. Please generate SOW first then proceed");
                            return; */
                        } 
                        else{
                            sowID = ','+cpqWrapper.sowID;
                        }
                    }
                        
        let birdeye = $A.get("$Label.c.ManualSign");
        let accountName = cpqWrapper.objQuote.Account_Name__c;
        
    	//    var opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&id="+quoteId+"&QVar0ID="+$A.get("$Label.c.ManualContractFinalFileQuery")+"&TemplateId={QVar0}&QVar0Format=10010&DefaultPDF=1"+"&DS4=1&DocuSignVisible=1&DocuSignR1ID="+oppWraper.objOpp.Business_Contact__c+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2ID="+oppWraper.objOpp.OwnerId+"&DocuSignR2Type=Carbon+Copy&DocuSignR2Role=Carbon+Copy&DocuSignR2RoutingOrder=2&queryId=[OpportunityProducts]"+$A.get("$Label.c.SelectProd_OpportunityProducts")+",[oppproductsupsell]"+$A.get("$Label.c.SelectProdopportunityproductsupsell")+",[OPLTicketing]"+$A.get("$Label.c.SelectProd_OPLTicketing")+",[OPLSurveys]"+$A.get("$Label.c.SelectProd_OPLSurveys")+",[OPLHealthcare]"+$A.get("$Label.c.SelectProd_OPLHealthcareListings")+",[OPLPayment]"+$A.get("$Label.c.SelectProd_OPLPayment")+",[OPLPaymentReader]"+$A.get("$Label.c.SelectProd_OPLPaymentReader")+",[OPLPaymentChargeBack]"+$A.get("$Label.c.SelectProd_OPLPaymentChargeBack")+",[OPLPaymentInteg]"+$A.get("$Label.c.SelectProd_OPLPaymentIntegration")+",[OPLPaymentACH]"+$A.get("$Label.c.SelectProd_OPLPaymentACH")+",[OPLBenchmarking]"+$A.get("$Label.c.SelectProd_OPLBenchmarking")+",[OPLProfServices]"+$A.get("$Label.c.SelectProd_OPLProfServices")+",[OPLInsights]"+$A.get("$Label.c.SelectProd_OPLInsights")+",[OPLWebChat]"+$A.get("$Label.c.SelectProd_OPLInteractions")+",[OPLListingLite]"+$A.get("$Label.c.SelectProdOPLListingLiteOne")+",[OPLReviewsLite]"+$A.get("$Label.c.SelectProdOPLReviewsLiteOne")+",[opllisthealth]"+$A.get("$Label.c.SelectProdOPLListingsHealthcareOne")+",[opllistHospit]"+$A.get("$Label.c.SelectProdOPLListingsHospitalityOne")+",[OPLMessaging]"+$A.get("$Label.c.SelectProdOPLMessagingOne")+",[OPLReviews]"+$A.get("$Label.c.SelectProdOPLReviewsOne")+",[OPLListing]"+$A.get("$Label.c.SelectProd_OPLListing")+",[OPLGoogleRatings]"+$A.get("$Label.c.SelectProd_OPLGoogleRatings")+",[OpportunityFeatures]"+$A.get("$Label.c.SelectProd_OpportunityFeatures")+",[OPLSocial]"+$A.get("$Label.c.SelectProd_OPLSocial")+",[OppSpecialTerms]"+$A.get("$Label.c.SelectProd_OppSpecialTerms")+",[OPLMassTexting]"+$A.get("$Label.c.SelectProd_OPLMassTexting")+",[OPLAppointments]"+$A.get("$Label.c.SelectProd_OPLAppointments")+",[OPLReferrals]"+$A.get("$Label.c.SelectProd_OPLReferrals")+",[OPLBEPages]"+$A.get("$Label.c.SelectProdOPLBEPages")+",[OPLRegistration]"+$A.get("$Label.c.SelectProdOPLRegistrationFee")+",[OPLCampaignFee]"+$A.get("$Label.c.SelectProdOPLCampaignFee")+",[OPLPSAnalytics]"+$A.get("$Label.c.SelectProdOPLPSAnalytics")+",[OPLMSGoogle]"+$A.get("$Label.c.SelectProdOPLMSGoogle")+",[OPLMSChats]"+$A.get("$Label.c.SelectProdOPLMSChats")+",[OPLMSReview]"+$A.get("$Label.c.SelectProdOPLMSReview")+",[OPLAppointmentslite]"+$A.get("$Label.c.OPLAppointmentsGoogle")+",[OPLMSCube]"+$A.get("$Label.c.SelectProdOPLMSCube")+",[OPLMSSocial]"+$A.get("$Label.c.SelectProdOPLMSSocial")+",[ServiceContractLines]"+$A.get("$Label.c.SelectProd_ServiceContractLines")+",[OppDefaultFeatures]"+$A.get("$Label.c.SelectProd_OppDefaultProds")+"?pv0="+oppWraper.objOpp.Plan_Name__c+",[CountryCondition]"+$A.get("$Label.c.CountryCondition")+"?pv0="+quoteId+",[CountryConditionNone]"+$A.get("$Label.c.CountryConditionNone")+"?pv0="+quoteId+"&DS7=7"+"&DocuSignExpireIn=8"+"&LRTF=1"+"&DocuSignEmailSubject=Your BirdEye Contract for Signature"+"&DocuSignEmailBody=Thanks for your interest in BirdEye. Please review and electronically sign your contract."+"&OFN=BirdEye Contract "+newDat;
    //    var opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&id="+oppId+"&QVar0ID="+$A.get("$Label.c.ManualContractFileQuery")+"&TemplateId={QVar0}"+"&DS4=1&DocuSignVisible=1&DocuSignR1ID="+oppWraper.objOpp.Business_Contact__c+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2ID="+oppWraper.objOpp.OwnerId+"&DocuSignR2Type=Carbon+Copy&DocuSignR2Role=Carbon+Copy&DocuSignR2RoutingOrder=2";
    //        var opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474"+"&QVar0ID="+$A.get("$Label.c.ManualContractFinalFileQuery")+"&templateid={QVar0}&QVar0Format=10010&DefaultPDF=1"+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DocuSignVisible=1&DocuSignR1Id="+primaryContactId+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2Id="+salesRepId+"&DocuSignR2Type=Carbon+Copy&DocuSignR2Role=Carbon+Copy&DocuSignR2RoutingOrder=2&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";
    
        //New
//      var opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474"+"&QVar0ID="+$A.get("$Label.c.ManualContractFinalFileQuery")+"&templateid={QVar0}"+sowID+"&QVar0Format=10010&DefaultPDF=1"+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DocuSignVisible=1&DocuSignR1Id="+primaryContactId+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2Id="+salesRepId+"&DocuSignR2Type=Carbon+Copy&DocuSignR2Role=Carbon+Copy&DocuSignR2RoutingOrder=2&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8";
        var opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id="+quoteId+"&QueryId=[MassProductss]0Q_410MAP576636,[BirdeyePrime]0Q_403MAB175255,[ManagePages]0Q_153MAK163125,[ManageBundle]0Q_402MAB291892,[ManageLocReviews]0Q_153MAK163023,[ManageAccReviews]0Q_153MAK163123,[ManageSocial]0Q_153MAK163124,[ManageListings]0Q_153MAK163121,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474"+"&QVar0ID="+$A.get("$Label.c.ManualContractFinalFileQuery")+"&templateid={QVar0}"+sowID+"&QVar0Format=10010&DefaultPDF=1"+"&UF0=1&SC0=1&DefaultPDF=1&FP0=1&OFN="+templateName+"-"+quoteName+"&DocuSignVisible=1&DocuSignR1Id="+birdeye+"&DocuSignR1Type=Signer&DocuSignR1Role=Signer+1&DocuSignR1RoutingOrder=1&DocuSignR2Id="+primaryContactId+"&DocuSignR2Type=Signer&DocuSignR2Role=Signer+2&DocuSignR2RoutingOrder=2&DocuSignR3Id="+salesRepId+"&DocuSignR3Type=Carbon+Copy&DocuSignR3Role=Carbon+Copy&DocuSignR3RoutingOrder=3&DS7=7&AccountId="+accountId+"&DocuSignExpireIn=8&DocuSignEmailSubject=Your BirdEye Contract for Signature - "+accountName; 
        window.location.href = opendURL;
   /*     let action = component.get("c.manualContractForDocuSign");
        action.setParams({
            "quoteId":quoteId
        });
        
        action.setCallback(this, function(res){
            
            let state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                let response = res.getReturnValue();
                if(response!=''){
                    window.location.href = $A.get("$Label.c.DocusignURL")+''+response;
                }                
                
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(res.getError()));
            }else {
                this.showErrorToast(component, event, res.getError()[0]);              
            }
        });
        $A.enqueueAction(action); */
    }
})