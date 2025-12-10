({
    doInit : function(component, event, helper) {
        //alert(component.get("v.recordId"));
        console.log('v.stageName>>',component.get("v.stageName"));
        helper.helperOpportunityContacts(component, event);
        helper.rolePicklist(component, event);
        helper.getOppRecDetail(component, event);
        var oppContactRoleObj = component.get("v.oppContactRoleObj");
        if(component.get("v.stageName") =='Qualify'){
            oppContactRoleObj['Call_Types__c'] = 'Discovery';
        }else{
            oppContactRoleObj['Call_Types__c'] = 'Demo';
        }
        component.set("v.oppContactRoleObj",oppContactRoleObj);
        /*var todayDate = $A.localizationService.formatDate(new Date(), "YYYY/MM/DD");
        component.set("v.setMeetingDate",todayDate);
        console.log("default date - "+component.get("v.setMeetingDate"));*/
    },
    
    saveContractRole : function(component, event, helper) {
        //var selectType = component.find('tableSelectId');        
        var selectedvalidatedData = [];
        var selectType = component.find('tableSelectId');
        var allSelectValid = true;
        var isDecisionAdded = false;
        var isDemoWarning = false;
        var stageName = component.get("v.stageName");
        var callTypeVal = stageName == 'Qualify' ? 'Discovery' : 'Demo';       
        var selectedContactRoles = [];
        var NotselectedContactRoles = [];
        var cntRole = 0;
        var conIdSet = new Set();
        var checkvalue = component.find("checkOCR");
        var OppRec = component.get("v.OppRec");
        var opportunityContactWrap = component.get("v.opportunityContactWrap");
        
        var SolutionEngineerId = component.get("v.SolutionEngineerId");
        console.log('opportunityContactWrap>>>',opportunityContactWrap);
        var isChecked =  component.get("v.isChecked");
        console.log('isChecked>>>',isChecked);
        if(opportunityContactWrap != null && isChecked){
            var listLength = opportunityContactWrap.length;
            for (var i=0; i < listLength; i++) {
                if(opportunityContactWrap[i].isContactSelected){ 
                    var contactId = opportunityContactWrap[i].oppContactRole.ContactId;
                    conIdSet.add(contactId);
                    var metingHeldOn = $A.localizationService.formatDate(component.get("v.setMeetingDate"), "YYYY-MM-DD");
                    opportunityContactWrap[i].oppContactRole.Meeting_Held_On__c = metingHeldOn;
                    selectedContactRoles.push(opportunityContactWrap[i]);
                    if(opportunityContactWrap[i].oppContactRole.Role!='Other' && callTypeVal=='Demo'){
                        cntRole++;
                    }
                    if(opportunityContactWrap[i].oppContactRole.Role!='Other' && callTypeVal=='Discovery'){
                        cntRole++;
                    }
                    
                }else{
                    NotselectedContactRoles.push(opportunityContactWrap[i]);
                }
            }
            if(selectedContactRoles.length>0 && callTypeVal=='Demo' &&  OppRec.Opportunity_Sales_Segment__c=='Small Business' && OppRec.Type=='New Business' && cntRole==0){
                
                helper.showToast(component, event, 'error', 'Error!', 'Atleast one decision maker is required.');
                allSelectValid=false;
            }
            if(selectedContactRoles.length>0 && callTypeVal=='Discovery' &&  OppRec.Opportunity_Sales_Segment__c!='Small Business' && OppRec.Type=='New Business' && cntRole==0){
                
                helper.showToast(component, event, 'error', 'Error!', 'At least one of the contacts on the discovery should have a relevant role (non-other)');
                allSelectValid=false;
            }
        }
        
        if(!isChecked){
            allSelectValid = false;
        }
        if(selectType && selectType.length>0){
            for(var i=0; i<selectType.length; i++){
                if(conIdSet.has(selectType[i].get("v.name"))){  
                    var validity = selectType[i].get("v.validity");
                    selectType[i].checkValidity();                    
                    if(!validity.valid){
                        allSelectValid = false;
                        selectType[i].showHelpMessageIfInvalid();
                        break;
                    }                    
                }
            }
        }
        
        console.log('has Valid   '+allSelectValid);
        if(allSelectValid && selectedContactRoles !=null){
            helper.saveContractRole(component, event, selectedContactRoles,NotselectedContactRoles, SolutionEngineerId);
        }
        if(!allSelectValid && !isChecked){
            helper.showToast(component, event, 'error', 'Error!', 'Atleast one Attended is required, Please Select One of the Contact.');
        }
    },
    createNewContact : function(component, event, helper) {
        
        component.set("v.isModalOpen",true);
        component.set("v.isExistingModalOpen",false);
        
        //alert(component.get("v.recordId"));
    },
    addExistingContact : function(component, event, helper) {
        //alert(component.get("v.recordId"));   
        component.set("v.isExistingModalOpen",true);
        component.set("v.addcontactDisable",true);
        helper.helperAccountContacts(component, event);
    },
    closeModel : function(component, event, helper) {		 
        component.set("v.isExistingModalOpen",false);
        component.set("v.isNonMeetingModalOpen",false);
    },
    closeCreateModel : function(component, event, helper) {
        component.set("v.isModalOpen",false);
        component.set("v.isExistingModalOpen",true);
        var contactObj = component.get("v.contactObj");
        contactObj.FirstName = '';
        contactObj.LastName = '';
        contactObj.Title = '';
        contactObj.Email = '';
        contactObj.Seniority_Level__c = '';
        contactObj.Department__c = '';
        component.set("v.contactObj",contactObj);
        var oppContactRoleObj = component.get("v.oppContactRoleObj");
        oppContactRoleObj.Role = '';        
        component.set("v.oppContactRoleObj",oppContactRoleObj);
        
        
    },
    
    submitDetails : function(component, event, helper) {
        var selectType = component.find('selectId');
        var allSelectValid = true;
        if(selectType){           
            if(selectType.length>0){
                console.log('total selectTypes : '+selectType.length);
                allSelectValid = component.find('selectId').reduce(function (validSoFar, selectCmp) {
                    selectCmp.showHelpMessageIfInvalid();
                    return validSoFar && !selectCmp.get('v.validity').valueMissing;
                }, true);
            }else{
                alert("Inside else");
                selectType.showHelpMessageIfInvalid();
                allSelectValid = !selectType.get('v.validity').valueMissing;
            }
        }
        
        var allValid = component.find('inputId').reduce(function (validSoFar, inputCmp) {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);
        
        console.log("allSelectValid - "+allSelectValid);
        console.log("allValid - "+allValid);
        
        if(allSelectValid && allValid){
            helper.CreateContractAndRole(component, event);
        }
    },
    searchContact : function(component, event, helper) {		 
        
    },
    addContacts : function(component, event, helper) {
        helper.addContacts(component, event);        
    },
    removeItem : function(component, event, helper) {
        helper.removeItem(component, event);
    },
    validateAddContact : function(component, event, helper) {
        var listContactWrap = component.get("v.listContactWrap");
        var isValidDisable = true;
        for(var i=0; i<listContactWrap.length; i++){
            if(listContactWrap[i].isChecked){                
                isValidDisable = false;
                break;
            }
        }
        component.set("v.addcontactDisable",isValidDisable);
    },
    closeMatrix : function(component, event, helper) {
        component.set("v.showSeniorityMatrix",false);
    },
    
    onCheck: function(component, event, helper) {
        var checkCmp = component.find("checkbox");
        var checkboxData = event.getSource();
    },
    
    updateMeetingDate : function(component, event, helper) {
        
        var dateSelected = component.find("meetingDate").get("v.value");
        //var Val = dateSelected.getElement().value;
        console.log("dateSelected - "+dateSelected);
        var meetingDate = $A.localizationService.formatDate(dateSelected, "YYYY/MM/DD");
        component.set("v.setMeetingDate",meetingDate);
    },
    
    saveSelectedContactRole : function(component, event, helper) {        
        var checkbox = event.getSource();
        var isChecked =  checkbox.get("v.checked");
        var dateSelected = checkbox.get("v.value");
        var opportunityContactWrap = component.get("v.opportunityContactWrap");
        component.set("v.isChecked",isChecked);
        console.log("dateSelected - "+JSON.stringify(dateSelected));
        console.log("isChecked - "+isChecked);
    },
    addNonMeetingContact : function(component, event, helper) {
        component.set("v.isNonMeetingModalOpen",true);
        var listNonMeetingContactWrap = component.get("v.listNonMeetingContactWrap");
        if(listNonMeetingContactWrap.length==0){
            var nonMeetingContact = [];
            var obj = {};
            obj['Name'] = '';
            obj['Title'] = '';
            obj['Role'] = 'Economic Buyer';
            nonMeetingContact.push(obj);
            component.set("v.listNonMeetingContactWrap",nonMeetingContact);
        }
        
        
    },
    
    addMoreMeetingContacts : function(component, event, helper) {
        var listNonMeetingContactWrap = component.get("v.listNonMeetingContactWrap");
        var obj = {};
        obj['Name'] = '';
        obj['Title'] = '';
        obj['Role'] = 'Economic Buyer';
        listNonMeetingContactWrap.push(obj);
        component.set("v.listNonMeetingContactWrap",listNonMeetingContactWrap);
        
    },
    removeMeetingContacts : function(component, event, helper) {
        var index = event.target.id;
        var listNonMeetingContactWrap = component.get("v.listNonMeetingContactWrap");
        listNonMeetingContactWrap.splice(index, 1);
        component.set("v.listNonMeetingContactWrap",listNonMeetingContactWrap);
    },
    
    saveNonMeetingContacts : function(component, event, helper) {
        
        var controlAuraInputIds = ["fieldValidate"];
        let isAllValid = controlAuraInputIds.reduce(function(isValidSoFar, controlAuraId){
            var inputCmp = component.find(controlAuraId);
            if(inputCmp.length>0){
                var isvalidcheck = true;
                for(var i=0; i<inputCmp.length; i++){
                    inputCmp[i].reportValidity();
                    console.log('inputCmp[i].label'+inputCmp[i].get("v.label"));
                    //return ;
                    if((isValidSoFar && inputCmp[i].checkValidity()) ==false ){
                        isvalidcheck= false;
                        //break;
                        
                    }
                }
                return isvalidcheck;
            }else{
                inputCmp.reportValidity();
                return isValidSoFar && inputCmp.checkValidity();
            }
            
        },true);
        
        component.set("v.isNonMeetingModalOpen",true);
        if(isAllValid){
            helper.saveNonMeeting(component, event);
        }
        
    },
    
    handleUserSelection: function(component, event, helper) {
        var selectedUserId = event.getParam("userData");
        component.set("v.SolutionEngineerId", selectedUserId);
    }
})