({
    onInit : function(component, event, helper) {
        //helper.checkUser(component,event);
        component.set('v.options', [
            {label: 'Inbound Call', value: 'Inbound Call'},
            {label: 'Live Chat', value: 'Live Chat'},
            {label: 'Form Fill', value: 'Web Lead'} 
        ]);
        //component.set('v.leadfields', ['FirstName','LastName','Company','Email','Phone','Industry__c','Business_Location__c','Description','Lead_Campaign_KW__c','TradeshowName__c' ]);
        helper.getChannels(component,event);
        //component.set("v.showSpinner", false);
    },
    
    handleRadioChange : function(component, event, helper) {
        component.set("v.reloadForm", false);
        component.set("v.reloadForm", true);
        
        component.set("v.showDetails", true);
        helper.getChannels(component,event);
        component.set("v.channelValue",'');
        let leadSource = component.get("v.value");
        if(leadSource == 'Inbound Call' || leadSource == 'Live Chat'){
            component.set("v.activeSections",component.get("v.activeSectionsOld"));            
        }
        
        
    },
    
 /*   getChannel : function(component, event, helper) {
        console.log('--------line 25----------');
        component.set("v.channelValue",component.find('selectChannel').get('v.value')); 
        console.log('--------line 27----------');
        //component.set("v.activeSections","['Channel','LeadDetails','sectionRefer']");
        //alert(component.find('selectChannel').get('v.value') + ' pie is good.');
        if(component.find('selectChannel').get('v.value') == 'Customer Referrals') {
            console.log('inside if', component.get("v.activeSectionsNew"));
            let ref = ["Channel","SectionRefer"];
           	//component.set("v.activeSections",component.get("v.activeSectionsNew"));
            component.find("accordionDetails").set('v.activeSections', ref);
        	//component.set("v.activeSections", ref);
        }else {
            console.log('inside else', component.get("v.activeSectionsOld"));
            let notRef = ["Channel","LeadDetails", "SectionRefer"];
            //component.set("v.activeSections",component.get("v.activeSectionsOld"));
            component.find("accordionDetails").set('v.activeSections', notRef);
         	//component.set("v.activeSections", notRef);
        }
        console.log('active sections : ', component.get("v.activeSections"));
    },*/
    
    checkValues : function(component, event, helper) {
        console.log( "bName --> "+component.get('v.bContName') );
        console.log( "bEmail --> "+component.get('v.bEmail') );
        console.log( "bContName --> "+component.get('v.bName') );
    },
    
    
    getChannel : function(component, event, helper) {
     	let i = 0;
        let channelValue = event.getSource().get('v.value');
        
        if( channelValue == "Customer Referrals" ){
        	component.find("ReferralBusiness").set("v.value", "");
            component.find("firstName").set("v.value", "");
            component.find("ReferralPhone").set("v.value", "");
            component.find("referralIndustry").set("v.value", "");
            component.find("location").set("v.value", "");
            component.find("lastName").set("v.value", "");
            component.find("referralEmail").set("v.value", "");
            /*window.setTimeout(
                $A.getCallback(function() {
                    component.set("v.bContName", undefined);
                    component.find("contEmail").set("v.value", "");
                     component.set("v.bName", undefined);
                }), 5000
            );*/
            component.set("v.bContName", undefined);
            component.find("contEmail").set("v.value", "");
            component.find("bName").set("v.value", "");
            component.set("v.bName", undefined);
            console.log( "bContName --> "+component.get("v.bContName") );
            console.log( "bContName --> "+component.get("v.bName") );
            console.log( "contEmail --> "+component.get("v.contEmail") );
        }
        
        let value = component.get("v.value");
        console.log('---------inside getChannel----------');
        console.log('activeSections first : ', component.get("v.activeSections"));
        if( value == 'Web Lead' ){
            if( channelValue == 'Customer Referrals' ){
         /*       console.log( 'In cuss reff --> ' );
                console.log( "activeSectionsWebCussReff --> "+component.get("v.activeSectionsWebCussReff") ); 
            	//component.set("v.activeSections",component.get("v.activeSectionsWebCussReff"));                
                let activeSectionsWebCussReff = [];
                activeSectionsWebCussReff.push('Channel');
                activeSectionsWebCussReff.push('SectionRefer');
                activeSectionsWebCussReff.push('SectionCussRefer');
                console.log( 'activeSectionsWebCussReff --> '+activeSectionsWebCussReff ); */
         //       component.set("v.activeSections",activeSectionsWebCussReff);
                console.log('----------inside 1----------');
                component.set("v.activeSections",component.get("v.activeSectionsWebCussReff"));
          //      console.log( "activeSections --> "+component.get("v.activeSections") );
                i = 1;
            }else if( channelValue == 'Paid Field Marketing' ){
           //     console.log( 'Here --> ' );
            	component.set("v.activeSections",component.get("v.activeSectionsWebPaidFieldMar"));  
                console.log('----------inside 2----------');
                i = 2;
            }  
        }else{
            console.log('----------inside 3----------');
        //    component.set("v.activeSections",component.get("v.activeSectionsInboundAndChat"));
        	component.set("v.activeSections",component.get("v.activeSectionsOld"));
            i = 3;
        }
        
        if(i==1){
            component.set("v.activeSections",component.get("v.activeSectionsWebCussReff"));
        }
        else if(i==2){
            component.set("v.activeSections",component.get("v.activeSectionsWebPaidFieldMar"));
        }
        else if(i==3){
  	//       component.set("v.activeSections",component.get("v.activeSectionsInboundAndChat"));
        	component.set("v.activeSections",component.get("v.activeSectionsOld"));
        }
        console.log('activeSections last : ', component.get("v.activeSections"));
        
        /*
        console.log( 'channelValue --> '+channelValue );
        component.set("v.channelValue",channelValue );
        if(component.get("v.channelValue") == 'Customer Referrals') {
            console.log( 'In If --> ' ); 
         	component.set("v.activeSections",component.get("v.activeSectionsNew"));
            i = 1;
        }else {
         	component.set("v.activeSections",component.get("v.activeSectionsOld"));
       	}
        
        if (i == 1){
            component.set("v.activeSections",component.get("v.activeSectionsNew"));
        }
        else{
            component.set("v.activeSections",component.get("v.activeSectionsOld"));
        }
        */
    },
    
    doSave : function(component, event, helper) {
        console.log('checking --> ');
     //   component.set("v.showSpinner", true);
        var checkBlank = false;
        var leadObj ={};
        var flds = component.find("leadDetail"); 
        var value = component.get( "v.value" );
        var channelValue = component.get("v.channelValue");
        var countryValue = component.get("v.countryValue");
        console.log( 'value --> '+value );
        console.log( 'channelValue --> '+channelValue );
        if(!value){
            helper.showErrorToast(component,event, helper, 'Please Fill the Lead Source');
            return;
        }
        if(!channelValue){
            helper.showErrorToast(component,event, helper, 'Please Fill the required Fields');
            return;
        }
        if(!countryValue && countryValue !='--None--'){
            helper.showErrorToast(component,event, helper, 'Please Fill the Country value');
            return;
        }
        
        if( ( value == 'Web Lead' && channelValue == 'Paid Field Marketing' ) || (value == 'Inbound Call' || value == 'Live Chat') ){
            if(flds != undefined) {
                console.log( 'In If 36 -->' );
                for(var i= 0; i<flds.length; i++) {
                    if(flds[i].get('v.value') != '' && flds[i].get('v.value') != null) {
                        leadObj[flds[i].get('v.fieldName')] = flds[i].get('v.value');
                    }else if( flds[i].get('v.fieldName') != 'Description' ){
                        console.log( 'In else 41 -->'+flds[i].get('v.fieldName') );                        
                        checkBlank = true;
                    }
                }
                leadObj['Marketing_Channel__c'] = component.get("v.channelValue");
                leadObj['Country'] = component.get("v.countryValue");
            }
            console.log('leadObj --> '+JSON.stringify(leadObj) );
        }
        else if ( value == 'Web Lead' && channelValue == 'Customer Referrals' ){
            var ReferralBusiness = component.find("ReferralBusiness"); 
            var firstName = component.find("firstName"); 
            var ReferralPhone = component.find("ReferralPhone"); 
            var referralIndustry = component.find("referralIndustry"); 
            var location = component.find("location"); 
            var lastName = component.find("lastName"); 
            var referralEmail = component.find("referralEmail"); 
            
            leadObj['Country'] = component.get("v.countryValue");
            if(ReferralBusiness.get('v.value') != '' && ReferralBusiness.get('v.value') != null) {
                leadObj[ReferralBusiness.get('v.fieldName')] = ReferralBusiness.get('v.value');
            }else{
                checkBlank = true;
            }
            
            if(firstName.get('v.value') != '' && firstName.get('v.value') != null) {
                leadObj[firstName.get('v.fieldName')] = firstName.get('v.value');
            }else{
                checkBlank = true;
            }
            
            if(ReferralPhone.get('v.value') != '' && ReferralPhone.get('v.value') != null) {
                leadObj[ReferralPhone.get('v.fieldName')] = ReferralPhone.get('v.value');
            }else{
                checkBlank = true;
            }
            
            if(referralIndustry.get('v.value') != '' && referralIndustry.get('v.value') != null) {
                leadObj[referralIndustry.get('v.fieldName')] = referralIndustry.get('v.value');
            }else{
                checkBlank = true;
            }
            
            if(location.get('v.value') != '' && location.get('v.value') != null) {
                leadObj[location.get('v.fieldName')] = location.get('v.value');
            }else{
                checkBlank = true;
            }
            
            if(lastName.get('v.value') != '' && lastName.get('v.value') != null) {
                leadObj[lastName.get('v.fieldName')] = lastName.get('v.value');
            }else{
                checkBlank = true;
            }
            
            if(referralEmail.get('v.value') != '' && referralEmail.get('v.value') != null) {
                leadObj[referralEmail.get('v.fieldName')] = referralEmail.get('v.value');
            }else{
                checkBlank = true;
            }
            
        }
        console.log(leadObj);
        
        if(checkBlank == true) {
            console.log( 'In If --> ' );
            helper.showErrorToast(component,event, helper, 'Please Fill the required Fields');
        }else {
            component.set("v.showSpinner", true);
            helper.performSave(component,event,leadObj);
        }
        //console.log(JSON.stringify(component.find("leadDetail")));
        //component.set("v.channelValue",component.find('selectChannel').get('v.value'));
        //component.set("v.activeSections","['Channel','LeadDetails','sectionRefer']");
        //alert(component.find('selectChannel').get('v.value') + ' pie is good.');
    },
    
    cancel : function(component, event, helper) {
        helper.cancelPage(component, event, helper);
    },
    getCountry : function(component, event, helper) {
    var countrySeleted = event.getSource().get("v.value");
    console.log( 'Country Selected - '+countrySeleted);
    component.set("v.countryValue",countrySeleted);
    console.log("Country value in change function - "+component.get("v.countryValue"));
	},
})