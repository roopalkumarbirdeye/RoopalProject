({
	doInit : function(component, event, helper) {
        
        //helper.helperValidSALUser(component, event);
		helper.helperOpportunitySALData(component, event);
	},
    handleClick : function(component, event, helper) {
        var index = event.getSource().get("v.name");
        var wrapVPFormData = component.get("v.wrapVPFormData");
        wrapVPFormData[index].isApproved = true;
        component.set("v.wrapVPFormData",wrapVPFormData);
    },
    saveSalesVPResponse : function(component, event, helper) {
        var isValid = true;
        var wrapVPFormData = component.get("v.wrapVPFormData");
        var stageName = component.get("v.StageName");
        
		var cnt =0;
        for(var i=0;i<wrapVPFormData.length;i++){
            if(wrapVPFormData[i].approveStatus=='Rejected' && (wrapVPFormData[i].remarks=='' || wrapVPFormData[i].remarks==null)){
                isValid=false;
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type":"error",
                    "title": "Error!",
                    "message": "Please enter the notes for rejected fields."
                });
                toastEvent.fire();
                break;
            }else if(stageName=='Discovery' && wrapVPFormData[i].approveStatus==''){
                cnt++;
            }else if(stageName=='Align' && wrapVPFormData[i].approveStatus=='' && (wrapVPFormData[i].fieldLabel=='ROI: Quantified Cost of Pain - Verification' || wrapVPFormData[i].fieldLabel=='ROI: Budget - Verification')){
                cnt++;
            }
        }
        if(cnt>0){
            isValid=false;
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":"error",
                "title": "Error!",
                "message": "Please approve/reject all fields. For rejected fields, please provide comments."
            });
            toastEvent.fire();
            
        }
        if(isValid){
            helper.helperSaveSalesVPResponse(component, event);
        }        
        
    },
    handleApprove : function(component, event, helper) {
        var index = event.getSource().get("v.name");
        var wrapVPFormData = component.get("v.wrapVPFormData");
        wrapVPFormData[index].approveStatus = 'Approved';
        //wrapVPFormData[index].remarks = '';
        component.set("v.wrapVPFormData",wrapVPFormData);
    },
    handleReject : function(component, event, helper) {
        var index = event.getSource().get("v.name");
        var wrapVPFormData = component.get("v.wrapVPFormData");
        wrapVPFormData[index].approveStatus = 'Rejected';
        component.set("v.wrapVPFormData",wrapVPFormData);
    },
})