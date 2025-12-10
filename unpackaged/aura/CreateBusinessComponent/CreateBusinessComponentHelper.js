({
    getStateHelper: function(component, event, helper) {
        component.set("v.spinner", true);             
        var state = component.get("c.getStateofCountryPickList");
        state.setParams({ 
            "strcountry": component.get("v.objCommonWrap.objAcc.BillingCountry")
        });
        state.setCallback(this, function(response) { 
            var state = response.getState();
            if (state === "SUCCESS"){
                var countrywrapper = response.getReturnValue();
                console.log('state list--',countrywrapper.stateList);
                component.set("v.statePicklist",countrywrapper.stateList);
                component.set("v.countryPicklist",countrywrapper.countryList);
                component.set("v.objCommonWrap.objAcc.BillingState",'--Select--');
                component.set("v.spinner", false);
           }
        });
        $A.enqueueAction(state);
        
    },
    
    checkAccountHelper : function(component, event, helper){
        console.log(":: calling checkAccountHelper :: ");
        var oppId = component.get("v.recordId");
        var action = component.get("c.checkAccountNumber");
        action.setParams({
            "oppId":oppId
        });
        
        action.setCallback(this, function(res){
            console.log(":: action setCallback :: "+action);
            var state = res.getState();
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                var response = res.getReturnValue();
                
                console.log("::response.objAcc.Actual_Locations__c >:: "+response.objAcc.Actual_Locations__c);
                if(!($A.util.isUndefined(response.objAcc.Actual_Locations__c) && $A.util.isEmpty(response.objAcc.Actual_Locations__c)) 
                   && parseInt(response.objAcc.Actual_Locations__c) == 1){
                    component.set("v.currentLocation", "Single Location");
                }else{
                    component.set("v.currentLocation", "Multiple Location");
                }
                component.set("v.objCommonWrap", response);
                var billingcountry = component.get("v.objCommonWrap.objAcc.BillingCountry");
                console.log('billingcountry0'+billingcountry);
                if(!($A.util.isUndefined(billingcountry) && $A.util.isEmpty(billingcountry))){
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
                }
            	this.getStateHelper(component, event, helper);
            }
            
        });
        $A.enqueueAction(action);
    },
    validateInputHelper : function(component, event, helper){
        var validate = false;
        var accName = component.get("v.objCommonWrap.objAcc.Name");
        
        var billingStreet = component.get("v.objCommonWrap.objAcc.BillingStreet");
        var billingCity = component.get("v.objCommonWrap.objAcc.BillingCity");
        var billingPostalCode = component.get("v.objCommonWrap.objAcc.BillingPostalCode");
        var billingState = component.get("v.objCommonWrap.objAcc.BillingState");
        console.log('billingstate-->'+billingState);
        var ABNNumber = component.get("v.objCommonWrap.objAcc.ABN_NZBN_VAT_Number__c");
        var billingCountry = component.get("v.objCommonWrap.objAcc.BillingCountry");
        var contactEmail=component.get("v.objCommonWrap.contactEmail");
        //var password=component.get("v.userpassword"); //Commented for BIRD-8367
        //var confirmPassword = component.get("v.confirmPassword"); //Commented for BIRD-8367
        
        //alert("validate 1");
        if($A.util.isUndefined(accName) || $A.util.isEmpty(accName)){
            validate = true;
            var inputCmp= component.find("validName");
            inputCmp.set("v.errors",[{message:"Name is Required"}]);
        }
        else{
            var inputCmp= component.find("validName");
            inputCmp.set("v.errors",null);
        }
        
        //alert("validate 2");
        if(component.get("v.currentLocation") == 'Single Location'){
            var phone = component.get("v.objCommonWrap.objAcc.Phone");
            if($A.util.isUndefined(phone) || $A.util.isEmpty(phone)){
                validate = true;
                var inputCmp= component.find("validPhone");
                inputCmp.set("v.errors",[{message:"Phone is Required"}]);
            }
            else{
                var inputCmp= component.find("validPhone");
                inputCmp.set("v.errors",null);
            }
        }
        //alert("validate 3");
        if($A.util.isUndefined(billingStreet) || $A.util.isEmpty(billingStreet)){
            validate = true;
            var inputCmp= component.find("validaddress");
            inputCmp.set("v.errors",[{message:"Address is Required"}]);
        }
        else{
            var inputCmp= component.find("validaddress");
            inputCmp.set("v.errors",null);
        }
        
        
        //alert("validate 4");
        if($A.util.isUndefined(billingCity) || $A.util.isEmpty(billingCity)){
            validate = true;
            var inputCmp= component.find("validcity");
            inputCmp.set("v.errors",[{message:"City is Required"}]);
        }
        else{
            var inputCmp= component.find("validcity");
            inputCmp.set("v.errors",null);
        }
        
        if($A.util.isUndefined(billingPostalCode) || $A.util.isEmpty(billingPostalCode)){
            validate = true;
            var inputCmp= component.find("validPostal");
            inputCmp.set("v.errors",[{message:"Postal code is Required"}]);
        }
        else{
            var inputCmp= component.find("validPostal");
            inputCmp.set("v.errors",null);
        }
        if($A.util.isUndefined(billingState)  || $A.util.isEmpty(billingState) || billingState=='--Select--'){
            validate = true;
            
            var inputCmp= component.find("validstate");
            //alert('country:'+billingCountry);
            /* if(billingCountry=='--Select--')
            {
            inputCmp.set("v.errors",[{message:"Please select country"}]);    
            }
            else
            {  */
            inputCmp.set("v.errors",[{message:"State is Required"}]);
            // }
        }
        else{
            var inputCmp= component.find("validstate");
            inputCmp.set("v.errors",null);
        }
        
        if(($A.util.isUndefined(ABNNumber)  || $A.util.isEmpty(ABNNumber)) &&  (billingCountry=='Australia' || billingCountry =='New Zealand') ){
            validate = true;
            var inputCmp= component.find("ABNcode");
            if (billingCountry=='Australia'){
            inputCmp.set("v.errors",[{message:"ABN number is Required"}]);
            }
            else if ( billingCountry =='New Zealand'){
               inputCmp.set("v.errors",[{message:"NZBN number is Required"}]); 
            }
        }
        else {
            if( (billingCountry=='Australia' || billingCountry =='New Zealand')){
                
                var inputCmp= component.find("ABNcode");
                console.log()
                if(ABNNumber !=null){
                    
                    inputCmp.set("v.errors",null);
                    
                }
            }
        }
        if(billingCountry =='United Kingdom' && !($A.util.isUndefined(ABNNumber)  || $A.util.isEmpty(ABNNumber))){
            var   value = ABNNumber.replace(/\s/g, "");
            console.log('Value0000'+value);
            var  isNumeric = /^\d+$/.test(value);
            if(!($A.util.isUndefined(value)  || $A.util.isEmpty(value)) && !(isNumeric)){
                validate = true; 
                
                console.log('Value0001'+isNumeric);
                if (isNumeric ==false){
                    console.log('Value0002'+isNumeric);
                    var inputCmp= component.find("ABNcodeuk");
                    inputCmp.set("v.errors",[{message:"VAT number must contain only numbers"}]);   
                }
            }
            
            else if (!($A.util.isUndefined(value)  || $A.util.isEmpty(value))  && (isNumeric)){
                if (billingCountry =='United Kingdom' && value !=null && value.length!=9  ){
                    validate = true;
                    var inputCmp= component.find("ABNcodeuk");
                    inputCmp.set("v.errors",[{message:"VAT number must be 9 digit number"}]);
                }
                else if (billingCountry =='United Kingdom'&& value !=null){
                    var inputCmp= component.find("ABNcodeuk");
                    
                    inputCmp.set("v.errors",null);
                    
                }
            }
        }
        if(billingCountry =='Australia' && !($A.util.isUndefined(ABNNumber)  || $A.util.isEmpty(ABNNumber))){
            var   value = ABNNumber.replace(/\s/g, "");
            console.log('Value0000'+value);
            var  isNumeric = /^\d+$/.test(value);
            if(!($A.util.isUndefined(value)  || $A.util.isEmpty(value))  && !(isNumeric)){
                validate = true; 
                
                console.log('Value0001'+isNumeric);
                if (isNumeric ==false){
                    console.log('Value0002'+isNumeric);
                    var inputCmp= component.find("ABNcode");
                    inputCmp.set("v.errors",[{message:"ABN number must contain only numbers"}]);   
                }
            }
            
            else if(value !=null && value.length!=11 && (isNumeric)){
                validate = true;
                var inputCmp= component.find("ABNcode");
                inputCmp.set("v.errors",[{message:"ABN number must be 11 digit number"}]);
            }
                else if ( value !=null){
                    var inputCmp= component.find("ABNcode");
                    
                    inputCmp.set("v.errors",null);
                    
                }
        }
        if(billingCountry =='New Zealand' && !($A.util.isUndefined(ABNNumber)  || $A.util.isEmpty(ABNNumber))){
            var   value = ABNNumber.replace(/\s/g, "");
            console.log('Value0000'+value);
            var  isNumeric = /^\d+$/.test(value);
            if(!($A.util.isUndefined(value)  || $A.util.isEmpty(value))  && !(isNumeric)){
                validate = true; 
                
                console.log('Value0001'+isNumeric);
                if (isNumeric ==false){
                    console.log('Value0002'+isNumeric);
                    var inputCmp= component.find("ABNcode");
                    inputCmp.set("v.errors",[{message:"NZBN number must contain only numbers"}]);   
                }
            }
            else if( value !=null && value.length!=13 && (isNumeric)){
                validate = true;
                var inputCmp= component.find("ABNcode");
                inputCmp.set("v.errors",[{message:"NZBN number must be 13 digit number"}]);
            }
            else if ( value !=null){
                var inputCmp= component.find("ABNcode");
                
                inputCmp.set("v.errors",null);
                
            }
        }
        
        console.log('billingCountry --> '+billingCountry);
        if($A.util.isUndefined(billingCountry) || $A.util.isEmpty(billingCountry)){
            validate = true;
            var inputCmp= component.find("validcountry");
            
            inputCmp.set("v.errors",[{message:"Country is Required"}]);
            
        }
        else{
            var inputCmp= component.find("validcountry");
            inputCmp.set("v.errors",null);
        }
        /* Commented for BIRD-8367
        if($A.util.isUndefined(contactEmail) || $A.util.isEmpty(contactEmail)){
            validate = true;
            var inputCmp= component.find("validEmail");
            inputCmp.set("v.errors",[{message:"Email is Required"}]);
        }
        else{
            var inputCmp= component.find("validEmail");
            inputCmp.set("v.errors",null);
        }
        
        if($A.util.isUndefined(password) || $A.util.isEmpty(password)){
            validate = true;
            var inputCmp= component.find("validpassword");
            inputCmp.set("v.errors",[{message:"Password is Required"}]);
        }else{
            var inputCmp= component.find("validpassword");
            inputCmp.set("v.errors",null);
        }
        
        if($A.util.isUndefined(confirmPassword) || $A.util.isEmpty(confirmPassword)){
            validate = true;
            var inputCmp= component.find("confirmPassword");
            inputCmp.set("v.errors",[{message:"Confirm Password is Required"}]);
        }else{
            var inputCmp= component.find("confirmPassword");
            inputCmp.set("v.errors",null);
        }
        
        if(password != confirmPassword){
            validate = true;
            //alert('password doesnot matgch');
            var inputCmp= component.find("confirmPassword");
            inputCmp.set("v.errors",[{message:"Confirm Password does not match"}]);
        }
        else{
            var inputCmp= component.find("confirmPassword");
            inputCmp.set("v.errors",null);
        }*/
        return validate;
    },
    showToastMessage : function(component, event, msg, type){
        var toastEvent = $A.get("e.force:showToast"); 
        var title;
        
        if(type=='Success')
        {
            title="Success!";   
            type="Success";    
        }
        else if(type=='Error')
        {
            title="Error!"; 
            type="Error";    
        }  
        
        toastEvent.setParams({ 
            "title": title, 
            "message": msg, 
            "type": type 
        }); 
        toastEvent.fire();
    },
    validationMessage : function(component, event, msg){
        var toastEvent = $A.get("e.force:showToast"); 
        toastEvent.setParams({ 
            "title": "Error!", 
            "message": msg, 
            "type": "Error" 
        }); 
        toastEvent.fire();
    },
    validAddressCheck:function(component, event, helper){
        var objCommonWrap = component.get("v.objCommonWrap");
        
        if(objCommonWrap.objAcc.BillingCountry){
            // alert('USA or Canada');
            var ValidateAddress = component.get("c.checkvalidAddress");
            var objCommonWrap = component.get("v.objCommonWrap");
            
            ValidateAddress.setParams({ 
                "objComWrap": JSON.stringify(objCommonWrap)
            });
            ValidateAddress.setCallback(this, function(response) { 
                var state = response.getState();
                if (state === "SUCCESS"){
                    var value = response.getReturnValue();
                    //alert('value is'+value);
                    component.set("v.spinner", false);
                    
                    if(value=='Success'){
                        component.set("v.spinner", true);
                        
                        this.helperGetAccount(component, event, helper);
                    }
                    else if(value=='Error'){
                        //this.showToastMessage(component,event,'Business could not be created successfully. Please try again or contact Business Applications support at bizappsupport@birdeye.com','Error');
                        this.showToastMessage(component,event,'Address validation failed','Error');  
                    }
                        else{
                            if(response.getReturnValue()=='Invalid zip code' || response.getReturnValue().includes('Zip')){
                                var inputCmp= component.find("validPostal");
                                inputCmp.set("v.errors",[{message:""+'The provided Zip Code is not valid.'}]);
                            }
                            //this.showToastMessage(component,event,response.getReturnValue(),'Error');
                            
                        }
                }
            });
            $A.enqueueAction(ValidateAddress);
            
        }
        else{
            this.helperGetAccount(component, event, helper);
        }
    },
    
    phoneValidation: function(component, event, helper) {
        
        var phoneValid = component.get("c.validateNumber");
        phoneValid.setParams({ 
            "phoneNum": component.get("v.objCommonWrap.objAcc.Phone"),
            "CountryCode": component.get("v.objCommonWrap.objAcc.BillingCountry"),
            "BirdeyeEntity": component.get("v.objCommonWrap.objAcc.Birdeye_Entity__c")
        });
        
        phoneValid.setCallback(this, function(response) { 
            var state = response.getState();
            
            if (state === "SUCCESS"){
                
                var value=response.getReturnValue();
                //alert('Phone value is'+value);
                component.set("v.spinner", false);
                
                if(value=="Success"){
                    var inputCmp= component.find("validPhone");
                    inputCmp.set("v.errors",[{message:null}]);
                    component.set("v.spinner", true);
                    
                    this.validAddressCheck(component, event,helper);
                }
                else if(value=="Error"){
                    component.set("v.spinner", false);
                   // this.showToastMessage(component,event,'Business could not be created successfully. Please try again or contact Business Applications support at bizappsupport@birdeye.com','Error');
                    this.showToastMessage(component,event,'Phone Number validation failed','Error');
                }
                    else{
                        component.set("v.spinner", false);
                        var inputCmp= component.find("validPhone");
                        if(response.getReturnValue()=='Not a valid phone number.'){
                            var countryCode=component.find("validcountry").get("v.value");
                            var inValidPhone='The provided phone number is not a valid '+countryCode+' phone number';
                            inputCmp.set("v.errors",[{message:""+inValidPhone}]);
                        }
                        else{
                            component.set("v.spinner", false);
                        //this.showToastMessage(component,event,'Business could not be created successfully. Please try again or contact Business Applications support at bizappsupport@birdeye.com','Error');
                        this.showToastMessage(component,event,'Phone Number validation failed','Error');
                        }
                        //this.showToastMessage(component,event,response.getReturnValue(),'Error');
                        
                    }
            }
        });
        $A.enqueueAction(phoneValid);
    },
    
    helperGetAccount : function(component, event, helper){
        var objCommonWrap = component.get("v.objCommonWrap");
        var oppId = component.get("v.recordId");
        var selectLocation=component.get("v.currentLocation");
        var action = component.get("c.getAccount");
        action.setParams({
            "oppId":oppId,
            "businessType":selectLocation,
            "objComWrap":JSON.stringify(objCommonWrap),
            "password":component.get("v.userpassword"),
            "recordTypeName":component.get("v.recordTypeName")
        });
        action.setCallback(this, function(res){
            console.log(":: action :: "+action);
            var state = res.getState();
            var response = res.getReturnValue();
            
            if(component.isValid() && (state === 'SUCCESS' || state === 'DRAFT')){
                if((!$A.util.isUndefined(response)) && (!$A.util.isEmpty(response))){
                    //alert('test==='+response.accountIds);
                    if(!$A.util.isUndefined(response.accountIds)){
                        component.set("v.accountIds",response.accountIds);
                        component.set("v.showDuplicateDialog",true);
                        component.set("v.spinner",false);
                    }
                    else if(($A.util.isUndefined(response.retMessage) || $A.util.isEmpty(response.retMessage)) && 
                             component.get("v.disableCreateBusiness") == false ){

                        component.set("v.disableCreateBusiness", true);
                        this.showToastMessage(component,event,'Business has been created successfully','Success'); 
                        
                        var storedtoken=component.get("v.objCommonWrap.token");
                        
                        if(!($A.util.isUndefined(storedtoken)) && !($A.util.isEmpty(storedtoken))){
                            var Token=storedtoken;
                        }
                        else if(!($A.util.isUndefined(response.token)) && !($A.util.isEmpty(response.token))){
                            var Token=response.token;
                            
                        }
                        
                        var action1 = component.get("c.addUser");
                        action1.setParams({
                            "accountNumber":response.accNumber,
                            "oppId":oppId
                        });
                        
                        action1.setCallback(this, function(response) {
                            var state = response.getState();
                            var returnValue=response.getReturnValue();
                            component.set("v.spinner", false);
                            
                            if (state === "SUCCESS" && (returnValue=="Success" || returnValue=="User already exists")) {
                                // this.showToastMessage(component,event,'User is added Successfully','Success'); 
                                component.set("v.showCB",false);
                                
                                setTimeout(function(){ location.reload(); }, 2000);
                            }
                            else {
                                //Need to set some task if api fails
                                // this.showToastMessage(component,event,returnValue,'Error'); 
                                component.set("v.showCB",false);
                                setTimeout(function(){ location.reload(); }, 2000);
                            }
                            
                        });
                        $A.enqueueAction(action1);
                        this.helperGetLinks(component, event,response.accNumber,selectLocation);
                    }
                    
                        else if(response.retMessage=='Error'){
                            component.set("v.spinner", false);
                            //component.set("v.showCB",false);
                            this.showToastMessage(component,event,'Business could not be created successfully. Please try again or contact Business Applications support at bizappsupport@birdeye.com','Error');  
                        }
                            else{
                                //alert('Pasword-->'+response.retMessage);
                                /* if(response.retMessage=='User name or password is not valid'){
                                var password=component.find("validpassword");
                                var invalidpassword='The provided username or password is invalid.';
                                password.set("v.errors",[{message:invalidpassword}]);
                                component.set("v.spinner", false);
                                //component.set("v.showCB",false);
                            }*/
                            
                            if(response.retCode=='1002'|| response.retCode=='1003'|| response.retCode=='2306'){
                                component.set("v.spinner", false);
                                this.showToastMessage(component,event,response.retMessage,'Error');
                                
                            }
                            else if(response.respStatus=='400'){
                                component.set("v.spinner", false);
                                this.showToastMessage(component,event,response.respDetails,'Error');
                                
                            }
                                else{
                                    component.set("v.spinner", false);
                                    this.showToastMessage(component,event,' Business could not be created successfully. Please try again or contact Business Applications support at bizappsupport@birdeye.com','Error');
                                }
                        } 
                }
                
                else{
                    component.set("v.spinner", false);
                    this.showToastMessage(component,event,' Business could not be created successfully. Please try again or contact Business Applications support at bizappsupport@birdeye.com','Error');  
                    //component.set("v.showCB",false);
                }
            }
            
            else if(state==='INCOMPLETE'){
                
            }
                else if(state ==='ERROR'){
                    
                }
        });
        
        $A.enqueueAction(action);
    },
    
    helperGetLinks : function(component, event,accNumber,selectLocation){
        var actionSocialLink = component.get("c.getSocialLinks");
        actionSocialLink.setParams({
            "accountNumber":accNumber,
            "businessType":selectLocation
        });
        
        actionSocialLink.setCallback(this, function(response) {
            var state = response.getState();
            var returnValue=response.getReturnValue();
            component.set("v.spinner", false);
        });
        $A.enqueueAction(actionSocialLink);
    }
})