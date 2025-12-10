({
    getChannels : function(component,event) {
        
        var action = component.get("c.getLeadChannels");
        action.setParams({
            'leadSource' : component.get("v.value")
        });
        action.setCallback(this,function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resultData = response.getReturnValue();
                component.set("v.channels", resultData);
            }else {
                console.log(response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    performSave : function(component,event,leadObj) {
        console.log( "performSave --> " );
        console.log( "bName --> "+component.get('v.bContName') );
        console.log( "bEmail --> "+component.get('v.bEmail') );
        console.log( "bContName --> "+component.get('v.bName') );
        var action = component.get("c.saveRecords");
        console.log( 'in performSave --> ' );
                
        
        action.setParams({
            'leadSource' : component.get("v.value"),
            'leadObj'    : JSON.stringify(leadObj),
            'channel'    : component.get("v.channelValue"),
            'bContName'  : component.get("v.bContName"),
            'bEmail'     : component.get("v.bEmail"),
            'bName'      : component.get("v.bName")
        });
        action.setCallback(this,function(response) {
            var state = response.getState();
            var resultData = response.getReturnValue();            
            console.log( "state --> "+state );
            console.log( 'resultData --> '+JSON.stringify( resultData ) );
            if (state === "SUCCESS") {       
                console.log( "isSuccess --> "+resultData.isSuccess );
                if( resultData.isSuccess ){
                    console.log( 'recordId 45--> '+resultData.recordId );
                	if(resultData.recordId.length <= 18){
                        console.log( 'recordId --> '+resultData.recordId );
                        var navEvt = $A.get("e.force:navigateToSObject");
                        navEvt.setParams({
                            "recordId": resultData.recordId,
                            "slideDevName": "related"
                        });
                        navEvt.fire();    
                	}    
                }else {                
                    component.set("v.showSpinner", false);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message:resultData.message,
                        duration:'50000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();                
                    component.set("v.showSpinner", false);
                    //console.log(response.getError()[0].message);
            	}
                               
            }
        });
        $A.enqueueAction(action);
    },
    
    /*checkUser: function(component, event) {
        var action = component.get("c.checkLoginUser");
        action.setParams({ });
        action.setCallback(this,function(response) {
            var state = response.getState();
            var resultData = response.getReturnValue();
            console.log( "state --> "+state );
            console.log( 'resultData --> '+resultData );
    //        component.set("v.showSpinner", false);
            if (state === "SUCCESS") { 
                console.log('inside success');
                component.set("v.showSpinner", false);
                            
            }else {
                console.log('inside else');
                console.log('message --> '+response.getError()[0].message);
                component.set("v.showSpinner", false);
                component.set("v.correctUser", false);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message:resultData,
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    },*/
    
    showErrorToast : function(component, event, helper, message) {
        component.set("v.showSpinner", false);
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
    cancelPage : function(component, event, helper) {
        var action = component.get("c.getListViews");
    	action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var listviews = response.getReturnValue();
                var navEvent = $A.get("e.force:navigateToList");
                navEvent.setParams({
                    "listViewId": listviews.Id,
                    "listViewName": null,
                    "scope": "Lead"
                });
                navEvent.fire();
            }
    	});
    	$A.enqueueAction(action);
    }
})