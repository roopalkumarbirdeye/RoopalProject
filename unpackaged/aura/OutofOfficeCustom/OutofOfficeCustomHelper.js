({
	getUserData : function(component, event,userId) {
        console.log('userId Id-' + userId);
        var action = component.get("c.getUser");
        action.setParams({ "uId" : userId });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('response.getReturnValue()---'+JSON.stringify(response.getReturnValue()));
                if(response.getReturnValue()==null){
                    component.set("v.isError",true);
                    component.set("v.isDisplay",false);
                    component.set("v.message",'Only User or the User’s Manager is allowed to set Out of Office Request.');
                }else{
                    component.set("v.isError",false);
                    component.set("v.isDisplay",true);
                    
                    component.set("v.objUser", response.getReturnValue());
                }
                
            }
            else {
                console.log("Failed with state: " + state);
            }
            component.set("v.isLoader",false);
        });
        $A.enqueueAction(action);
    },
    
    saveUserData : function(component, event,helper) {
        component.set("v.isLoader",true);
        //console.log('userId Id-' + userId);
        var action = component.get("c.setUserData");
    	action.setParams({ "userData" : component.get("v.objUser")});
        action.setCallback(this, function(response) {
            var objUser = component.get("v.objUser");
            var state = response.getState();
            if (state === "SUCCESS") {
                if( response.getReturnValue()=="Success"){
                    component.set("v.isError",true);
                    component.set("v.isDisplay",false);
                    component.set("v.message",'Record Updated Successfully.');
                   // this.showToast(component, event,helper,objUser);
                }else{
                    component.set("v.isError",true);
                    component.set("v.isDisplay",true);
                    component.set("v.message",'response.getReturnValue()');
                }
                console.log('response.getReturnValue()---'+JSON.stringify(response.getReturnValue()));
            }
            else {
                component.set("v.isError",true);
                console.log("Failed with state: " + state);
            }
            component.set("v.isLoader",false);
        });
        $A.enqueueAction(action);
    },
    
    showToast : function(component, event, helper, userId) {
        window.open("/lightning/r/User/"+userId+'/view',"_self");
	}
})