({
    helperOpportunityContacts: function (component, event) {
        component.set("v.loader", true);
        var OpportunityId = component.get("v.recordId");
        var textFields = [];
        var stageName = component.get("v.stageName");
        var action = component.get("c.getOppContactRole");
        action.setParams({
            "oppId": OpportunityId,
            "stageName":component.get("v.stageName")
        });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();
                var wrapperList = $A.util.isUndefinedOrNull(wrapper)? [] : JSON.parse(wrapper);
                var discoveryHeldDate = null;
                var demoHeldDate =  null;
                if (wrapperList != null && wrapperList.length > 0) {
                    for (let j = 0; j < wrapperList[0].pickListWrap.length; j++) {
                        textFields.push(wrapperList[0].pickListWrap[j].picklistName);
                    }
                    component.set("v.textFields", textFields);
                    component.set("v.opportunityContactWrap", wrapperList);
                    console.log('wrapperList>>>>',wrapperList);
                    
                    if(!$A.util.isUndefinedOrNull(wrapperList) && !$A.util.isUndefinedOrNull(wrapperList[0].oppContactRole) && !$A.util.isUndefinedOrNull(wrapperList[0].oppContactRole.Opportunity) && !$A.util.isUndefinedOrNull(wrapperList[0].oppContactRole.Opportunity.Meeting_Set__c)){
                        discoveryHeldDate = wrapperList[0].oppContactRole.Opportunity.Meeting_Set__c;
                    }
                    
                    if(!$A.util.isUndefinedOrNull(wrapperList) && !$A.util.isUndefinedOrNull(wrapperList[0].oppContactRole) && !$A.util.isUndefinedOrNull(wrapperList[0].oppContactRole.Opportunity) && !$A.util.isUndefinedOrNull(wrapperList[0].oppContactRole.Opportunity.Demo_Scheduled_For__c)){
                        demoHeldDate = wrapperList[0].oppContactRole.Opportunity.Demo_Scheduled_For__c;
                    }
                    component.set("v.accountName", wrapperList[0].accName);
                }else{ 
                    
                    var action1 = component.get("c.getAccName");
                    action1.setParams({
                        "oppId": OpportunityId
                    });
                    action1.setCallback(this, function (response) {
                        var state1 = response.getState();
                        if (state1 === "SUCCESS") {
                            component.set("v.accountName", response.getReturnValue()); 
                        }else{
                            console.error('get Account Name Error');
                        }
                    });
                    $A.enqueueAction(action1);
                }
                
                if (stageName == 'Qualify')
                {
                    if(discoveryHeldDate!=null)
                    {
                        component.set("v.setMeetingDate",discoveryHeldDate);  
                    }
                    else
                    {
                        var todayDate = $A.localizationService.formatDate(new Date(), "YYYY/MM/DD");
                        component.set("v.setMeetingDate",todayDate);
                    }
                }
                
                if (stageName == 'Discovery' || stageName == 'Align' || stageName == 'Acceptance' || stageName == 'Negotiate')
                {
                    if(demoHeldDate!=null)
                    {
                        component.set("v.setMeetingDate",demoHeldDate);  
                    }
                    else
                    {
                        var todayDate = $A.localizationService.formatDate(new Date(), "YYYY/MM/DD");
                        component.set("v.setMeetingDate",todayDate);
                    }
                }
                
            } else {
                console.log("Inside error");
            }
            component.set("v.loader", false);
        });
        $A.enqueueAction(action);
    },
    
    rolePicklist: function (component, event) {
        var action = component.get("c.getRolePickListValues");
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var response = response.getReturnValue();
                console.log(JSON.parse(response));
                component.set("v.mapPicklist", JSON.parse(response));
                //component.set("v.rolePicklist", response);
            } else {
                
            }
        });
        $A.enqueueAction(action);
    },
    
    saveContractRole: function (component, event, selectedContactRoles,NotselectedContactRoles,SolutionEngineerId) {
        component.set("v.loader", true);
        var opportunityContactWrap = selectedContactRoles ? selectedContactRoles : []; //component.get("v.opportunityContactWrap");
        var nonSelectContactRoles = NotselectedContactRoles ? NotselectedContactRoles : [];
        var isValidForDepartmentSeniority = false;
        let stageName = component.get("v.stageName");
        var callTypeVal = (stageName == 'Qualify' ? 'Discovery;' : 'Demo;');
        var oppDetail = component.get('v.OppRec');
        /*if (component.get("v.lostStage") == 'Closed Lost' || component.get("v.lostStage") == 'Dead') {
            if (opportunityContactWrap.length == 0) {
                isValidForDepartmentSeniority = true;
            } else {
                for (let i = 0; i < opportunityContactWrap.length; i++) {
                    var valuesPicked = '';
                    if( oppDetail.Opportunity_Sales_Segment__c == 'Small Business' || oppDetail.Opportunity_Sales_Segment__c == 'Mid Market' || oppDetail.Party__c == 'MKTG'){
                        isValidForDepartmentSeniority = true;
                    }else{
                        isValidForDepartmentSeniority = this.validateDepartmentSeniority(component, event, opportunityContactWrap[i].oppContactRole.Department__c, opportunityContactWrap[i].oppContactRole.Seniority_Level__c, callTypeVal);
                    }
                    
                    if (isValidForDepartmentSeniority == true) {
                        break;
                    }
                }
                
            }
            
        }else if(opportunityContactWrap && opportunityContactWrap.length >0) {
          for (var i = 0; i < opportunityContactWrap.length; i++) {
              if( oppDetail.Opportunity_Sales_Segment__c == 'Small Business' || oppDetail.Opportunity_Sales_Segment__c == 'Mid Market' || oppDetail.Party__c == 'MKTG'){
                  isValidForDepartmentSeniority = true;
              }
              else{
                  isValidForDepartmentSeniority = this.validateDepartmentSeniority(component,event,opportunityContactWrap[i].oppContactRole.Department__c,opportunityContactWrap[i].oppContactRole.Seniority_Level__c,callTypeVal);
              }
              if (isValidForDepartmentSeniority == true) {
                  break;
              }
          }
      }*/
        
        //BIRD-65615
        isValidForDepartmentSeniority = true;
        if (isValidForDepartmentSeniority) {
            var textFields = [];
            var action = component.get("c.createEventonContactRole");//saveConRole
            action.setParams({
                "wrapObj": JSON.stringify(opportunityContactWrap),
                "callType": callTypeVal,
                "notattendedStr": JSON.stringify(nonSelectContactRoles),
                "SolutionEngineerId": SolutionEngineerId,
            });
            
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var wrapper = response.getReturnValue();
                    if(wrapper=='success'){
                        this.showToast(component, event, 'success', 'Success!', 'The record has been updated successfully.');
                        if (component.get("v.lostStage") == 'Closed Lost' || component.get("v.lostStage") == 'Dead') {
                            
                            var Opportunity_ContactsEvnt = component.getEvent("Opportunity_ContactsEvnt");
                            Opportunity_ContactsEvnt.setParams({
                                "stage": component.get("v.lostStage")
                            });
                            Opportunity_ContactsEvnt.fire();
                            
                        } else {
                            var Opportunity_ContactsEvnt = component.getEvent("Opportunity_ContactsEvnt");
                            Opportunity_ContactsEvnt.setParams({
                                "message": "Success"
                            });
                            Opportunity_ContactsEvnt.fire();
                        }                      
                    }else{
                        
                        this.showToast(component, event, 'error', 'Error!', wrapper);
                        
                    }
                    
                    
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    console.log("errors - " + JSON.stringify(errors));
                    this.showToast(component, event, 'error', 'Error!', errors[0].message);
                } else {
                    console.log('Error to execution of saveConRole method.');
                }
                component.set("v.loader", false);
            });
            $A.enqueueAction(action);
            
        } else {
            component.set("v.showSeniorityMatrix", true);
            component.set("v.loader", false);
        }
        
    },
    
    showToast: function (component, event, type, title, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    
    CreateContractAndRole: function (component, event) {
        component.set("v.loader", true);
        var contactObj = component.get("v.contactObj");
        var oppContactRoleObj = component.get("v.oppContactRoleObj");
        contactObj.Opportunity__c = component.get("v.recordId");
        var stageName = component.get("v.stageName");
        var callTypeVal = '';
        var oppDetail;
        if (stageName == 'Discovery' || stageName == 'Align' || stageName == 'Acceptance' || stageName == 'Negotiate') {
            callTypeVal = 'Demo;'
        }
        if (stageName == 'Qualify') {
            callTypeVal = 'Discovery;'
        }
        oppDetail = component.get('v.OppRec');
        var isValidForDepartmentSeniority = false;
        /*if( oppDetail.Opportunity_Sales_Segment__c == 'Small Business' || oppDetail.Opportunity_Sales_Segment__c == 'Mid Market' || oppDetail.Party__c == 'MKTG'){
          isValidForDepartmentSeniority = true;
      }else{
          isValidForDepartmentSeniority = this.validateDepartmentSeniority(component, event, contactObj.Department__c, contactObj.Seniority_Level__c, callTypeVal);
      }*/
      
      var textFields = [];
      //alert(isValidForDepartmentSeniority);
      //BIRD-65615
      isValidForDepartmentSeniority = true;
      if(isValidForDepartmentSeniority)
      {
          var action = component.get("c.createContractRole");
          action.setParams({
              "wrapContactObj": JSON.stringify(contactObj),
              "wrapContactRoleObj": JSON.stringify(oppContactRoleObj),
              "meetingType": callTypeVal,
              "validDepartmentSeniority": isValidForDepartmentSeniority
          });
          
          action.setCallback(this, function (response) {
              var state = response.getState();
              if (state === "SUCCESS") {
                  var wrapper = response.getReturnValue();
                  if (wrapper == 'success') {
                      this.helperOpportunityContacts(component, event);
                      component.set("v.isModalOpen", false);
                  } else {
                      this.showToast(component, event, 'error', 'Error!', wrapper);
                  }
              } else {
                  
              }
              component.set("v.loader", false);
          });
          $A.enqueueAction(action);
          
      }
      else
          
      {
          component.set("v.showSeniorityMatrix",true);
          component.set("v.loader", false);
          //alert("Not a valid combination");
      }
      
  },
    
    getOppRecDetail: function (component, event){
        var action = component.get("c.getOppDetail");
        action.setParams({
            "oppId": component.get("v.recordId")
        });
        action.setCallback(this, function (response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var resVal = response.getReturnValue();
                component.set("v.OppRec", resVal);
                if(resVal.Solution_Engineer__c !='' && resVal.Non_Meeting_JSON_Contact__c!=null){
                    component.set("v.SolutionEngineerId", resVal.Solution_Engineer__c);
                    component.set("v.SolutionEngineername", resVal.Solution_Engineer__r.Name);
                }
                //component.set("v.OppRec", response.getReturnValue());
                if(resVal.Non_Meeting_JSON_Contact__c!='' && resVal.Non_Meeting_JSON_Contact__c!=null){
                    component.set("v.listNonMeetingContactWrap", JSON.parse(resVal.Non_Meeting_JSON_Contact__c));
                }
                
            }else{
            }          
        });
        $A.enqueueAction(action);
    },
    
    helperAccountContacts: function (component, event) {
        component.set("v.loader", true);
        var OpportunityId = component.get("v.recordId");
        var textFields = [];
        var action = component.get("c.accountContacts");
        action.setParams({
            "oppId": OpportunityId
        });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();
                if (wrapper != null) {
                    var wrapperList = JSON.parse(wrapper);
                    component.set("v.listContactWrap", wrapperList);
                }
                
            } else {
                
            }
            component.set("v.loader", false);
        });
        $A.enqueueAction(action);
    },
    
    addContacts: function (component, event) {
        component.set("v.loader", true);
        var listContactWrap = component.get("v.listContactWrap");
        var stageName = component.get("v.stageName");
        var callTypeVal = '';
        var oppDetail = component.get('v.OppRec');
        if (stageName == 'Discovery' || stageName == 'Align' || stageName == 'Acceptance' || stageName == 'Negotiate') {
            callTypeVal = 'Demo;'
        }
        if (stageName == 'Qualify') {
            callTypeVal = 'Discovery;'
        }
        var isValidForDepartmentSeniority = true;
        /*for (var i = 0; i < listContactWrap.length; i++){
        var isValidForDepartmentSeniority = false;
        if( oppDetail.Opportunity_Sales_Segment__c == 'Small Business' || oppDetail.Opportunity_Sales_Segment__c == 'Mid Market' || oppDetail.Party__c == 'MKTG'){
            isValidForDepartmentSeniority = true;
        }else{
            isValidForDepartmentSeniority = this.validateDepartmentSeniority(component, event, listContactWrap[i].objContact.Department__c, listContactWrap[i].objContact.Seniority_Level__c, callTypeVal);
        }
      if (isValidForDepartmentSeniority == true) {
        break;
      }
    }*/
      
      var textFields = [];
      var action = component.get("c.addContactsRole");
      action.setParams({
          "listContactWrapStr": JSON.stringify(listContactWrap),
          "callType": callTypeVal,
          "validDepartmentSeniority": isValidForDepartmentSeniority
      });
      
      action.setCallback(this, function (response) {
          var state = response.getState();
          if (state === "SUCCESS") {
              this.helperOpportunityContacts(component, event);
              component.set("v.isExistingModalOpen", false);
          } else {
              
          }
          component.set("v.loader", false);
      });
      $A.enqueueAction(action);
  },
    
    validateDepartmentSeniority: function (component, event, department, seniority, callType) {
        console.log("Inside validateDepartmentSeniority");
        console.log("department - " + department);
        console.log("seniority - " + seniority);
        var isvalid = false;
        console.log("Is valid - ", +isvalid);
        var stageName = component.get("v.stageName");
        console.log("StageName - " + stageName);
        var callTypeVal = '';
        if (stageName == 'Discovery' || stageName == 'Align' || stageName == 'Acceptance' || stageName == 'Negotiate') {
            callTypeVal = 'Demo;'
        }
        if (stageName == 'Qualify') {
            callTypeVal = 'Discovery;'
        }
        console.log("callTypeVal - " + callTypeVal);
        var department_Serniority = ['Executive_Founder/Owner', 'Executive_Executive', 'Marketing_Executive', 'Marketing_Vice President', 'Marketing_Director/Head', 'Sales_Executive', 'Operations_Executive', 'Operations_Vice President'];
        if (( seniority == 'Manager' || department_Serniority.includes(department + '_' + seniority)) && callType.includes(callTypeVal)) {
            console.log("Inside dept seniority check");
            isvalid = true;
        }
        console.log("Is valid before return - " + isvalid);
        return isvalid;
    },
    
    removeItem: function (component, event) {
        component.set("v.loader", true);
        var stageName = component.get("v.stageName");
        var callTypeVal = '';
        if (stageName == 'Discovery' || stageName == 'Align' || stageName == 'Acceptance' || stageName == 'Negotiate') {
            callTypeVal = 'Demo;'
        }
        if (stageName == 'Qualify') {
            callTypeVal = 'Discovery;'
        }
        var index = event.target.id;
        var opportunityContactWrap = component.get("v.opportunityContactWrap");
        var contactRole = opportunityContactWrap[index];
        var action = component.get("c.deleteOppContactRole");
        action.setParams({
            "oppRoleId": contactRole.oppContactRole.Id,
            "oppId": component.get("v.recordId"),
            "callType": callTypeVal
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                this.helperOpportunityContacts(component, event);
            } else {
                
            }
            component.set("v.loader", false);
        });
        $A.enqueueAction(action);
    },
    
    saveNonMeeting: function (component, event) {
        var listNonMeetingContactWrap = component.get("v.listNonMeetingContactWrap");
        var OppRec = component.get("v.OppRec");
        var strContact = '';
        for(var i=0; i<listNonMeetingContactWrap.length; i++){
            strContact += '[Name:'+listNonMeetingContactWrap[i].Name+'],[Title:'+listNonMeetingContactWrap[i].Title+'],[Role:'+listNonMeetingContactWrap[i].Role+']\n';
        }
        OppRec.Non_Meeting_JSON_Contact__c = JSON.stringify(listNonMeetingContactWrap);
        OppRec.Non_Demo_Contacts__c = strContact;
        var action = component.get("c.AddNonMeetingCont");
        action.setParams({
            "objOpportunity": JSON.stringify(OppRec)
        });
        action.setCallback(this, function (response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var resVal = response.getReturnValue();
                component.set("v.OppRec", resVal);                
                
            }else{
            }          
        });
        $A.enqueueAction(action);
    },

})