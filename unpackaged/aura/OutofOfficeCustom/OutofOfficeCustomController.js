({
    doInit : function(component, event, helper) {
        component.set("v.isLoader",true);
        var userId = component.get("v.userId");
        console.log('userId -' + userId);
        helper.getUserData(component, event,userId);
    },
    saveUser : function(component, event, helper) {
    	helper.saveUserData(component, event, helper);   
    },
    cancel : function(component, event, helper) {
        helper.showToast(component, event,helper,component.get("v.userId"));
    }
})