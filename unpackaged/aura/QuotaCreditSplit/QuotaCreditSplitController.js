({
	doInit : function(component, event, helper) {
		helper.checkQCRecord(component, event);        
	},

    splitQuotaCredit : function(component, event, helper) {
		component.set("v.messageType",'');
        component.set("v.isMessage",false);
		var isValid=true;
		var splitVal = component.get("v.splitVal");
		if(splitVal==null || splitVal<1 || splitVal>100){
			isValid=false;
            component.set("v.message","Please enter correct split percentage value");
            component.set("v.messageType",'warning');
		}
		if(component.get("v.userRec")==null){
			isValid=false;
            component.set("v.message","Please enter Split with user before proceeding to Split");
            component.set("v.messageType",'warning');
        }

		if(isValid){
			helper.splitQCRecordCall(component, event);
		}
        
	},
    
})