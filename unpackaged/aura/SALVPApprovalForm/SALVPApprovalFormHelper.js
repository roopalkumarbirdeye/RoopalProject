({
    helperOpportunitySALData : function(component, event){
		component.set("v.isLoader", true);
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.getOppJsonData");
        action.setParams({
            "oppId": OpportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();
                //JSON.parse(wrapper);
                var resArray = JSON.parse(wrapper);
                
                component.set("v.StageName",resArray[0].StageName);
                component.set("v.SAL_Approval_Status",resArray[0].Sales_VP_SAL_Approval_Status__c);
                component.set("v.SQL_Approval_Status",resArray[0].SQL_VP_Approval_Status__c);
                
                component.set("v.wrapVPFormData", JSON.parse(resArray[0].SAL_VP_Approval_Response__c));
                console.log(JSON.parse(resArray[0].SAL_VP_Approval_Response__c));
            }else {
                console.log("Inside error");
            }
            component.set("v.isLoader", false);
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
            }else {
                console.log("Inside error");
            }
            component.set("v.isLoader", false);
        });
        $A.enqueueAction(action);
	},
    
    helperSaveSalesVPResponse : function(component, event){
		component.set("v.isLoader", true);
        var OpportunityId = component.get("v.recordId");
        var wrapVPFormData = component.get("v.wrapVPFormData");
        var approveStatus = 'In Progress';
        var cnt =0;
        for(var i=0;i<wrapVPFormData.length;i++){
            if(!(wrapVPFormData[i].fieldLabel=='ROI: Quantified Cost of Pain - Verification' || wrapVPFormData[i].fieldLabel=='ROI: Budget - Verification')){
                if(wrapVPFormData[i].approveStatus=='Rejected'){
                    approveStatus='Rejected';
                    break;
                }
                if(wrapVPFormData[i].approveStatus=='Approved'){
                    cnt++;
                }
            }
            
        }
        if(approveStatus!='Rejected' && cnt==wrapVPFormData.length-2){
            approveStatus='Approved';
        }
        var action = component.get("c.salesVPResponse");
        action.setParams({
            "oppId": OpportunityId,
            "response": JSON.stringify(wrapVPFormData),
            "status": approveStatus
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var wrapper = response.getReturnValue();
                if(wrapper=='Success'){
                    this.showToast(component, event,'success','Success','Response successfully saved.');
                    window.location.reload();
                }else{
                    this.showToast(component, event,'error','Error',wrapper);
                }
               
            }else {
                console.log("Inside error");
            }
            component.set("v.isLoader", false);
        });
        $A.enqueueAction(action);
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
})