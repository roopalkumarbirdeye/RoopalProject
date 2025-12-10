({
	doInit : function(component, event, helper) {
        
        //helper.helperValidSALUser(component, event);
		helper.helperLocationData(component, event);
        //alert( component.get("v.NoOfLocation"));
	},
    makePayment : function(component, event, helper) {
        var numberofLocation = component.get("v.NoOfLocation");
        var index = event.getSource().get("v.name");
        var selectedlocationData = component.get("v.selectedlocationData");
    	var billingSelectedOption = component.get("v.billingSelectedOption");
        if(numberofLocation != selectedlocationData.length && billingSelectedOption=='Location Level Billing-Same Billing'){
			helper.showToast(component, event,'warning','Warning','Purchased Location count is more than selected Locations. Please select '+(numberofLocation-selectedlocationData.length) +' additional locations or use the the "Create Locations in BE Dashboard" to add more Locations.');
        }else{
            var cmpEvent = component.getEvent("locationLevelEvent");
            cmpEvent.setParams({
                "billingSelectedOption" : billingSelectedOption,
                "childLocationName" : selectedlocationData[index].businessnumber
            });
            cmpEvent.fire();
        }
        
    },
    addLocation : function(component, event, helper) {
        component.set("v.showSection",'AddLocation');
        var countryData = component.get("v.countryData");
        if(countryData.length<2){
            helper.helperLocationCountryCode(component, event);
        }
        //var addLocation = component.get("v.locationObj");
        
        const locObj = [{"name":"","countryCode":"","zip":"","phoneNumberOnly":"","phone":"","alias":"","isCorporateVal": false,"isCorporate": 0,"phoneLabel":"","isdCode":"","message":""}];
            //addLocation.push(locObj);
            component.set("v.locationObj",locObj);
            

        
        //var locationData = component.get("v.locationData");
        
    },
    saveLocation : function(component, event, helper) {
       alert('In Progress'); 
    },
    cancelLocation : function(component, event, helper) {
        component.set("v.showSection",'Billing');
    },
    billingOption : function(component, event, helper) {
        helper.isValidForEdit(component, event,'Change Option');
        //helper.helperbillingOption(component, event);
        //var oppData = component.get("v.oppData");
        //component.set("v.billingSelectedOption", oppData.Billing_Option_Type__c);

        
    },
    
    selectLocation : function(component, event, helper) {
        
        	helper.isValidForEdit(component, event,'Select Location');
            //helper.helperSelectLocation(component, event);
            
           // helper.helperLocationData(component, event);

    },
    
    selectAll : function(component, event, helper) {
        helper.isValidForEdit(component, event,'Add ALL');
        //helper.helpSelectAll(component, event);
        //helper.helperLocationData(component, event);
        
    },
    saveNewLocation : function(component, event, helper) {
        /*var addLocation = component.get("v.locationObj");
        for (var key in addLocation) {
            let numberObj2 = libphonenumber.parsePhoneNumber(addLocation[key].phoneNumberOnly, addLocation[key].countryCode);
           // alert(numberObj2.isValid());
        }*/
        let isValid = true;
		var selectType = component.find('selectId');
        if(selectType && selectType.length>0){
            for(var i=0; i<selectType.length; i++){
                var validity = selectType[i].get("v.validity");
                selectType[i].checkValidity();                    
                if(!validity.valid){
                    isValid = false;
                    selectType[i].showHelpMessageIfInvalid();
                    break;
                }                    

            }
        }
        
        var allValid = component.find('reqField').reduce(function (validSoFar, inputCmp) {
            console.log(inputCmp);
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);

        if(isValid==true && allValid==true){
            helper.helperAddNewLocation(component, event);
        }
        
        //helper.helpSelectAll(component, event);
        //helper.helperLocationData(component, event);
        
    },
    
    changeCountry : function(component, event, helper) {
        var index = event.getSource().get("v.name");
        var addLocation = component.get("v.locationObj");
        var countryData = component.get("v.countryData");
        if(addLocation[index].countryCode!=''){
            for (var key in countryData) {
                if(addLocation[index].countryCode==countryData[key].code){
                    addLocation[index].phoneLabel =countryData[key].displayLabel;
                    addLocation[index].isdCode =countryData[key].isd;
                    
                    //addLocation[0].phone =countryData[key].isd;
                }
            }
            component.set("v.locationObj",addLocation);
        }
    },
    changePhone : function(component, event, helper) {
        var index = event.getSource().get("v.name");
        var addLocation = component.get("v.locationObj");
        var countryData = component.get("v.countryData");
        if(addLocation[index].phoneLabel!=''){
            for (var key in countryData) {
                if(addLocation[index].phoneLabel==countryData[key].displayLabel){
                    addLocation[index].countryCode =countryData[key].code;
                    addLocation[index].isdCode =countryData[key].isd;
                    //addLocation[0].phone =countryData[key].isd;
                }
            }
            component.set("v.locationObj",addLocation);
        }
    },
	initJQuery : function(component, event, helper) {
        var jA$ = jQuery.noConflict();
        jA$(document).ready(function(){
            jA$("#mainDivId").on({
                mouseenter: function(){
                    console.log('trttt');
                    //component.set("v.isLoader", true);
                } 
            });

        });
    },
    
    addMoreLocation : function(component, event, helper) {
        
        var addLocation = component.get("v.locationObj");
        if(addLocation.length<6){
            const locObj = {"name":"","countryCode":"","zip":"","phoneNumberOnly":"","phone":"","alias":"","isCorporateVal": false,"isCorporate": 0,"phoneLabel":"","isdCode":"","message":""};
            addLocation.push(locObj);
            component.set("v.locationObj",addLocation);
            
        }
    },
    removeLocation : function(component, event, helper) {
        var addLocation = component.get("v.locationObj");
        //component.set("v.isLoader", true);
        var locData = [];
        var index = event.getSource().get("v.name");
        for (var key in addLocation) {
            if(index!=key){
                locData.push(addLocation[key]);
            }
            
        }
        component.set("v.locationObj",locData);
    },
    
})