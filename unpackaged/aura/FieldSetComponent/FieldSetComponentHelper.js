({
    sendForRecurlyHelper : function(component, event, helper){
        var urlTolaunch = "http://demo-biilling-new.birdeye.com:8080/billing/bizapp/payments?opportunityId=" + component.get("v.recordId");
        //var objCommonWrap = component.get("v.objCommonWrap");
        var impDetailsAvl = true;
        var oppId = component.get("v.OpportunitId");
        
        var action = component.get("c.getOppDetailsBeforePayment");
        action.setParams({
            "oppId":oppId,
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            console.log("::  state :: "+state)
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var objCommonWrap = res.getReturnValue();
                var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
              	var dateContractValue = objCommonWrap.objOpp.Contract_Start_Date__c;
                var contractEndDate = objCommonWrap.objOpp.Account.Current_Contract_End_Date__c;
                
                console.log(objCommonWrap.objAcc.Id);
                if($A.util.isUndefined(objCommonWrap.objOpp.Upsell_Type__c) && $A.util.isEmpty(objCommonWrap.objOpp.Upsell_Type__c))
                {
                 helper.showErrorToast(component, event, "Please fill in the Sub Type before Making Payment");   
                } 
                else if(objCommonWrap.objAcc.Id!=objCommonWrap.objOpp.Business_Contact__r.AccountId){
                    impDetailsAvl = false; 
                    helper.showErrorToast(component, event, "Business Contact is related to different Account.");
                }else if($A.util.isEmpty(objCommonWrap.objAcc.BillingPostalCode) ||(!$A.util.isEmpty(objCommonWrap.objAcc.BillingPostalCode) && objCommonWrap.objAcc.BillingPostalCode.length<5 && (objCommonWrap.objAcc.BillingCountry=='US' ||objCommonWrap.objAcc.BillingCountry=='USA' || objCommonWrap.objAcc.BillingCountry=='United States'))){
                    impDetailsAvl = false; 
                    helper.showErrorToast(component, event, "Account Zip Code is less than 5 digit.Please contact to System Administrator");
                }else if((objCommonWrap.objAcc.Billing_Type__c == 'Location Level Billing' || objCommonWrap.objAcc.Billing_Type__c == 'Hybrid Level Billing') && $A.util.isEmpty(objCommonWrap.objOpp.Billing_Option_Type__c)){
                    impDetailsAvl = false; 
                    helper.showErrorToast(component, event, "For Location/Hybrid Level Billing, please reach out to billing team via case to process this manually.");
                }
                else if((objCommonWrap.objOpp.Upsell_Billing_Type__c=='Contract End Date' || objCommonWrap.objOpp.Upsell_Billing_Type__c=='Next Billing Date') && objCommonWrap.objOpp.Contract_Start_Date__c<today){
                	helper.showErrorToast(component, event, "The Effective Date of this contract is in the past, please create a case for the billing team to complete billing manually.");
                }
				else if((objCommonWrap.objOpp.Upsell_Billing_Type__c=='Immediately') && contractEndDate<today && objCommonWrap.objOpp.Auto_Renewal__c==false){
                	helper.showErrorToast(component, event, "The Effective Date of this contract is in the past, please create a case for the billing team to complete billing manually.");
                }
                else if((objCommonWrap.objOpp.Type=='Existing Business' || objCommonWrap.objOpp.Type=='Renewal') && !$A.util.isEmpty(objCommonWrap.objAcc.Paid_Period_Start_Date__c)  && objCommonWrap.objAcc.Paid_Period_Start_Date__c>today){
                	helper.showErrorToast(component, event, "You cannot do automated payment for this account, please create a billing case as Account is still in free period");
                }/*else if((objCommonWrap.objOpp.Type=='Renewal' || objCommonWrap.objOpp.Type=='Existing Business') && objCommonWrap.objOpp.Account.Auto_Renew__c == true && ( objCommonWrap.objOpp.Upsell_Billing_Type__c=='Next Billing Date' || objCommonWrap.objOpp.Upsell_Billing_Type__c=='Contract End Date') && dateContractValue<today){
                    helper.showErrorToast(component, event, "The Effective Date of this contract is in the past, please create a case for the billing team to complete billing manually.");
                }else if((objCommonWrap.objOpp.Type=='Renewal' || objCommonWrap.objOpp.Type=='Existing Business') && objCommonWrap.objOpp.Account.Auto_Renew__c == false && ((objCommonWrap.objOpp.Upsell_Billing_Type__c=='Next Billing Date' && dateContractValue<today) || ((objCommonWrap.objOpp.Upsell_Billing_Type__c=='Immediately' || objCommonWrap.objOpp.Upsell_Billing_Type__c=='Contract End Date') && contractEndDate<today ))){
                    helper.showErrorToast(component, event, "The Effective Date of this contract is in the past, please create a case for the billing team to complete billing manually.");
                }*/
                else if(!($A.util.isUndefined(objCommonWrap.objOpp.Onboard_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Onboard_Status__c)) && !($A.util.isUndefined(objCommonWrap.objOpp.Payment_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Payment_Status__c) || objCommonWrap.objOpp.Payment_Status__c == 'Failed')){
                    helper.showErrorToast(component, event, "Payment Status and Onboard status should be blank while processing the Payment");
                }
                else if(!($A.util.isUndefined(objCommonWrap.objOpp.Onboard_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Onboard_Status__c))){
                    helper.showErrorToast(component, event, "Onboard status should be blank while processing the Payment");
                }else if(!$A.util.isUndefined(objCommonWrap.isPrimaryQuoteMismatch) && objCommonWrap.isPrimaryQuoteMismatch==true){
                    helper.showErrorToast(component, event, "Primary Quote is not found for the Opportunity, please update the quote to primary.");
                }else{
                	helper.validateBefore(component, event,helper,'makePayment');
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
    
   noTextingRegistration : function(component, event, helper){
    	var action = component.get("c.getPicklistOptions");  
        //action.setStorable();
        action.setParams({
            "objectName":"Account",
            "fieldName":'No_Texting_Registration__c'
        });
        
        action.setCallback(this, function(res){ 
            var state = res.getState(); 
            console.log(":: state :: "+state);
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
        });
        
        $A.enqueueAction(action);

},

    syncOppandQuoteData : function(component, event, helper){
        var oppId = component.get("v.OpportunitId");
        var action = component.get("c.syncOppAndQuote");  
        //action.setStorable();
        action.setParams({
            "oppId":oppId,
            
        });
        
        action.setCallback(this, function(res){ 
            var state = res.getState(); 
            console.log(":: state :: "+state);
        });
        
        $A.enqueueAction(action);
        
    },
    
    onUpserObject : function(component, event, helper){
        var upsertObject = component.get('c.doUpsertObjects');
        upsertObject.setParams({
            "objectData" :  JSON.stringify(component.get('v.sObjectName'))
        });
        upsertObject.setCallback(this, function(response){
            var state = response.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var upsertedRecord = JSON.parse(response.getReturnValue());
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                console.log(response.getError());
            }else{
                console.log('Unknown Error While making DML'
                            + JSON.stringify(response.getError()));
            }
        });
        $A.enqueueAction(upsertObject);
    },
    validateBefore:function(component, event, helper,checkOrigin){
        var impDetailsAvl = true;
        var subTypeAvl = true;
        var oppId = component.get("v.recordId");
        component.set("v.OpportunitId",oppId);
        var action = component.get("c.validateBeforeSending");
        
        action.setParams({
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var objCommonWrap = res.getReturnValue();
                
                var productsDemoed = objCommonWrap.objOpp.Prioritized_Requirements__c;
                var otherDocuments = objCommonWrap.objOpp.Other_Documents__c;
                var contractType = objCommonWrap.objOpp.Contract_Type__c;
                var leadSource = objCommonWrap.objOpp.LeadSource;
                var campaignSource = objCommonWrap.objOpp.Lead_Campaign__c;
                //var cpqOpp = objCommonWrap.objOpp.Is_CPQ_Opp__c;
                var accountCPQ = objCommonWrap.objOpp.Account.Is_CPQ_Account__c;
                var upsellType = objCommonWrap.objOpp.Upsell_Type__c;
                
				
                 if($A.util.isUndefined(objCommonWrap.objOpp.Upsell_Type__c) && $A.util.isEmpty(objCommonWrap.objOpp.Upsell_Type__c) && checkOrigin=='sendPaymentLink')
                 {
                    subTypeAvl = false; 
                 }
                
                if (checkOrigin=='sendPaymentLink' && !subTypeAvl)
                {
                 helper.showErrorToast(component, event, "Please fill in the Sub Type before sending Payment Link");   
                }

                //alert(":: missingOppId :: "+objCommonWrap.missingOppId);
                //var clientName =objCommonWrap.objAcc.CRM__c;
                var clientName;
                if(objCommonWrap.objAcc.CRM_Detail__c != undefined){
                    clientName =objCommonWrap.objAcc.CRM_Detail__r.Name;
                }
                var intType =objCommonWrap.objAcc.Integration_Type__c;                    
                var selectedVersion = objCommonWrap.objAcc.CRM_Version__c;
                //var paymentSystem = objCommonWrap.objOpp.Payment_System__c;
                //var billingSystem = objCommonWrap.objOpp.Billing_System__c;
                //var paymentSystem = objCommonWrap.objAcc.Payment_System_Acc__c;
                //var billingSystem = objCommonWrap.objAcc.Billing_System_Acc__c;
                var onboardCall = objCommonWrap.objAcc.Onboard_Scheduled_For__c;
                //var versionOption = objCommonWrap.objAcc.CRM__c;
                //var intgerationOption =objCommonWrap.objAcc.CRM__c;
                var website =objCommonWrap.objAcc.Website;
                var expectedCheckin = objCommonWrap.objAcc.Number_of_New_Customers_Month__c;
                var desiredOutCome = objCommonWrap.objAcc.Desired_Outcome__c;
                var Industry = objCommonWrap.objAcc.Industry;
                var businessType=objCommonWrap.objAcc.Business_Type__c;
                var crmOther='';
                var implementationPlan='';
                let customerSegment=objCommonWrap.objAcc.Customer_Segment__c;
                let abnNumber = objCommonWrap.objAcc.ABN_NZBN_VAT_Number__c;
                var Recordtype =component.get("v.objCommonWrap.objOpp.RecordType.Name");
                console.log('customerSegment-->'+customerSegment);
                if(intType=='Manual Check-in' || intType=='Google Sheet' || intType=='Manual Excel Upload'){
                    implementationPlan=objCommonWrap.objAcc.Implementation_Plan__c;
                }
                
                if(clientName=='Others'){
                    crmOther=objCommonWrap.objAcc.Other_CRM__c;
                }
                
                if(checkOrigin=='generateProposal')
                {
                    var recordTypeName = component.get("v.recordTypeName");
                    console.log(":: recordTypeName :: "+recordTypeName);
                    if(recordTypeName == 'Channel'){
                        var genProposal = event.getSource().get("v.value");
                        var oppWraper =component.get("v.generateProposalWrapper");
                        console.log(oppWraper.templateId+"::oppWraper.templateId --- oppWraper.objOpp.Plan_Name__c :: "+oppWraper.objOpp.Plan_Name__c);
                        if(($A.util.isUndefined(oppWraper.templateId) && $A.util.isEmpty(oppWraper.templateId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingTempId);
                        }else if(($A.util.isUndefined(oppId) && $A.util.isEmpty(oppId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingOppId);
                        }else{
                           //BIRDEYE-91579
                           //BIRDEYE-106484
                            let currentUser = $A.get("$SObjectType.CurrentUser.Id");
                            let manualContractLegel = $A.get("$Label.c.Manual_Contract_Legal_Team");
                            //BIRD-84983
                          	if(objCommonWrap.objOpp.Manual_Contract__c && (!(objCommonWrap.objOpp.Manual_Contract_Status__c == 'Resolved' || objCommonWrap.objOpp.Manual_Contract_Status__c == 'Approved') || (!objCommonWrap.objOpp.CombinedAttachments || objCommonWrap.objOpp.CombinedAttachments.length < 0)) && !((manualContractLegel && manualContractLegel.includes(currentUser)) || (objCommonWrap.profileName == 'Marketing Operation' || objCommonWrap.profileName == 'System Administrator' )) ){
                                helper.showErrorToast(component, event, "You are not authorized to Send Proposal for this Manual Contract at this time as contract is not yet finalized by Legal team");
                            }
                            else if(objCommonWrap.objOpp.Manual_Contract__c && objCommonWrap.objOpp.CombinedAttachments && objCommonWrap.objOpp.CombinedAttachments.length > 0 ){

							}
                          /*  else if(objCommonWrap.objOpp.Manual_Contract__c){

                                } 
                                else{

                                    
                                }*/
                           
                        }
                    }else{
                        var genProposal = event.getSource().get("v.value");
                        var oppWraper =component.get("v.generateProposalWrapper");
                        console.log(":: oppWraper.objOpp.Plan_Name__c :: "+oppWraper.objOpp.Plan_Name__c);
                        if(($A.util.isUndefined(oppWraper.templateId) && $A.util.isEmpty(oppWraper.templateId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingTempId);
                        }else if(($A.util.isUndefined(oppId) && $A.util.isEmpty(oppId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingOppId);
                        }else{

                           
                            let currentUser = $A.get("$SObjectType.CurrentUser.Id");
                            let manualContractLegel = $A.get("$Label.c.Manual_Contract_Legal_Team");
                            //BIRD-84983
                          /*  if(objCommonWrap.objOpp.Manual_Contract__c && objCommonWrap.objOpp.CombinedAttachments && objCommonWrap.objOpp.CombinedAttachments.length > 0){

							}*/
                            
                            if(objCommonWrap.objOpp.Manual_Contract__c && (!(objCommonWrap.objOpp.Manual_Contract_Status__c == 'Resolved' || objCommonWrap.objOpp.Manual_Contract_Status__c == 'Approved') || (!objCommonWrap.objOpp.CombinedAttachments || objCommonWrap.objOpp.CombinedAttachments.length < 0)) && !((manualContractLegel && manualContractLegel.includes(currentUser)) || (objCommonWrap.profileName == 'Marketing Operation' || objCommonWrap.profileName == 'System Administrator' )) ){
                                helper.showErrorToast(component, event, "You are not authorized to Send Proposal for this Manual Contract at this time as contract is not yet finalized by Legal team");
                            }
                          /*  else if(objCommonWrap.objOpp.Manual_Contract__c && objCommonWrap.objOpp.CombinedAttachments && objCommonWrap.objOpp.CombinedAttachments.length > 0 ){

							}
                            else{

                                  if(objCommonWrap.objOpp.SMB_Self_Serve_Flow__c== true && (objCommonWrap.objOpp.Onboard_Status__c=='Scheduled' || objCommonWrap.objOpp.Onboard_Status__c=='Skipped'))    
                                    {

                                    }
                                else if(objCommonWrap.objOpp.Manual_Contract__c){

                                }
                                    else {

                                    }
                        }*/
                        }
                    }
                }
                
                else if(checkOrigin=='sendDocument')
                {
                    var oppWraper =component.get("v.generateProposalWrapper");
                    var recordTypeName = component.get("v.recordTypeName");
                    //alert(checkOrigin+"::checkOrigin :: -- recordTypeName :: "+recordTypeName)
                    
                    if (recordTypeName == "Direct_Small_Business" && campaignSource != 'tradeshow' && ($A.util.isUndefined(productsDemoed) || $A.util.isEmpty(productsDemoed)))
                    {
  
                        helper.showErrorToast(component, event, objCommonWrap.missingProductsDemoed);
                    }
                    
					else if(recordTypeName != "Direct_Small_Business" && campaignSource != 'tradeshow' && (($A.util.isUndefined(otherDocuments) && $A.util.isEmpty(otherDocuments)) || ($A.util.isUndefined(contractType) && $A.util.isEmpty(contractType))))
                    {
                            helper.showErrorToast(component, event, objCommonWrap.missingOtherDocuments);
                        	helper.showErrorToast(component, event, objCommonWrap.missingContractType);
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
                    
                               /* else if(recordTypeName == "Direct_Small_Business" && ($A.util.isUndefined(paymentSystem) || $A.util.isEmpty(paymentSystem)))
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
                    
                    else if(recordTypeName == 'Channel'){
                        var oppWraper =component.get("v.generateProposalWrapper");
                        //var mapStrToStr = oppWraper.mapStrToStr;
                        var newDat = new Date();
                        console.log(":: sendDocument--oppWraper :: "+oppWraper);
                        if(($A.util.isUndefined(oppWraper.templateId) && $A.util.isEmpty(oppWraper.templateId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingTempId);
                        }else if(($A.util.isUndefined(oppId) && $A.util.isEmpty(oppId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingOppId);
                        }else if(($A.util.isUndefined(oppWraper.objOpp.Business_Contact__c) && $A.util.isEmpty(oppWraper.objOpp.Business_Contact__c))){
                            helper.showErrorToast(component, event, objCommonWrap.missingBusinessCon);
                        }else{
                            //BIRDEYE-91579
                         
                        }
                    }else{
                        var oppWraper =component.get("v.generateProposalWrapper");
                        //var mapStrToStr = oppWraper.mapStrToStr;
                        var newDat = new Date();
                        console.log(":: sendDocument--oppWraper :: "+oppWraper);
                        if(($A.util.isUndefined(oppWraper.templateId) && $A.util.isEmpty(oppWraper.templateId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingTempId);
                        }else if(($A.util.isUndefined(oppId) && $A.util.isEmpty(oppId))){
                            helper.showErrorToast(component, event, objCommonWrap.missingOppId);
                        }else if(($A.util.isUndefined(oppWraper.objOpp.Business_Contact__c) && $A.util.isEmpty(oppWraper.objOpp.Business_Contact__c))){
                            helper.showErrorToast(component, event, objCommonWrap.missingBusinessCon);
                        }else{
                            console.log(":: Launching.....");
                                                    let opendURL='';
                            //below line is for tradeshow flow
                            if(!$A.util.isEmpty(oppWraper.objOpp.Lead_Campaign__c ) && !$A.util.isUndefined(oppWraper.objOpp.Lead_Campaign__c ) && oppWraper.objOpp.Lead_Campaign__c =='tradeshow' && oppWraper.objOpp.Tradeshow_flow__c){
                               var contactname; 
                                if(!$A.util.isEmpty(objCommonWrap.businessConFName) && !$A.util.isUndefined(objCommonWrap.businessConFName)){
                                    contactname= objCommonWrap.businessConFName+' '+ objCommonWrap.businessConLName ;
                                    console.log("contactname"+contactname);
                                }
                                else {
                                    contactname= objCommonWrap.businessConLName ;
                
                                }
                                //Cube changes
                          
                                }
                            else{
                                //cube changes
                   
                            }
                          
                        }
                    }
                }                
                
                // BIRDEYE-91867 -Bypass the channel record type from Implementation Details validation
                 else if(Recordtype != 'Channel'){
                var opptyType =component.get("v.objCommonWrap.objOpp.Type");
                var salesSegment = component.get("v.objCommonWrap.objOpp.Opportunity_Sales_Segment__c");
                     
                if(($A.util.isUndefined(desiredOutCome) || $A.util.isEmpty(desiredOutCome)))
                 {
                    impDetailsAvl = false;	
                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Desired Outcome. You can find the Implementation Details Section under Finalize Sales Path");
                }
                   
                 else if(!(opptyType=='Existing Business' && salesSegment != 'Small Business') && Industry =='Dental' && ($A.util.isUndefined(expectedCheckin) || $A.util.isEmpty(expectedCheckin)))
                 {
                    impDetailsAvl = false;	
                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter New Patients Every Month. You can find the Implementation Details Section under Finalize Sales Path");
                }
                else if(!(opptyType=='Existing Business' && salesSegment != 'Small Business') && Industry !='Dental' && ($A.util.isUndefined(expectedCheckin) || $A.util.isEmpty(expectedCheckin)))
                {
                    impDetailsAvl = false;	
                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter New Customer Every Month. You can find the Implementation Details Section under Finalize Sales Path");
                }
                   
                else if(($A.util.isUndefined(website) || $A.util.isEmpty(website)))
                {
                    impDetailsAvl = false;	
                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter website. You can find the Implementation Details Section under Finalize Sales Path");
                }

					/*else if(($A.util.isUndefined(paymentSystem) || $A.util.isEmpty(paymentSystem)))
                    {
                        impDetailsAvl = false;
                        helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Payment System. You can find the Implementation Details Section under Finalize Sales Path"); 
                    }
                    
                    else if(($A.util.isUndefined(billingSystem) || $A.util.isEmpty(billingSystem)))
                    {
                        impDetailsAvl = false;
                        helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Billing System. You can find the Implementation Details Section under Finalize Sales Path"); 
                    }*/
                    
                        else if(($A.util.isUndefined(clientName) && $A.util.isEmpty(clientName)) || clientName == "--None--")
                        {
                            impDetailsAvl = false;
                            helper.showErrorToast(component, event, "Implementation Details  are missing,Please select CRM Name. You can find the Implementation Details Section under Finalize Sales Path"); 
                        }  
                    
                            else if((($A.util.isUndefined(intType) || $A.util.isEmpty(intType)) || intType == "--None--"))
                            {
                                impDetailsAvl = false;
                                helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Integration Type. You can find the Implementation Details Section under Finalize Sales Path"); 
                            }
                    
                                else if((intType=='Manual Check-in' || intType=='Google Sheet' || intType=='Manual Excel Upload') && ($A.util.isUndefined(implementationPlan) || $A.util.isEmpty(implementationPlan)))
                                {
                                    impDetailsAvl = false;
                                    helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Onbaording Plan. You can find the Implementation Details Section under Finalize Sales Path");
                                }
                    
                                    else if(clientName=='Others' && ($A.util.isUndefined(crmOther) || $A.util.isEmpty(crmOther)))
                                    {
                                        impDetailsAvl = false;
                                        helper.showErrorToast(component, event, "Implementation Details  are missing,Please enter Crm(Other). You can find the Implementation Details Section under Finalize Sales Path");  
                                    }
                
                                        else if(checkOrigin=='scheduleOnboard' && ($A.util.isUndefined(Industry) || $A.util.isEmpty(Industry))){
                                            impDetailsAvl = false;	
                                            helper.showErrorToast(component, event, "Please enter Account Industry,You can find this on Account Record");
                                        }
                                            else if(checkOrigin=='scheduleOnboard' && ($A.util.isUndefined(customerSegment) || $A.util.isEmpty(customerSegment))){
                                                impDetailsAvl = false;	
                                                helper.showErrorToast(component, event, "Customer Segment is missing for the account. Before proceeding please have it updated by Finance.");
                                            }
                                            else if(checkOrigin=='scheduleOnboard' && objCommonWrap.objOpp.Type=='New Business' && objCommonWrap.objAcc.Birdeye_Entity__c=='Birdeye US' && ($A.util.isUndefined(abnNumber) || $A.util.isEmpty(abnNumber))  && ($A.util.isUndefined( objCommonWrap.objAcc.No_Texting_Registration__c) || $A.util.isEmpty( objCommonWrap.objAcc.No_Texting_Registration__c))){
                                                impDetailsAvl = false;	
                                                helper.showErrorToast(component, event, "Please enter business/tax registration number or select an option for 10DLC registration type(US).");
                                            }
                     
                     				
                 			}
                
                
              if(checkOrigin=='scheduleOnboard' && impDetailsAvl){
                  
                  
                    //var urlTolaunch = "http://demo-biilling-new.birdeye.com:8080/billing/bizapp/onboarding?opportunityId="+component.get("v.recordId");
                    //var urlTolaunch = "http://billingui.birdeye.com/billing/bizapp/onboarding?opportunityId="+component.get("v.recordId");
                    
                    var urlTolaunch=$A.get("$Label.c.UrlTolaunch_Schedule_Onboard")+ component.get("v.recordId")+'&cpqOpp=true';
                  window.open(urlTolaunch);
                    
                }else if(checkOrigin=='makePayment' && impDetailsAvl){
                    console.log($A.get("$Label.c.UrlTolaunch_Make_Payment"));	 
                    //var urlTolaunch = "http://demo-biilling-new.birdeye.com:8080/billing/bizapp/payments?opportunityId=" + component.get("v.recordId");
                    //var urlTolaunch = "http://billingui.birdeye.com/billing/bizapp/payments?opportunityId=" + component.get("v.recordId");
                    var billingSelectedOption =  component.get("v.billingSelectedOption");
        			var childLocationName =  component.get("v.childLocationName");
                    var urlTolaunch=$A.get("$Label.c.UrlTolaunch_Make_Payment");
                    
                    urlTolaunch = urlTolaunch+component.get("v.recordId")+'&cpqOpp=true';
                    
                    if(billingSelectedOption=='Location Level Billing-Separate Billing'){
                        urlTolaunch = urlTolaunch+'&locno='+childLocationName;
                    }
                    console.log(component.get("v.recordId"));   
                    console.log(":: sendForRecurly ::"+urlTolaunch);
                    window.open(urlTolaunch);
                }
                
                
                else if (checkOrigin=='sendPaymentLink' && impDetailsAvl && subTypeAvl)
                {
                    if(!($A.util.isUndefined(objCommonWrap.objOpp.Onboard_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Onboard_Status__c)) && !($A.util.isUndefined(objCommonWrap.objOpp.Payment_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Payment_Status__c) || objCommonWrap.objOpp.Payment_Status__c == 'Failed')){
                        helper.showErrorToast(component, event, "Payment Status and Onboard status should be blank before sending payment link");

                    }
                    else if(!($A.util.isUndefined(objCommonWrap.objOpp.Onboard_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Onboard_Status__c))){
                        helper.showErrorToast(component, event, "Onboard status should be blank before sending payment link");

                    }
                    else if(!($A.util.isUndefined(objCommonWrap.objOpp.Payment_Status__c) || $A.util.isEmpty(objCommonWrap.objOpp.Payment_Status__c) || objCommonWrap.objOpp.Payment_Status__c == 'Failed')){
                        helper.showErrorToast(component, event, "Payment status should be blank before sending payment link");
                    }
                    else{
                    	component.set("v.ShowContactforpayment", true);
                    }
                    
                }
                
                if(checkOrigin=='openLocationLevelForm' && impDetailsAvl){
                    component.set("v.isLocationPayment", true);
                }
            }
            else if(state==='INCOMPLETE'){
                //impDetailsAvl= false;
            }
                else if(state ==='ERROR'){
                    //impDetailsAvl= false;
                }
        });
        $A.enqueueAction(action);
        //return impDetailsAvl;
        
    },
    
    
    getCRMdetailHelper:function(component, event, helper){
        var action = component.get("c.getCRMDetail");
        
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS')){
                var response = res.getReturnValue();
                component.set("v.crmWrapObj", response);
                component.set("v.mapofCRMNameId", response.mapofCRMNameToId);
                // alert('Integration Wrapper '+response.mapofCRMIntgeration);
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
    
    checkAccountNumberHelper : function(component, event, helper){
        
        
        var oppId = component.get("v.recordId");
        component.set("v.OpportunitId",oppId);
        var action = component.get("c.checkAccountNumber");
        
        action.setParams({
            "oppId":oppId
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                //alert('Implementation type'+response.objAcc.Implementation_Type__c);
                console.log("::: response objAcc ::: "+JSON.stringify(response));
                component.set("v.objCommonWrap", response);
                component.set("v.ApprovalStatus",response.contractApprovalStatus);
                
            /*    if(response.hasPilotManualContract && response.objOpp.Is_CPQ_Opp__c && response.objOpp.Opportunity_Sales_Segment__c == 'Channel'){
                    component.set("v.hideMakePayment", true);
                } */

                 //BIRD-53431
                if((response.objOpp.Annual_Revenue__c && response.objOpp.Annual_Revenue__c < 0)
                   && ((response.objOpp.Type == 'Existing Business' && response.objOpp.Upsell_Type__c == 'Cancellation') 
                      || (response.objOpp.Type == 'Renewal' && response.objOpp.Upsell_Type__c == 'AS IS') ) && response.objOpp.Opportunity_Sales_Segment__c != 'Channel'){
                    component.set("v.isChurnOpp", true);
                }
                
                if(response.objOpp.Type == 'Renewal' && response.objOpp.Upsell_Type__c == 'AS IS'){
                   component.set("v.isCpqRenewalAsIs", true); 
                }
                
                //Sent payment Link- Start
                /* BIRDEYE-123754 */
                let accFields = [];
                accFields.push('ABN_NZBN_VAT_Number__c');
                component.set("v.accFields", accFields);
                /* BIRDEYE-123754 */
                
                /* BIRDEYE-126218 */               
                let accPartnerFields = [];
                accPartnerFields.push('Partner_s_Clients_Locations__c');
                component.set("v.accPartnerFields", accPartnerFields);
                /* BIRDEYE-126218 */
                
                /* BIRD-21789 */               
                let accEmployeeFields = [];
                accEmployeeFields.push('NumberOfEmployees');
                component.set("v.accEmployeeFields", accEmployeeFields);
                /* BIRD-21789 */
                
                let oppOnbordingFields = [];
                //oppOnbordingFields.push('Onboarder_Pre_Sales__c');
                //oppOnbordingFields.push('Onboarding_Pre_Sales_Notes__c');
                oppOnbordingFields.push('Solution_Engineer__c');
                oppOnbordingFields.push('Solution_Engineer_Note__c');
                component.set("v.oppOnbordingFields", oppOnbordingFields);
                
                var objCommonWrap=component.get("v.objCommonWrap");
               console.log('objCommonWrap'+objCommonWrap);
                
                /*BIRD-3309*/
                component.set("v.opportunityType",objCommonWrap.objOpp.Type);
                component.set("v.opportunitySalesSegment",objCommonWrap.objOpp.Opportunity_Sales_Segment__c);
                component.set("v.currentDocusignStatus",objCommonWrap.objOpp.Docusign_Status__c);
                component.set("v.businessContactId",objCommonWrap.objOpp.Business_Contact__c);
                component.set("v.productsDemoed",objCommonWrap.objOpp.Prioritized_Requirements__c);
                component.set("v.smbSelfServeOpp",objCommonWrap.objOpp.SMB_Self_Serve_Flow__c);
                if ((objCommonWrap.objOpp.Onboard_Status__c=='Scheduled' || objCommonWrap.objOpp.Onboard_Status__c=='Skipped') && objCommonWrap.objOpp.Web_Checkout_Contract_Generated__c==false && objCommonWrap.objOpp.Payment_Status__c=='Paid')
                {
                   component.set("v.showContractGeneration",true); 
                }
                /*BIRD-3309*/
                
                //BIRD-151927-Start
                if(objCommonWrap.objOpp.SMB_Self_Serve_Flow__c == true && objCommonWrap.objOpp.Opportunity_Sales_Segment__c=='Small Business' && objCommonWrap.objOpp.Type=='New Business' && objCommonWrap.objAcc.Birdeye_Entity__c=='Birdeye US'){
                  component.set("v.smbSelfServeUSOpp",true);  
                }

                if((objCommonWrap.objOpp.Payment_Status__c == 'Paid'  || objCommonWrap.objOpp.Payment_Status__c == 'In progress') && (objCommonWrap.objOpp.Onboard_Status__c==null || objCommonWrap.objOpp.Onboard_Status__c==undefined || objCommonWrap.objOpp.Onboard_Status__c=='' || objCommonWrap.objOpp.Onboard_Status__c=='Skipped' || objCommonWrap.objOpp.Onboard_Status__c=='Not scheduled') && objCommonWrap.objOpp.Docusign_Status__c=='Completed' && objCommonWrap.objOpp.StageName=='Finalize'){
                  component.set("v.showScheduleObButton",true);  
                }
                //BIRD-151927-End
                
                
                component.set("v.AccountCountry",objCommonWrap.objAcc.BillingCountry);
                console.log('Billingcountry11',component.get("v.AccountCountry"));
                console.log('Billingcountry'+objCommonWrap.objAcc.BillingCountry);
                if (objCommonWrap !=null && objCommonWrap.objAcc.BillingCountry !=null){
                helper.countrybasedtimezone(component, event);	
                console.log('countrytoday'+component.get('v.today'));
                }    
                 //Sent payment Link -End 
                //alert('recordtyepe--->Name'+JSON.stringify(response.objOpp.RecordType.DeveloperName));
                
                if(!($A.util.isUndefined(response) &&  $A.util.isUndefined(response.objOpp.Recordtype.DeveloperName))){
                    //alert("Recordtyepe-wrapper->",response.objOpp.RecordType.DeveloperName);
                    component.set("v.recordTypeName",response.objOpp.RecordType.DeveloperName);
                    //alert('recordtyepe--->Name--'+component.get("v.recordTypeName"));
                    const industry = ['Beauty', 'Insurance', 'Consumer Services','Business Services','Restaurants'];
                    var levelofapproval=response.objOpp.Levels_of_approval_Needed__c;
                    if(!($A.util.isUndefined(levelofapproval) || $A.util.isEmpty(levelofapproval)) && industry.includes(response.objOpp.Industry__c) && response.objOpp.Opportunity_Sales_Segment__c=='Small Business' && response.objOpp.Type=='New Business' && (response.objOpp.Billing_Frequency__c!='Annual' || response.objOpp.Plan_Name2__c!='Professional Plan')){
                        component.set("v.showIndustryApproval", true);
                    }
                   /* if( response.objOpp.Setup_Fees_Discount__c>20 && response.objOpp.Lead_Campaign__c !='tradeshow' && (response.objOpp.Type=='New Business' || response.objOpp.Upsell_Type__c=='Reactivation' || (response.objOpp.Type=='Existing Business' && response.objOpp.RecordType.Name!= 'Channel'))){
                        component.set("v.showSetupFeeApproval", true);
                    }*/
               //     var levelofapproval=response.objOpp.Levels_of_approval_Needed__c;
                    if(!($A.util.isUndefined(levelofapproval)) && (levelofapproval.includes("1st line manager") || levelofapproval.includes("CFO"))){
                        component.set("v.showSetupFeeApproval", true);
                    }
                    
                }
                  // BIRDEYE-100480 SFDC:Automate a way to send payment link to clients
                  // BIRDEYE-104596-Ability to send multiple payment links->Salesforce
              /* if(!$A.util.isUndefined(response) && response.objOpp.Payment_Status__c =='Payment Link Sent'){
                     component.set('v.DisablepaymentLink', true);
                } */
                
                if(!$A.util.isUndefined(response) && response.existingProductLineItem){
                    component.set("v.showModifyProduct",true);
                }
                //Populating Implementation details
                if(!($A.util.isUndefined(response.objAcc.CRM_Detail__c) && $A.util.isEmpty(response.objAcc.CRM_Detail__c))){
                    component.set("v.crmName", response.objAcc.CRM_Detail__r.Name);
                }
                
                //var integrationMap=component.get("v.Integrationmap");
                // component.set("v.intgerationOption",integrationMap.get(response.objAcc.CRM__c));
                
                if(!($A.util.isUndefined(response.objAcc.CRM_Version__c) && $A.util.isEmpty(response.objAcc.CRM_Version__c))){
                    component.set("v.crmVersion", response.objAcc.CRM_Version__c);
                }
                
                if(!($A.util.isUndefined(response.objAcc.Integration_Type__c) && $A.util.isEmpty(response.objAcc.Integration_Type__c))){
                    component.set("v.intType", response.objAcc.Integration_Type__c);
                }
                
                
                
                if($A.util.isUndefined(response.objAcc.Segment__c) || $A.util.isEmpty(response.objAcc.Segment__c)){
                    component.set("v.currentLocation", "Reseller");
                }
                if($A.util.isUndefined(response.objAcc.AccountNumber) || $A.util.isEmpty(response.objAcc.AccountNumber)){
                    component.set("v.ShowhideonStage",true);
                    component.set("v.isNewBusiness",true);
                    component.set("v.Showhide",true);
                    component.set("v.ShowResellerBusiness",true);
                }
                else if(!($A.util.isEmpty(response.objAcc.AccountNumber)) ){
                  //  component.set("v.Showhide",true);
                    component.set("v.ShowhideonStage",true);
                    component.set("v.isNewBusiness",false);
                    component.set("v.accountNumber",response.objAcc.AccountNumber);
                }

                /*if(response.objOpp.Annual_Revenue__c>=25000 && (response.objOpp.StageName=='Align' || response.objOpp.StageName=='Acceptance') && ($A.util.isUndefined(response.objOpp.Solution_Engineer__c))){
                    helper.showErrorToast(component, event, "Executive sponsor and Solution engineer are required as ACV value is exceeded from threshold value.");
                }*/
                
                /*if(response.objOpp.Annual_Revenue__c>=25000 && (response.objOpp.StageName=='Align' || response.objOpp.StageName=='Acceptance') && (response.objOpp.RecordType.Name != 'Direct - Small Business') && ($A.util.isUndefined(response.objOpp.Solution_Engineer__c))){
                    helper.showErrorToast(component, event, "Executive sponsor and Solution engineer are required as ACV value is exceeded from threshold value.");
                }*/

				//BIRDEYE-104005 - Streamline Sales Process Changes 
                if(response.objOpp.ACV_USD__c >=10000 && (response.objOpp.StageName=='Discovery' || response.objOpp.StageName=='Align' || response.objOpp.StageName=='Acceptance') && (response.objOpp.RecordType.Name != 'Direct - Small Business') && $A.util.isUndefined(response.objOpp.Solution_Engineer__c) && response.objOpp.Type=='New Business'){
                    helper.showErrorToast(component, event, "Solution Engineer is required to move to Align when ACV is greater than $10k USD.");
                }
                
                if(response.objOpp.Type == 'New Business' && response.objOpp.Opportunity_Sales_Segment__c == 'Small Business' && (response.objOpp.Contract_Approval_Status__c == 'Approved' || response.objOpp.Contract_Approval_Status__c == 'In Progress') && !($A.util.isUndefined(response.objAcc.CRM_Detail__c) && $A.util.isEmpty(response.objAcc.CRM_Detail__c)) && response.objOpp.Levels_of_approval_Needed__c  != 'No Approval Required'){
                   component.set("v.disableCRM",true);
                    if(!($A.util.isUndefined(response.objAcc.Integration_Type__c) && $A.util.isEmpty(response.objAcc.Integration_Type__c)))
                    {
                       component.set("v.disableIntegrationType",true);  
                    }
                  
                }
                
                //BIRD-46363-CPQ Changes-Sushant-Start
                /*if(response.objOpp.Is_CPQ_Opp__c == true){
                   component.set("v.isCpqOpp",true);
                }*/
                //BIRD-46363-CPQ Changes-Sushant-End
                
                
                /*  else if(response.businessType=='Multiple Location' && !($A.util.isEmpty(response.objAcc.AccountNumber)) ){
                        component.set("v.Showhide",false);
                        // component.set("v.isNewBusiness",false);
                        // component.set("v.accountNumber",response.objAcc.AccountNumber);
                    }*/
                
                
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
    checkContactHelper:function(component, event, helper){
        var oppId = component.get("v.recordId");
        // alert("oppId"+oppId);
        
        //component.set("v.OpportunitId",oppId);
        var action = component.get("c.checkAccountNumber");
        
        action.setParams({
            "oppId":oppId
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                component.set("v.objCommonWrap", response);
                //alert("Response"+component.get("v.objCommonWrap.ContactId"));
                var con=component.get("v.objCommonWrap.ContactId");
                
                /*New Change for placing Validation on recordtype*/
             //if(response.objOpp.Account_Segment__c=='Small Business' && response.objOpp.RecordType.Name!='Direct' && response.profileName!='System Administrator' && response.profileName!='Support Manager' && response.profileName!='CSM Support User' && response.profileName!='Standard Support User'  && response.profileName!='Onboard Support Rep' && response.profileName!='Channel CSM Support Manager'  && response.profileName != "Sales Operation"){
               
                
                //BIRD-53431
                if((response.objOpp.Annual_Revenue__c && response.objOpp.Annual_Revenue__c < 0)
                   && ((response.objOpp.Type == 'Existing Business' && response.objOpp.Upsell_Type__c == 'Cancellation') 
                      || (response.objOpp.Type == 'Renewal' && response.objOpp.Upsell_Type__c == 'AS IS') ) && response.objOpp.Opportunity_Sales_Segment__c != 'Channel'){
                    component.set("v.isChurnOpp", true);
                }
                
			  if(response.objOpp.Account_Segment__c=='Small Business' && response.objOpp.RecordType.Name!='Direct - Small Business' && response.objOpp.RecordType.Name!='Direct - UpMarket' && response.profileName!='System Administrator' && response.profileName!='Support Manager' && response.profileName!='CSM Support User' && response.profileName!='Standard Support User'  && response.profileName!='Onboard Support Rep' && response.profileName!='Channel CSM Support Manager'  && response.profileName != "Sales Operation"){
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire(); 
                }
                
                //else if((response.objOpp.Account_Segment__c=='Mid Market' || response.objOpp.Account_Segment__c=='Enterprise') && response.objOpp.RecordType.Name!='Direct' && response.profileName!='System Administrator' && response.profileName!='Support Manager' && response.profileName!='CSM Support User' && response.profileName!='Standard Support User'  && response.profileName!='Onboard Support Rep' && response.profileName!='Channel CSM Support Manager'  && response.profileName != "Sales Operation"){
                    
                else if((response.objOpp.Account_Segment__c=='Mid Market' || response.objOpp.Account_Segment__c=='Enterprise') && response.objOpp.RecordType.Name!='Direct - Small Business' && response.objOpp.RecordType.Name!='Direct - UpMarket' && response.profileName!='System Administrator' && response.profileName!='Support Manager' && response.profileName!='CSM Support User' && response.profileName!='Standard Support User'  && response.profileName!='Onboard Support Rep' && response.profileName!='Channel CSM Support Manager'  && response.profileName != "Sales Operation"){

                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                        "type": 'error' 
                    }); 
                    toastEvent.fire();
                    
                }else if(response.objOpp.Account_Segment__c=='Channel' && response.objOpp.RecordType.Name!='Channel' && response.profileName!='System Administrator' && response.profileName!='Support Manager' && response.profileName!='CSM Support User' && response.profileName!='Standard Support User'  && response.profileName!='Onboard Support Rep' && response.profileName!='Channel CSM Support Manager'  && response.profileName != "Sales Operation"){
                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": 'You are not allowed to update Opportunity as the recordtype and Account sales segment are different.', 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                    } 
                /*New Change for placing Validation on recordtype*/
                               
                       else{
                            if(con!=null && con!=''){
                                component.set("v.showCB", true);
                            }
                            else{
                                var toastEvent = $A.get("e.force:showToast"); 
                                toastEvent.setParams({ 
                                    // "title": warning, 
                                    "message": 'Please fill the Business contact', 
                                    "type": 'warning' 
                                }); 
                                toastEvent.fire();
                                //alert('')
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
    converttomultiloc:function(component, event, helper){
        
        var accNumber = component.get("v.accountNumber");
        var oppId = component.get("v.recordId");
        
        var action = component.get("c.convertToMultilocation");
        action.setParams({
            "accountNumber":accNumber,
            "OppId":oppId
        });
        
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                //alert('convert'+response);
                if(response=='Success'){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "message": "Account Converted to Multilocation.",
                        "type": "Success" 
                    });
                    toastEvent.fire();
                    setTimeout(function(){ location.reload(); }, 2000);
                }
                else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "message": "There was issue in converting this Account.Please contact System Administrator",
                        "type": "Error"  
                    });
                    toastEvent.fire();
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
    
    /* helperGetAccount : function(component, event, helper){
        
        var objCommonWrap = component.get("v.objCommonWrap");
        console.log(":: objCommonWrap :: "+JSON.stringify(objCommonWrap));
        var oppId = component.get("v.recordId");
        console.log(":: oppId :: "+oppId);
        var selectLocation=component.get("v.currentLocation");
        console.log(":: selectLocation :: "+selectLocation);
        var action = component.get("c.getAccount");
        action.setParams({
            "oppId":oppId,
            "businessType":selectLocation,
            "objComWrap":JSON.stringify(objCommonWrap)
        });
        console.log(":: oppId111 :: "+oppId);
        action.setCallback(this, function(res){
            console.log(":: action :: "+action);
            var state = res.getState();
            console.log(":: state doinit :: "+state);
            var response = res.getReturnValue();
            console.log(":: response :: "+JSON.stringify(response));
            component.set("v.showSpinner", false);
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                
                if(!($A.util.isUndefined(response) && $A.util.isEmpty(response))){
                    if($A.util.isUndefined(response.retMessage) || $A.util.isEmpty(response.retMessage)){
                        //alert("Account Number is updated successfully...");
                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({
                            "title": "Success!", 
                            "message": "Account is updated successfully...", 
                            "type": "success" 
                        }); 
                        toastEvent.fire();
                        component.set("v.buttonLabel", "Update Business");
                        $A.get('e.force:refreshView').fire();
                        component.set("v.isOpen", false);
                    }else{
                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "title": "Error!", 
                            "message": response.retMessage, 
                            "type": "Error" 
                        }); 
                        toastEvent.fire();
                        //alert(response.retMessage);
                    } 
                }else{
                    var toastEvent = $A.get("e.force:showToast"); 
                    toastEvent.setParams({ 
                        "title": "Error!", 
                        "message": "Something went wrong, Please contact to System Admin", 
                        "type": "Error" 
                    }); 
                    toastEvent.fire();
                }
                
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        
        $A.enqueueAction(action);
    },*/
    /* validateInputHelper : function(component, event, helper){
        var validate = false;
        var accName = component.get("v.objCommonWrap.objAcc.Name");
        var phone = component.get("v.objCommonWrap.objAcc.Phone");
        var billingStreet = component.get("v.objCommonWrap.objAcc.BillingStreet");
        var billingCity = component.get("v.objCommonWrap.objAcc.BillingCity");
        var billingPostalCode = component.get("v.objCommonWrap.objAcc.BillingPostalCode");
        var billingState = component.get("v.objCommonWrap.objAcc.BillingState");
        var billingCountry = component.get("v.objCommonWrap.objAcc.BillingCountry");
        
        //alert(":: Name :: "+accName);
        if($A.util.isUndefined(accName) || $A.util.isEmpty(accName)){
            validate = true;
            this.validationMessage(component, event, "Name is required");
        }
        
        if(component.get("v.currentLocation") == 'Single Location'){
            if($A.util.isUndefined(phone) || $A.util.isEmpty(phone)){
                validate = true;
                this.validationMessage(component, event, "Phone is required");
            }
        }
        
        if($A.util.isUndefined(billingStreet) || $A.util.isEmpty(billingStreet)){
            validate = true;
            this.validationMessage(component, event, "Business Address is required");
        }
        
        if($A.util.isUndefined(billingCity) || $A.util.isEmpty(billingCity)){
            validate = true;
            this.validationMessage(component, event, "City is required");
        }
        
        if($A.util.isUndefined(billingPostalCode) || $A.util.isEmpty(billingPostalCode)){
            validate = true;
            this.validationMessage(component, event, "Zip code is required");
        }
        
        if($A.util.isUndefined(billingState) || $A.util.isEmpty(billingState)){
            validate = true;
            this.validationMessage(component, event, "State is required");
        }
        if($A.util.isUndefined(billingCountry) || $A.util.isEmpty(billingCountry)){
            validate = true;
            this.validationMessage(component, event, "Country is required");
        }
        return validate;
    },*/
    
    showContract:function(component, event, helper){
        var oppId = component.get("v.recordId");
        var action = component.get("c.checkContractStatus");
        action.setParams({
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            console.log(":: action :: "+action);
            var state = res.getState();
            console.log(":: state doinit :: "+state);
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                console.log(":: helpershowContract response :: "+JSON.stringify(response));
                
                if(response == 'Approved' || response == 'Pre Approved'){
                    component.set("v.showSendContract",true);
                }
                else{
                    component.set("v.showSendContract",false);
                }
            }
        });
        $A.enqueueAction(action);
        
    },
    
    validationMessage : function(component, event, msg){
        //alert("msg.."+msg);
        var toastEvent = $A.get("e.force:showToast"); 
        toastEvent.setParams({ 
            "title": "Error!", 
            "message": msg, 
            "type": "Error" 
        }); 
        toastEvent.fire();
    },
    /*helperSendForDocuSign : function(component, event, msg){
        var oppId = component.get("v.recordId");
        var action = component.get("c.checkContractStatus");
        action.setParams({
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            console.log(":: action :: "+action);
            var state = res.getState();
            console.log(":: state doinit :: "+state);
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                console.log(":: helperSendForDocuSign response :: "+JSON.stringify(response));
                
                if(response == 'Approved' || response == 'Auto Approved'){
                    window.open("/apex/OpenDocuSignLink?oppId="+oppId);
                }else{
                    var resp;
                    if(response == 'In Progress'){
                        alert("This is already in approval stage");
                    }else{
                        resp = confirm("This is rejected, Please submit for Approval");
                    }
                    if(resp){
                        this.fireApprovalProcess(component, event);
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
    fireApprovalProcess : function(component, event){
        var oppId = component.get("v.recordId");
        var action = component.get("c.callApprovalProcess");
        action.setParams({
            "oppId":oppId
        });
        action.setCallback(this, function(res){
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                alert(response);
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                
            }
        });
        $A.enqueueAction(action);
    },*/    
    submitforApprovalHelper : function(component, event){
        
        var oppId = component.get("v.recordId");
        var action = component.get("c.submitForApprovalNew");
        action.setParams({
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                console.log(":: submitforApprovalHelper response . :: "+response);
                component.set('v.showConfirmDialogBtn',false);
                component.set('v.showConfirmDialogMsg','Opportunity has been submitted for approval');
                component.set("v.ApprovalStatus","In Progress");
                //$A.get('e.force:refreshView').fire();
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else if(state ==='ERROR'){
                component.set('v.showConfirmDialogBtn',false);
                component.set('v.showConfirmDialogMsg','There was an error while submitting for approval, Please contact to System Administrator.');               
            }
        });
        $A.enqueueAction(action);
    },
    //Modified by Naresh, To set field dependancy
    handleChangeCRMHelper : function (component, event, selectedOptionValue, selectedOptionId) {
        
        var items=[];
        var itemsVersion=[];
        var integrationMap=component.get("v.Integrationmap");
        var versionMap=component.get("v.Versionmap");
        
        console.log(":: versionMap :: "+JSON.stringify(versionMap));
        console.log(': selectedOptionValue of :: '+selectedOptionValue);
        console.log(': selectedOptionId of :: '+selectedOptionId);
        console.log(":: integrationMap :: "+JSON.stringify(integrationMap));
        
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
        
        var objCommonWrap = component.get("v.objCommonWrap");
        
        console.log(":: items :: "+JSON.stringify(items));
        console.log(":: itemsVersion :: "+JSON.stringify(itemsVersion));
        console.log(":: itemsVersion length :: "+itemsVersion.length);
        
        //Set Version required if it contains values
        if(itemsVersion.length > 1){
            component.set("v.isVersionReq",true);
        }else{
            component.set("v.isVersionReq",false);
        }
        
        component.set("v.intgerationOption",items);
        component.set("v.versionOption",itemsVersion);
        component.set("v.objCommonWrap", objCommonWrap);
    },
    
    checkRecordLevelAccess: function (component, event, helper) {
        var oppId = component.get("v.recordId");
        var action = component.get("c.checkEditAccess");
        action.setParams({
            "optyId": oppId
        });
        
        action.setCallback(this, function (res) {
            console.log(":: action :: " + action);
            var state = res.getState();
            console.log(":: state  :: " + state);
            if (component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')) {
                var response = res.getReturnValue();
                console.log(":: checkRecordLevelAccess response :: " + JSON.stringify(response));
                
                if (response == true ) {
                    component.set("v.hasEditAccess", true);
                }
                
            }
        });
        $A.enqueueAction(action);
    },
    showSuccessToast : function(component, event, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success Message',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
    showErrorToast : function(component, event, message){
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
     callRestoreHelper : function(component, event){
        
        let objCommonWrap=component.get("v.objCommonWrap");
		let accountNumber=objCommonWrap.objAcc.AccountNumber;
        let action = component.get("c.RestoreAccountApi");
        action.setParams({
            "accountNumber":accountNumber
        });
        
        action.setCallback(this, function(res){
            
            let state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                let response = res.getReturnValue();
                console.log("Response from Server :: "+response);
                if(response==200){
                    component.set('v.showConfirmReactivationBtn',false);
                	component.set('v.showReactivationDialogMsg','Account has been restored to Demo');
                    var oppId = component.get("v.recordId");
                    setTimeout(function(){ window.location.href = "/"+oppId; }, 2000);
                    
                }
                else{
                    component.set('v.showConfirmReactivationBtn',false);
                    component.set('v.showReactivationDialogMsg','There was an error while restoring the Account, Please try again or contact to System Administrator.');               
                }
                
                //$A.get('e.force:refreshView').fire();
            }else if(state==='INCOMPLETE'){
                console.log('User is Offline System does not support drafts '
                            + JSON.stringify(response.getError()));
            }else {
                component.set('v.showConfirmReactivationBtn',false);
                component.set('v.showReactivationDialogMsg','There was an error while restoring the Account, Please try again or contact to System Administrator.');               
            }
        });
        $A.enqueueAction(action);
    },
    
    reOpenOpportunity : function(component, event, helper) {
        
        var todayDateString;
        var now = new Date();
        var timezone = component.get("v.userTimeZone");	
        
        
        $A.localizationService.getDateStringBasedOnTimezone(timezone, now, function(today){	
            
            todayDateString =today;	
        });  	
            
        var today = new Date(todayDateString);
        today.setHours(0, 0, 0, 0);
        
        var temp = new Date(component.get("v.closeDate"));
    	temp.setHours(0, 0, 0, 0);
        
        if(temp.getTime() < today.getTime()){
			var toastEvent = $A.get("e.force:showToast"); 
                toastEvent.setParams({ 
                    "title": "Error!", 
                    "message": "Close date should be today or future date", 
                    "type": "error" 
                }); 
            toastEvent.fire();
            return;
        }
        
        component.set("v.showSpinner", true);
        var action = component.get("c.reOpenOpportunity");
        action.setParams({
            "oppId" : component.get("v.recordId"),
            "prevStageName" : component.get("v.prevStage"),
            "closeDate" : component.get("v.closeDate")
        });
        
        
        action.setCallback(this, function(response){
            
            var state = response.getState();
            console.log("---state-----",state);
            
            console.log('response.getReturnValue()',response.getReturnValue());
            if(state == "SUCCESS"){
                component.set("v.isModalOpenForReOpenOpp", false);
                component.set("v.showSpinner", false);
                window.location.reload();
            }
            else if(state === "ERROR"){
                var errors = action.getError();
               let i = 0;
                let errorMessages = '';
               
               for(i = 0; i < errors.length ; i++){
                    if(errors[i].message){
                        errorMessages = errorMessages + errors[i].message;
                    }
                }
                  var toastEvent = $A.get("e.force:showToast"); 
                toastEvent.setParams({ 
                    "title": "Error!", 
                    "message": errorMessages, 
                    "type": "error" 
                }); 
                toastEvent.fire();
                component.set("v.isModalOpenForReOpenOpp", false);
                component.set("v.showSpinner", false);
            }
            else if (state === "INCOMPLETE") {
                console.log('No response from server');
            } 

        });
        $A.enqueueAction(action);
    
        
    },
    countrybasedtimezone: function(component, event) {  	
      var todayDate;	
     var now = new Date();	
   var Billingcountry = component.get("v.AccountCountry");	
    console.log('Billingcountry22'+Billingcountry);    
    if(Billingcountry.toUpperCase() === 'UNITED STATES' || Billingcountry.toUpperCase() === 'CANADA' || Billingcountry.toUpperCase() === 'USA' || Billingcountry.toUpperCase() === 'US' || Billingcountry.toUpperCase() === 'MEXICO'){	
        var timezone2='America/Los_Angeles';	
        $A.localizationService.getDateStringBasedOnTimezone(timezone2, now, function(today){	
console.log(today);	
         todayDate =today;	
        });  	
    }	
    else if ( Billingcountry.toUpperCase() === 'AUSTRALIA'){	
         var timezone2='Australia/Sydney';	
       $A.localizationService.getDateStringBasedOnTimezone(timezone2, now, function(today){	
console.log(today);	
         todayDate =today;	
        });  	
    }	
    else if ( Billingcountry.toUpperCase() === 'NEW ZEALAND'){	
         var timezone2='Pacific/Auckland';	
         $A.localizationService.getDateStringBasedOnTimezone(timezone2, now, function(today){	
console.log(today);	
         todayDate =today;	
        });  	
    }	
     //BIRDEYE-118852
    else if ( Billingcountry.toUpperCase() === 'UNITED KINGDOM' || Billingcountry.toUpperCase() === 'UK'){	
       var timezone2='Europe/London';	
         $A.localizationService.getDateStringBasedOnTimezone(timezone2, now, function(today){	
console.log(today);	
         todayDate =today;	
        });  	
    }	
       component.set("v.today", todayDate);	
    console.log("todayDate0",todayDate);	
},
    
    callManualContract : function(component, event){
        
        var oppId = component.get("v.recordId");
        //BIRD-84983
        var newDat = new Date();
        var oppWraper =component.get("v.generateProposalWrapper");
          
   /*     let action = component.get("c.manualContractForDocuSign");
        action.setParams({
            "opportunityId":oppId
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
                helper.showErrorToast(component, event, res.getError()[0]);              
            }
        });
        $A.enqueueAction(action);   */
    },
    
    sendWebFlow : function(component, event, helper) {
        
        var oppId = component.get("v.recordId");
        var action = component.get("c.sendSbFlowInfo");
        action.setParams({
            "oppId":component.get("v.recordId")
        });
        action.setCallback(this, function(res){
            
            var state = res.getState();
            var responseCode = res.getReturnValue();
            console.log(state);
            console.log('Response code -'+responseCode);
            if(state === 'SUCCESS'){
                if(responseCode === 202)
                {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "type":"success",
                        "title": "Success!",
                        "message": "The Contract link has been sent successfully to the customer."
                    });
                    toastEvent.fire();
                    location.reload();
                }
                
                else
                {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "type":"error",
                        "title": "Error!",
                        "message": "The Contract link cannot be sent to the customer, Please contact the system administrator."
                    });
                    toastEvent.fire();   
                }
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
                        "message": "The Contract link cannot be sent to the customer, Please contact the system administrator."
                    });
                    toastEvent.fire();
                }
            $A.get('e.force:refreshView').fire();
        });
        $A.enqueueAction(action);
        
    },
    oppSALVPApproval : function(component, event) {
		component.set("v.isLoader", true);
        var OpporId = component.get("v.OpportunitId");
        var action = component.get("c.submitForSALVPApproval");
        action.setParams({
            "oppId": OpporId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resVal = response.getReturnValue();
                if(resVal=='Success'){
                    this.showSuccessToast(component, event,'Your opportunity has been successfully submitted for review by the Segment Sales leadership. You will receive an email confirmation when it is approved/rejected.');
                    setTimeout(function(){ window.location.reload(); }, 5000);
                }else{
                    component.set("v.isLoader", false);
                    this.showErrorToast(component, event, resVal);
                }
            }else {
                component.set("v.isLoader", false);
            }

        });
        $A.enqueueAction(action);
	},
    
    oppSALVPdata : function(component, event,callfor) {
		component.set("v.isLoader", true);
        
        var OpporId = component.get("v.OpportunitId");
        var action = component.get("c.SALOpportunityData");
        action.setParams({
            "oppId": OpporId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resVal = response.getReturnValue();
                var message = '';
                var segment = resVal.Opportunity_Sales_Segment__c;
                if(callfor=='VPApproval'){
                    
                    /*if(resVal.Challenges__c=='' || resVal.Challenges__c==null){
                        message += ' Benefit: Customer Pain,';                
                    }*/
                    if(resVal.Benefit_Attempts_to_fix__c=='' || resVal.Benefit_Attempts_to_fix__c==null){
                        message += ' Benefit: Customer Pain & Attempts to fix,';
                    }
                    if((resVal.Economic_Impact__c=='' || resVal.Economic_Impact__c==null ) && segment != '' && segment != 'Small Business'){
                        message += ' RoI: Quantified Cost of Pain,';
                    }
                    if(resVal.ROI_Budget__c=='' || resVal.ROI_Budget__c==null){
                        message += ' RoI: Budget,';
                    }
                    if((resVal.Personal_Priority__c=='' || resVal.Personal_Priority__c==null ) && segment != '' && segment != 'Small Business' ){
                        message += ' Intent: Compelling Event,';
                    }
                    if(resVal.Intent_Timing__c=='' || resVal.Intent_Timing__c==null ){
                        message += ' Intent: Timing,';
                    }
                    if(resVal.Decision_Process__c=='' || resVal.Decision_Process__c==null){
                        message += ' Decision Process,';
                    }
                    if(resVal.Decision_Criteria__c=='' || resVal.Decision_Criteria__c==null){
                        message += ' Decision Criteria,';
                    }
                    
                    if(message!=''){
                        component.set("v.isLoader", false);
                        //event.preventDefault();
                        message = message.substring(0, message.length - 1);
                        message = 'Please enter value in required fields : '+message;
                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": message, 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                    }else{
                        this.oppSALVPApproval(component, event);
                    }
                }
                
                if(callfor=='demoHeld'){
                    if(!(resVal.Intent_Timing__c=='' || resVal.Intent_Timing__c==null)){
                        if(resVal.Type=='New Business' && (resVal.Opportunity_Sales_Segment__c=='Small Business' || resVal.Opportunity_Sales_Segment__c=='Mid Market') && resVal.Intent_Timing__c!='1 month'){
                            message='Intent: Timing is more than 1 month, change the timing to 1 month.';
                        }
                    }
                    
                    if(message!=''){
                        var toastEvent = $A.get("e.force:showToast"); 
                        toastEvent.setParams({ 
                            "message": message, 
                            "type": 'error' 
                        }); 
                        toastEvent.fire();
                    }else{
                       component.set("v.isContactModalScreen", true);
                    }
                    component.set("v.isLoader", false);
                }
            }else{
                component.set("v.isLoader", false);
                helper.showErrorToast(component, event, response.getError()[0]);
            }
           
        });
        $A.enqueueAction(action);
	},
    
    helperValidSALUser : function(component, event){
		component.set("v.isLoader", true);
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.getValidUserForApproval");
        action.setParams({
            "oppId": OpportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();                
                component.set("v.isvaliduser",wrapper);
                component.set("v.viewSalesVPApproval", true);
            }else {
                helper.showErrorToast(component, event, response.getError()[0]);
            }
            component.set("v.isLoader", false);
        });
        $A.enqueueAction(action);
	},
    
    sendForDemoApprovalValidation : function(component, event){
		component.set("v.isLoader", true);
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.sendForDemoSQLApprovalValidation");
        action.setParams({
            "oppId": OpportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapVal = response.getReturnValue();  
                if(wrapVal==''){
                    this.sendForDemoApproval(component, event);
                }else{
                    component.set("v.isLoader", false);
                    this.showErrorToast(component, event, wrapVal);
                }
                
            }else {
                component.set("v.isLoader", false);
                this.showErrorToast(component, event, response.getError()[0]);
            }
            
        });
        $A.enqueueAction(action);
	},
    
    sendForDemoApproval : function(component, event){
		component.set("v.isLoader", true);
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.sendForDemoSQLApproval");
        action.setParams({
            "oppId": OpportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                this.showSuccessToast(component, event,'Successfully submitted for Approval.');
                setTimeout(function(){ window.location.reload(); }, 3000);
            }else {
                component.set("v.isLoader", false);
                this.showErrorToast(component, event, response.getError()[0]);
            }
            
        });
        $A.enqueueAction(action);
	},
	
	fetchChurnReasonPicklist: function(component) {
        var action = component.get("c.getSelectedChurnReasons");
        action.setParams({ oppId: component.get("v.recordId") });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var options = response.getReturnValue();
                component.set("v.churnReasonOptions", options);
                if (options && options.length > 0) {
                    component.set("v.showPrimaryChurnReason", true);
                } else {
                    component.set("v.showPrimaryChurnReason", false);
                }
            } else {
                component.set("v.showPrimaryChurnReason", false);
            }
        });
        
        $A.enqueueAction(action);
    }
	
})