({
    doInit : function(component, event, helper){
        /*
        var country = component.get("c.getCountryStatePickList");
        country.setCallback(this, function(response) { 
            var state = response.getState();
            console.log(":: state country :: "+state);
            if (state === "SUCCESS"){
                var countrywrapper = response.getReturnValue();
                console.log('country'+countrywrapper.countryList);
                console.log('state'+countrywrapper.stateList);
                

                component.set("v.countryPicklist",countrywrapper.countryList);
                component.set("v.statePicklist",countrywrapper.stateList);
                
            }
        });
        $A.enqueueAction(country);
        //set account object
        */
        helper.checkAccountHelper(component, event, helper); 
       
    
    },
    
    onChangeCountry:function(component, event, helper) {
        var selected = component.find("validcountry").get("v.value");
        console.log(selected);
        component.set("v.objCommonWrap.objAcc.BillingCountry",selected);
        helper.getStateHelper(component, event);
        
        var billingcountry = component.get("v.objCommonWrap.objAcc.BillingCountry");
        if (billingcountry =='United Kingdom'){
            component.set("v.AbnbooleanUK",true);
            component.set("v.AbnbooleanNZAU",false);
        }
        else if (billingcountry =='Australia' || billingcountry =='New Zealand'){
             component.set("v.AbnbooleanNZAU",true);
              component.set("v.AbnbooleanUK",false);
        }
        else if (billingcountry =='United States' || billingcountry =='Mexico' ||billingcountry =='Canada'){
                 component.set("v.AbnbooleanNZAU",false);
                 component.set("v.AbnbooleanUK",false);
            }
            
      },
    
    onRadioChange : function (cmp, event) {
        var changeValue = event.getParam("value");
        cmp.set("v.currentLocation", changeValue);
    },
    updateAccAndClose : function(component, event, helper){
        
        var recordTypeName = component.get("v.recordTypeName");
        
        //alert("doint..."+recordTypeName);
        if(recordTypeName == "Channel"){
            component.set("v.currentLocation", "");
        }
        
        var validate = helper.validateInputHelper(component, event,helper);
        //alert("validate>>: "+validate);

        if(!validate){
            component.set("v.spinner", true);
            var currentLocation = component.get("v.currentLocation");
            //alert("currentLocation>>: "+currentLocation);
            if(component.get("v.currentLocation") == 'Single Location'){
                helper.phoneValidation(component, event,helper);
            }
            else{
                 //alert('i am in else');
                 helper.validAddressCheck(component, event,helper);               
            }
        }
    },
    closeModel : function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.showCB",false);
        // $A.util.toggleClass(component.find('myModal'), 'slds-fade-in-open');
    },
    
    handleCancel: function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        component.set("v.showDuplicateDialog",false);
    },
    
    navigatetoRecord:function(component, event, helper) {
       /* var accid=event.target.id;
        var navLink = component.find("navService");
        var pageRef = {
            type: 'standard__recordPage',
            attributes: {
                actionName: 'view',
                objectApiName: 'Account',
                recordId :accid // change record id. 
            },
        };
        navLink.navigate(pageRef);*/
        
        var accid=event.target.id;
        window.open("/"+accid,'_blank');
        //window.location.href = "/"+accid+"target="+"_Blank";
    },
    
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for displaying loading spinner 
        // component.set("v.spinner", true); 
    },
    
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hiding loading spinner    
        //component.set("v.spinner", false);
    },
    /* Commented for BIRD-8367
    confirmPass : function(component,event,helper){
        var userpassword = component.get("v.userpassword");
        var confirmPassword = component.get("v.confirmPassword");
        
        console.log("userpassword..."+userpassword);
        console.log("confirmPassword..."+confirmPassword);
        
        if(userpassword != confirmPassword){
            var inputCmp= component.find("confirmPassword");
            inputCmp.set("v.errors",[{message:"Confirm Password does not match"}]);
        }else{
            var inputCmp= component.find("confirmPassword");
            inputCmp.set("v.errors",null);
        }
    },   */    
    onChangeABNnumber :function(component,event,helper){
       // var getabnnumber =component.find("ABNcode");
       // console.log("getabnnumber"+getabnnumber);
        
        var ABNNumber = component.get("v.objCommonWrap.objAcc.ABN_NZBN_VAT_Number__c");
        var billingcountry = component.get("v.objCommonWrap.objAcc.BillingCountry"); 
        if(billingcountry !=null && (billingcountry =='Australia' || billingcountry =='New Zealand' ) ){
         var inputCmp = component.find("ABNcode");
    var value = inputCmp.get("v.value");
  //  value = value.replace(/[^0-9]/g, '');
  //  inputCmp.set("v.value", value);
        component.set("v.Abnnumber",ABNNumber);
        console.log("Abnumber"+ABNNumber);
    }
    if(billingcountry !=null && billingcountry =='United Kindgom'  ){
        var inputCmp = component.find("ABNcodeuk");
    var value = inputCmp.get("v.value");
    // value = value.replace(/\s/g, "");
     // var  isNumeric = /^\d+$/.test(value);
        
  //  value = value.replace(/[^0-9]/g, '');
   // inputCmp.set("v.value", value);
        component.set("v.Abnnumber",ABNNumber);
        console.log("Abnumber"+ABNNumber);
    }
        /*
        var billingcountry = component.get("v.objCommonWrap.objAcc.BillingCountry");
        if (billingcountry =='United Kingdom' && ABNNumber.length!=9){
            var inputCmp= component.find("validABNcode");
            inputCmp.set("v.errors",[{message:"ABN/Company must be 9 digit number"}]);
        }
        else if (billingcountry =='United Kingdom'){
             var inputCmp= component.find("validABNcode");
                if(inputCmp.get("v.errors") !=null){
            inputCmp.set("v.errors",null);
        }
        }
        console.log("ABNNumber.length"+ABNNumber.length);
         if(billingcountry =='Australia'&& ABNNumber.length!=11){
            var inputCmp= component.find("validABNcode");
            inputCmp.set("v.errors",[{message:"ABN/Company must be 11 digit number"}]);
        }
         else if (billingcountry =='Australia'){
             var inputCmp= component.find("validABNcode");
                if(inputCmp.get("v.errors") !=null){
            inputCmp.set("v.errors",null);
        }
         }
         if(billingcountry =='New Zealand'&& ABNNumber.length!=13){
            var inputCmp= component.find("validABNcode");
            inputCmp.set("v.errors",[{message:"ABN/Company must be 13 digit number"}]);
        }
         else if (billingcountry =='New Zealand'){
             var inputCmp= component.find("validABNcode");
                if(inputCmp.get("v.errors") !=null){
            inputCmp.set("v.errors",null);
        }
         } */
             
        
        
        
    }
})