({
	 doInit : function(component, event, helper){
        helper.AccDataMisMatchVSContract(component, event);
        //helper.checkAccountNumberHelper(component, event, helper);
        //helper.getCRMdetailHelper(component, event, helper);
        //helper.showContract(component, event, helper);
        //helper.checkRecordLevelAccess(component,event,helper);
        //helper.noTextingRegistration(component,event,helper);
    },
    
    getRecordsData : function(component, event, helper){
        
        var index = event.getSource().get("v.name");
        var view_WrapClass = component.get("v.DataView_WrapClass")[index];
		helper.viewDataResult(component, event, view_WrapClass);
    },
    close : function(component, event, helper){
        
        component.set("v.showData", false);
    }
})