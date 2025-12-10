({
    fetchContacts : function(component, event) {
        
        var action = component.get("c.fetchcontacts");
        console.log('recordId'+ component.get("v.recordId"));
        action.setParams({ 
            "oppid": component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            
            var state = response.getState();
            
            if (state === "SUCCESS") {
                
                var records = response.getReturnValue();
                records.forEach(function(record) {
                    
                    record.linkName = '/' + record.Id;
                    record.CheckBool = false;
                    
                    
                });   
                
                component.set("v.contactList", records);
                
            }            
            
        });
        
        $A.enqueueAction(action);
        this.GetAccount(component,event);
        console.log('getaccountid'+component.get("v.Accountid"));
    },
    GetAccount : function(component, event) {
        var action = component.get("c.getaccountid");
        
        action.setParams({ 
            "oppid": component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            console.log('response'+ response.getReturnValue());
            var state = response.getState();
            
            if (state === "SUCCESS") {
                
                console.log('Success');
                console.log('response2'+ response.getReturnValue());
                component.set("v.Accountid", response.getReturnValue());
                console.log('getaccountid2'+component.get("v.Accountid"));
            }            
            
        });
        
        $A.enqueueAction(action);
        console.log('getaccountid2'+component.get("v.Accountid"));
    }, 
    
     getSeniorityValues: function(component, event) {
        var action = component.get("c.getSeniorityFieldValue");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var fieldMap = [];
                for(var key in result){
                    fieldMap.push({key: key, value: result[key]});
                }
                component.set("v.fieldMap", fieldMap);
            }
        });
        $A.enqueueAction(action);
    },
    
    getDepartmentValues: function(component, event) {
        var action = component.get("c.getDepartmentFieldValue");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var deptMap = [];
                for(var key in result){
                    deptMap.push({key: key, value: result[key]});
                }
                component.set("v.deptMap", deptMap);
            }
        });
        $A.enqueueAction(action);
    },
    
        showErrorToast : function(component, event, message){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error Message',
            message:message,
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
        });
        toastEvent.fire();
    },
    
})