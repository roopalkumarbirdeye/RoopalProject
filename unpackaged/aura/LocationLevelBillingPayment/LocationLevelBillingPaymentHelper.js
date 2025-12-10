({
	 helperLocationData : function(component, event){
		component.set("v.isLoader", true);
        var OpportunityId = component.get("v.recordId");
        var NoOfLocation = component.get("v.NoOfLocation");
        var action = component.get("c.getLocationData");
        action.setParams({
            "oppId": OpportunityId,
            "purchasedLocation": NoOfLocation
        });
         action.setCallback(this, function (response) {
             var state = response.getState();
             if (state === "SUCCESS") {
                 var wrapper = response.getReturnValue();
                 
                 component.set("v.oppData", wrapper.oppObject);
                 if(wrapper.stausType=='success'){
                     
                     component.set("v.locationData", wrapper.listLocationDataWrap);
                     if(!$A.util.isUndefined(wrapper.oppObject.Location_Level_Billing_Data__c)){
                         component.set("v.selectedlocationData", JSON.parse(wrapper.oppObject.Location_Level_Billing_Data__c));
                     }
                     if($A.util.isUndefined(wrapper.oppObject.Billing_Option_Type__c)){
                     	component.set("v.billingSelectedOption", 'Location Level Billing-Same Billing');
                     }else{
                     	component.set("v.billingSelectedOption", wrapper.oppObject.Billing_Option_Type__c);
                     }
					 this.helperSelectAll(component, event);
                     
                 }else{
                     this.showToast(component, event,wrapper.stausType,'Error',wrapper.message);
                 }
                
             }else {
                 console.log("Inside error");
             }
             component.set("v.isLoader", false);
         });
         $A.enqueueAction(action);
     },
    
    helperSelectLocationData : function(component, event){
		component.set("v.isLoader", true);
        this.helperSelectAll(component, event);
        var billingSelectedOption = component.get("v.billingSelectedOption");
        var selectedlocationData = component.get("v.selectedlocationData");
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.selectLocationData");
        action.setParams({
            "oppId": OpportunityId,
            "selectedData": JSON.stringify(selectedlocationData),
            "billingOptionType":billingSelectedOption
        });
         action.setCallback(this, function (response) {
             var state = response.getState();
             if (state === "SUCCESS") {
                 var wrapper = response.getReturnValue();
                 if(wrapper.stausType=='success'){
                 }else{
                     this.showToast(component, event,wrapper.stausType,'Error',wrapper.message);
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

    helperSelectAll : function(component, event){
        var locationData = component.get("v.locationData");        
        var selectAll = true ;
        for (var key in locationData) {
            if(locationData[key].isSelected==false){
                selectAll=false;
                break;
            }
        }
         component.set("v.selectAll",selectAll)
    },
    
    isValidForEdit: function(component, event,callType){
        var billingSelectedOption = component.get("v.billingSelectedOption");
        
        component.set("v.isLoader", true);
        var isValid=true;
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.isValidForChangeData");
        action.setParams({
            "oppId": OpportunityId
        });
         action.setCallback(this, function (response) {
             var state = response.getState();
             if (state === "SUCCESS") {
                 var wrapper = response.getReturnValue();
                 component.set("v.isLoader", false);
                 if(wrapper.stausType=='success'){
                     if(!$A.util.isUndefined(wrapper.oppObject.Location_Level_Billing_Data__c)){
                         component.set("v.selectedlocationData", JSON.parse(wrapper.oppObject.Location_Level_Billing_Data__c));
                         var selectedlocationData = component.get("v.selectedlocationData");
                         var index = event.getSource().get("v.name");
         				 var locationData = component.get("v.locationData");
                         for (var key in selectedlocationData) {
                             if(billingSelectedOption=='Location Level Billing-Separate Billing' && callType=='Select Location'){
                                 if(locationData[index].businessnumber == selectedlocationData[key].businessnumber && selectedlocationData[key].paymentStatus=='Paid'){
                                     this.showToast(component, event,'error','Error','Location Level billing payment process is initiated. Billing option cannot be changed.');
                                     isValid=false;
                                     break;
                                 }
            
                             }else if(selectedlocationData[key].paymentStatus=='Paid'){
                                 this.showToast(component, event,'error','Error','Location Level billing payment process is initiated. Billing option cannot be changed.');                                 
                                 isValid=false;
                                 break;
                             }
                             
                         }
                     }
                     if(isValid){
                         if(callType=='Change Option'){
                             this.helperbillingOption(component, event);
                         }
                         if(callType=='Select Location'){
                             this.helperSelectLocation(component, event);
                         }
                         if(callType=='Add ALL'){
                             this.helpSelectAll(component, event);
                         }
                     }else{
                         this.helperLocationData(component, event);
                     }
                 }else{
                     this.showToast(component, event,wrapper.stausType,'Error',wrapper.message);
                 }
                
             }else {
                 console.log("Inside error");
             }
             return isValid
             component.set("v.isLoader", false);
         });
         $A.enqueueAction(action);
    },
    
    helperbillingOption: function(component, event){
        var billingSelectedOption = component.get("v.billingSelectedOption");
            var locationData = component.get("v.locationData");
            var selectedlocationData = component.get("v.selectedlocationData");
            
            if(billingSelectedOption=='Location Level Billing-Same Billing'){
                if(!($A.util.isUndefined(locationData) || $A.util.isEmpty(locationData))){
                    for (var key in locationData) {
                        locationData[key].isSelected=false;
                    }
                }
            }
            
            if(billingSelectedOption=='Location Level Billing-Separate Billing'){
                if(!($A.util.isUndefined(locationData) || $A.util.isEmpty(locationData))){
                    for (var key in locationData) {
                        locationData[key].isSelected=false;
                    }
                }
            }
            component.set("v.locationData",locationData);
            component.set("v.selectedlocationData",[]);
            component.set("v.selectAll",false);
            this.helperSelectLocationData(component, event);
        
    },
     helperSelectLocation: function(component, event){
         component.set("v.isLoader", true);
         var index = event.getSource().get("v.name");
         var locationData = component.get("v.locationData");
         var selectedlocationData = component.get("v.selectedlocationData");
         var noOfLocation = component.get("v.NoOfLocation");
         
         var selectData = [];
         if(!$A.util.isEmpty(selectedlocationData) && selectedlocationData.length==noOfLocation && locationData[index].isSelected){
             this.showToast(component, event,'warning','Warning','Purchased locations quantity has already been selected. Please remove one of the selected locations to add a different.');
         	 this.helperLocationData(component, event);
         }else{
             if(locationData[index].isSelected){
                 selectedlocationData.push(locationData[index]);
                 component.set("v.selectedlocationData",selectedlocationData);
             }else{
                 if(!($A.util.isUndefined(selectedlocationData) || $A.util.isEmpty(selectedlocationData))){
                     for (var key in selectedlocationData) {
                         if(locationData[index].businessnumber != selectedlocationData[key].businessnumber){
                             selectData.push(selectedlocationData[key]);
                         }
                     }
                     component.set("v.selectedlocationData",selectData);
                 }
             }
             
             this.helperSelectLocationData(component, event); 
             
         }
         
         
    },
    
     helpSelectAll: function(component, event){
         var selectData = [];
         var locationData = component.get("v.locationData");
         var selectedlocationData = component.get("v.selectedlocationData");
         var selectAll = component.get("v.selectAll");
         var noOfLocation = component.get("v.NoOfLocation");
         if(noOfLocation==locationData.length){
             for (var key in locationData) {
                 locationData[key].isSelected = selectAll;
                 if(selectAll){
                     selectData.push(locationData[key]);
                 }
         	}
             component.set("v.selectedlocationData",selectData);
             component.set("v.locationData",locationData);
             this.helperSelectLocationData(component, event);
             
         }else if(noOfLocation>locationData.length){
             this.showToast(component, event,'warning','Warning','Purchase Location count is more than available location in dashboard. Please select the "Create Locations in BE Dashboard" to add '+(noOfLocation-locationData.length)+' additional locations.');
         	 this.helperLocationData(component, event);
         }else if(noOfLocation<locationData.length){
			this.showToast(component, event,'warning','Warning','Purchase Location count is less than available location in dashboard. Please select Locations only up to the purchased quantity.');
         	this.helperLocationData(component, event);
         }
    },
    
    helperAddNewLocation : function(component, event){
        component.set("v.isLoader", true);
        var oppData = component.get("v.oppData");
        var addLocation = component.get("v.locationObj");
        var OpportunityId = component.get("v.recordId");
        var action = component.get("c.addNewLocation");
        action.setParams({
            "accountNumber": oppData.Account.AccountNumber,
            "locationData": JSON.stringify(addLocation)
        });
         action.setCallback(this, function (response) {
             var state = response.getState();
             if (state === "SUCCESS") {
                 var wrapper = response.getReturnValue();
                 if(wrapper.stausType=='success'){
                     var parseWrap = JSON.parse(wrapper.message);
                     if(parseWrap.status == 'failure'){
                         for(var key in addLocation){
                             
                             for(var key2 in parseWrap.locations){
                                 if(!$A.util.isUndefined(parseWrap.locations[key2].error) && addLocation[key].name==parseWrap.locations[key2].name){
                                     addLocation[key].message = parseWrap.locations[key2].error.message;
                                 }
                                 if(addLocation[key].name==parseWrap.locations[key2].name && $A.util.isUndefined(parseWrap.locations[key2].error)){
                                     addLocation[key].message ='Location successfully added.';
                                 }
                             }
                         }
                         component.set("v.locationObj",addLocation);
                     }else{
                        this.showToast(component, event,wrapper.stausType,'Success','Location Created Successfully');
                        component.set("v.showSection",'Billing');
                     	this.helperLocationData(component, event);
                     }

                 }else{
                     this.showToast(component, event,wrapper.stausType,'Error',wrapper.message);
                 }
             }else {
                 console.log("Inside error");
             }
             component.set("v.isLoader", false);
         });
         $A.enqueueAction(action);
     },
    
    helperLocationCountryCode : function(component, event){
        component.set("v.isLoader", true);
        var action = component.get("c.getLocationCountryCode");
        action.setParams({});
         action.setCallback(this, function (response) {
             var state = response.getState();
             if (state === "SUCCESS") {
                 var wrapper = response.getReturnValue();
                 if(wrapper.stausType=='success'){
                     if(wrapper.message!=''){
                         //component.set("v.countryData", JSON.parse(wrapper.message));
                         this.makeCountryPicklist(component, event, JSON.parse(wrapper.message));
                     }
                 }else{
                     this.showToast(component, event,wrapper.stausType,'Error',wrapper.message);
                 }
             }else {
                 console.log("Inside error");
             }
             component.set("v.isLoader", false);
         });
         $A.enqueueAction(action);
     },
	
    makeCountryPicklist : function(component, event,datalist){
        var picklist = [];
        for (var key in datalist) {
            const obj2 = new Object();
            obj2.name = datalist[key].name;
            obj2.code = datalist[key].code;
            obj2.isd = datalist[key].isd;
            obj2.displayLabel = obj2.code+'-'+obj2.name+' '+obj2.isd;
            picklist.push(obj2);
        }
        component.set("v.countryData",picklist);
        
    },
})