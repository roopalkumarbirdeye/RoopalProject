({
    doInit : function(component, event, helper){
        var selectProdName;// = component.get("v.selectProdName");
        var selectProdId = component.get("v.selectProdId");
        var description=''; 
        console.log(":: selectProdId :: "+selectProdId);
        
        var listAvailablePlans = component.get("v.listAvailablePlans");
        var listAvailableAddOns = component.get("v.listAvailableAddOns");
var hidePayments = component.get("v.hidePayments");
        console.log(":: listAvailableAddOns >>>> :: "+listAvailableAddOns);
        if(!($A.util.isUndefined(listAvailablePlans) || $A.util.isEmpty(listAvailablePlans))){
            for(var i = 0; i<listAvailablePlans.length; i++){
                console.log((listAvailablePlans[i].itemData.Id == selectProdId)+":: listAvailablePlans[i].itemData.Id :: "+listAvailablePlans[i].itemData.Id);
                if(listAvailablePlans[i].itemData.Id == selectProdId){
                    selectProdName = listAvailablePlans[i].itemData.Name;
                    //BIRD-2904
                    if(listAvailablePlans[i].itemData.Description){
                        description = listAvailablePlans[i].itemData.Description;
                    }
                    
                }
            }
        }
        component.set("v.planDescription", description);
 		if(!($A.util.isUndefined(listAvailableAddOns) || $A.util.isEmpty(listAvailableAddOns))){
            listAvailableAddOns = helper.hide10DLCProducts(component, event,listAvailableAddOns);
            //component.set("v.listAvailableAddOns",listAvailableAddOns);
            if(hidePayments){
                 const paymentsCardReader = ['Payments_Card_Readers','Payments_Mobile_Card_Readers'];
                 const paymentGroupArr = ['Payments_T2P_DBCard', 'Payments_T2P_CDCard_AMEX', 'Payments_T2P_CDCard_M_V_D','Payments_Card_Readers','Payments_Mobile_Card_Readers','Card_Reader_Debit_Cards','Card_Reader_Amex','Card_Reader_Credit_Card_M_V_D','Payments_Integrations','Chargeback_fees'];

		if(component.get("v.countryCode")=='AUD'){
               if(!paymentGroupArr.includes('BECSDD')){
                    paymentGroupArr.push('BECSDD');
                }
            }else{
                if(!paymentGroupArr.includes('ACH')){
                    paymentGroupArr.push('ACH');
                }
            }
                 for(var k=0; k< listAvailableAddOns.length; k++){
                    if(paymentGroupArr.includes(listAvailableAddOns[k].itemData.ProductCode)){
                        listAvailableAddOns[k].isSelectedAddOn = true;
                        if(paymentsCardReader.includes(listAvailableAddOns[k].itemData.ProductCode)){
                            listAvailableAddOns[k].itemData.Quantity=0;
                        }
                        //listAvailableAddOns[k].isRemoved = false;
                    }
                }
                //component.set("v.listSelectedAddOnProd", listSelectedAddOnProd);
                //component.set("v.listAvailableAddOns",listAvailableAddOns);
            }
		}
        console.log(":: selectProdName >> :: "+selectProdName);
        const plansName = ['Basic - AU','Premium - AU','Standard - AU','Professional - AU','Flex - AU','Premium Plan','Starter','Flex','Growth','Dominate','Premium2 - UK','Premium1 - UK','Professional - UK','Standard - UK','Flex - UK'];
        const plansUKAUName = ['Basic Plan','Premium Plan','Standard Plan','Professional Plan','Basic - AU','Premium - AU','Standard - AU','Professional - AU','Flex - AU','Starter','Flex','Growth','Dominate','Premium2 - UK','Premium1 - UK','Professional - UK','Standard - UK','Flex - UK'];
        if(plansName.includes(selectProdName)){
            if(!($A.util.isUndefined(listAvailableAddOns) || $A.util.isEmpty(listAvailableAddOns))){
                var isdisabledMS = true;
                var isdisabledSocial = true;
                for(var i = 0; i<listAvailableAddOns.length; i++){
                    console.log(name+":: listAvailableAddOns[i].ItemData.Name ::"+listAvailableAddOns[i].itemData.Name);
                    if(listAvailableAddOns[i].itemData.Name == "Chatbot AI" && listAvailableAddOns[i].isSelectedAddOn){
                        isdisabledMS = false;                       
                    }                    
                    if(listAvailableAddOns[i].itemData.Name == "Social AI" && listAvailableAddOns[i].isSelectedAddOn){
                        isdisabledSocial = false;
                    }                    
                }
                if(description.includes("Chatbot AI")){                    
                    isdisabledMS = false;
                }
				if(description.includes("Social AI")){                    
                    isdisabledSocial = false;
                }                
                for(var i = 0; i<listAvailableAddOns.length; i++){
                    if(listAvailableAddOns[i].itemData.Name == "Managed services for chats" && isdisabledMS){
                        listAvailableAddOns[i].isSelectedAddOn = false;
                        listAvailableAddOns[i].isDisabledProduct = true;
                    }
                    if(plansUKAUName.includes(selectProdName)){
                        if(listAvailableAddOns[i].itemData.Name == "Managed services for social" && isdisabledSocial){
                            listAvailableAddOns[i].isSelectedAddOn = false;
                            listAvailableAddOns[i].isDisabledProduct = true;
                        }
                    }
                }
            }
        }        
        
    },
    onChangeCheckbox : function(component, event, helper){
        var name = event.getSource().get("v.class");
        var isSelected = event.getSource().get("v.labelClass");
        console.log(name+'::: value if selected :: '+isSelected);
        var selectProdName = component.get("v.selectProdName");
        
        console.log(name+":isSelected :: "+isSelected);
        component.set("v.defaultLoad", "defaultLoad");  
        var selectProdName;// = component.get("v.selectProdName");
        var selectProdId = component.get("v.selectProdId");
        
        
        var listAvailablePlans = component.get("v.listAvailablePlans");
        var listAvailableAddOns = component.get("v.listAvailableAddOns");
        console.log(":: listAvailableAddOns >>>> :: "+listAvailableAddOns);
        if(!($A.util.isUndefined(listAvailablePlans) || $A.util.isEmpty(listAvailablePlans))){
            for(var i = 0; i<listAvailablePlans.length; i++){
                console.log(":: listAvailablePlans[i].itemData.Id :: "+listAvailablePlans[i].itemData.Id);
                if(listAvailablePlans[i].itemData.Id == selectProdId){
                    selectProdName = listAvailablePlans[i].itemData.Name;
                }
            }
        }
        
        
        
         
    /*    if(isSelected && (name == 'Appointments Pro' || name == 'Appointments')){
            if(!($A.util.isUndefined(listAvailableAddOns) || $A.util.isEmpty(listAvailableAddOns))){
                for(var i = 0; i<listAvailableAddOns.length; i++){
                
                    if((name == 'Appointments Pro' && listAvailableAddOns[i].itemData.Name == 'Appointments') || (name == 'Appointments' && listAvailableAddOns[i].itemData.Name == 'Appointments Pro')){
                        listAvailableAddOns[i].isRemoved = true;
                    	listAvailableAddOns[i].isAddonCalulated = 'Yes';
                        listAvailableAddOns[i].isSelectedAddOn = false;
                        
                    }
                }
                
            }
            
        }    */
        
        //BIRD-2904
        const mutualAddons = ['Reviews','Reviews AI','Reviews Core','Reviews Core AI','Appointments Pro','Appointments','Listings AI','Listings Core AI','Benchmarking','Competitors AI','Insights','Insights AI','Yelp Bundle','Yelp Listings','Yelp Reviews' ];
        const reviewAddons = ['Reviews','Reviews AI','Reviews Core','Reviews Core AI'];
		const reviewAddonsRemove = ['Reviews','Reviews AI','Reviews Core','Reviews Core AI'];
        const insightAddons = ['Insights','Insights AI'];
        const insightAddonsRemove = ['Insights','Insights AI'];
        const CompAddons = ['Benchmarking','Competitors AI'];
        const CompAddonsRemove = ['Benchmarking','Competitors AI'];
        const YelpAddons = ['Yelp Bundle','Yelp Listings','Yelp Reviews'];
        const YelpAddonsRemove = ['Yelp Bundle','Yelp Listings','Yelp Reviews'];
        if(reviewAddonsRemove.includes(name)){
            reviewAddonsRemove.splice(reviewAddonsRemove.indexOf(name), 1);
        }
        if(insightAddonsRemove.includes(name)){
            insightAddonsRemove.splice(insightAddonsRemove.indexOf(name), 1);
        }
        if(CompAddonsRemove.includes(name)){
            CompAddonsRemove.splice(CompAddonsRemove.indexOf(name), 1);
        }
        if(name=='Yelp Bundle'){
            if(YelpAddonsRemove.includes(name)){
                YelpAddonsRemove.splice(YelpAddonsRemove.indexOf(name), 1);
            }
        }
        if(name=='Yelp Reviews' || name=='Yelp Listings'){
            if(YelpAddonsRemove.includes('Yelp Reviews')){
                YelpAddonsRemove.splice(YelpAddonsRemove.indexOf('Yelp Reviews'), 1);
            }
            
            if(YelpAddonsRemove.includes('Yelp Listings')){
                YelpAddonsRemove.splice(YelpAddonsRemove.indexOf('Yelp Listings'), 1);
            }
            
        }
       
        
        if(isSelected && mutualAddons.includes(name)){
            if(!($A.util.isUndefined(listAvailableAddOns) || $A.util.isEmpty(listAvailableAddOns))){
                for(var i = 0; i<listAvailableAddOns.length; i++){
                
                    if((name == 'Appointments Pro' && listAvailableAddOns[i].itemData.Name == 'Appointments') || (name == 'Appointments' && listAvailableAddOns[i].itemData.Name == 'Appointments Pro')
                    || (reviewAddons.includes(name) &&  reviewAddonsRemove.includes(listAvailableAddOns[i].itemData.Name)) 
                       || (CompAddons.includes(name) &&  CompAddonsRemove.includes(listAvailableAddOns[i].itemData.Name))
                       || (YelpAddons.includes(name) &&  YelpAddonsRemove.includes(listAvailableAddOns[i].itemData.Name))
                       || (insightAddons.includes(name) &&  insightAddonsRemove.includes(listAvailableAddOns[i].itemData.Name))
                      || (name == 'Listings AI' && listAvailableAddOns[i].itemData.Name == 'Listings Core AI') || (name == 'Listings Core AI' && listAvailableAddOns[i].itemData.Name == 'Listings AI')){
                        listAvailableAddOns[i].isRemoved = true;
                    	listAvailableAddOns[i].isAddonCalulated = 'Yes';
                        listAvailableAddOns[i].isSelectedAddOn = false;
                        
                    }
                }
                
            }
            
        }
        
        
        
        //To set isRemoved on new selection
        if(!($A.util.isUndefined(listAvailableAddOns) || $A.util.isEmpty(listAvailableAddOns))){
		const plansName = ['Basic - AU','Premium - AU','Standard - AU','Professional - AU','Flex - AU','Premium Plan','Starter','Flex','Growth','Dominate','Premium2 - UK','Premium1 - UK','Professional - UK','Standard - UK','Flex - UK'];
        const plansUKAUName = ['Basic Plan','Premium Plan','Standard Plan','Professional Plan','Basic - AU','Premium - AU','Standard - AU','Professional - AU','Flex - AU','Starter','Flex','Growth','Dominate','Premium2 - UK','Premium1 - UK','Professional - UK','Standard - UK','Flex - UK'];

            for(var i = 0; i<listAvailableAddOns.length; i++){
                //alert(name+":: listAvailableAddOns[i].ItemData.Name ::"+listAvailableAddOns[i].itemData.Name);
                if(listAvailableAddOns[i].itemData.Name == name){
                    listAvailableAddOns[i].isRemoved = false;
                    listAvailableAddOns[i].isAddonCalulated = 'No';
                    
                }
        		if(plansName.includes(selectProdName)){               
                    if(listAvailableAddOns[i].itemData.Name == "Managed services for chats" && name == "Chatbot AI"){
                        if(!isSelected){
                            listAvailableAddOns[i].isSelectedAddOn = false;
                        	listAvailableAddOns[i].isDisabledProduct = true;
                        }else{
                            listAvailableAddOns[i].isDisabledProduct = false;
                        }
                        
                    }
                    if(plansUKAUName.includes(selectProdName)){
                       if(listAvailableAddOns[i].itemData.Name == "Managed services for social" && name == "Social AI"){
                        if(!isSelected){
                            listAvailableAddOns[i].isSelectedAddOn = false;
                        	listAvailableAddOns[i].isDisabledProduct = true;
                        }else{
                            listAvailableAddOns[i].isDisabledProduct = false;
                        }
                        
                    } 
                    }
                }
            }
        }
        
        console.log(":: listAvailableAddOns :: "+JSON.stringify(listAvailableAddOns));
        component.set("v.listAvailableAddOns",listAvailableAddOns);
        var listSelectedAddOnProd = component.get("v.listSelectedAddOnProd");
        if(isSelected == false){
            if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
                for(var i = 0; i<listSelectedAddOnProd.length; i++){
                    //alert('Name in if'+listSelectedAddOnProd[i].selectedItemData.Name__c);
                    if(listSelectedAddOnProd[i].selectedItemData.Name__c == name){
                        console.log(name+":: listSelectedAddOnProd[i].selectedItemData.Name__c :: "+listSelectedAddOnProd[i].selectedItemData.Name__c);
                        listSelectedAddOnProd[i].isRemoved = true;
                    }
			
		    if(listSelectedAddOnProd[i].selectedItemData.Name__c == "Managed services for chats" && name=='Chatbot AI'){
                        listSelectedAddOnProd[i].isRemoved = true;
                    }

		    if(listSelectedAddOnProd[i].selectedItemData.Name__c == "Managed services for social" && name=='Social AI'){
                        listSelectedAddOnProd[i].isRemoved = true;
                    }
                }
            }
        }else {
            if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
                
                for(var i = 0; i<listSelectedAddOnProd.length; i++){
                    //alert('Name in else'+listSelectedAddOnProd[i].selectedItemData.Name__c);
                    
                    if(listSelectedAddOnProd[i].selectedItemData.Name__c == name){
                        console.log(name+":: listSelectedAddOnProd[i].selectedItemData.Name__c :: "+listSelectedAddOnProd[i].selectedItemData.Name__c);
                        listSelectedAddOnProd[i].isRemoved = true;
                    }
                }
            }
        }
        
     /*   if(isSelected && (name == 'Appointments Pro' || name == 'Appointments')){
            if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
                for(var i = 0; i<listSelectedAddOnProd.length; i++){
                    if((name == 'Appointments Pro' && listSelectedAddOnProd[i].selectedItemData.Name__c == 'Appointments') || (name == 'Appointments' && listSelectedAddOnProd[i].selectedItemData.Name__c == 'Appointments Pro')){
                        listSelectedAddOnProd[i].isRemoved = true;
                    }
                    
                }
            }
        } */
        
        //BIRD-2904
        if(isSelected && mutualAddons.includes(name)){
            if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
                for(var i = 0; i<listSelectedAddOnProd.length; i++){
                    if((name == 'Appointments Pro' && listSelectedAddOnProd[i].selectedItemData.Name__c == 'Appointments') || (name == 'Appointments' && listSelectedAddOnProd[i].selectedItemData.Name__c == 'Appointments Pro')
                    || (reviewAddons.includes(name) &&  reviewAddonsRemove.includes(listSelectedAddOnProd[i].selectedItemData.Name__c)) 
                       || (CompAddons.includes(name) &&  CompAddonsRemove.includes(listSelectedAddOnProd[i].selectedItemData.Name__c)) 
                       || (YelpAddons.includes(name) &&  YelpAddonsRemove.includes(listSelectedAddOnProd[i].selectedItemData.Name__c)) 
                       || (insightAddons.includes(name) &&  insightAddonsRemove.includes(listSelectedAddOnProd[i].selectedItemData.Name__c))
                      || (name == 'Listings AI' && listSelectedAddOnProd[i].selectedItemData.Name__c == 'Listings Core AI') || (name == 'Listings Core AI' && listSelectedAddOnProd[i].selectedItemData.Name__c == 'Listings AI')){
                        listSelectedAddOnProd[i].isRemoved = true;
                    }
                    
                }
            }
        }
        
        
        var listSelectedAddOnProd = component.get("v.listSelectedAddOnProd");
        console.log(":: listSelectedAddOnProd Display Addon :: "+JSON.stringify(listSelectedAddOnProd));
        component.set("v.listSelectedAddOnProd", listSelectedAddOnProd);
        $A.enqueueAction(component.get('c.paymentPanel'));
    },
    onPaymentProductCheck : function(component, event, helper) {
        const defaultSelected = ['Payments_T2P_DBCard', 'Payments_T2P_CDCard_AMEX', 'Payments_T2P_CDCard_M_V_D'];
        const paymentsCardReader = ['Payments_Card_Readers','Payments_Mobile_Card_Readers'];
        const selectCardReader = ['Card_Reader_Debit_Cards','Card_Reader_Amex','Card_Reader_Credit_Card_M_V_D'];
        const paymentGroupArr = ['Payments_T2P_DBCard', 'Payments_T2P_CDCard_AMEX', 'Payments_T2P_CDCard_M_V_D','ACH','BECSDD','Payments_Card_Readers','Payments_Mobile_Card_Readers','Card_Reader_Debit_Cards','Card_Reader_Amex','Card_Reader_Credit_Card_M_V_D','Payments_Integrations'];

        var name = event.getSource().get("v.class");
        var index = event.getSource().get("v.labelClass");
        var paymentProds = component.get("v.listAvailableGroupAddOns");
        var listAvailableAddOn = component.get("v.listAvailableAddOns");
        var listSelectedAddOnProd = component.get("v.listSelectedAddOnProd");
        if(defaultSelected.includes(paymentProds.paymentsAddons[index].itemData.ProductCode)){
            if(paymentProds.paymentsAddons[index].isSelectedAddOn==true){
                for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                    if(defaultSelected.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                        paymentProds.paymentsAddons[i].isSelectedAddOn=true;
                    }
                }
            }else{
                for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                    if(defaultSelected.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                        paymentProds.paymentsAddons[i].isSelectedAddOn=false;
                    }
                }                    
            }
        }else if(paymentsCardReader.includes(paymentProds.paymentsAddons[index].itemData.ProductCode)){
            if(paymentProds.paymentsAddons[index].isSelectedAddOn==true){
                for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                    if(selectCardReader.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                        paymentProds.paymentsAddons[i].isSelectedAddOn=true;
                    }
                }                
            }else{
                var isRemoveCard = true;
                for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                    if(paymentsCardReader.includes(paymentProds.paymentsAddons[i].itemData.ProductCode) && paymentProds.paymentsAddons[i].isSelectedAddOn==true){
                        isRemoveCard = false;
                    }
                }
                if(isRemoveCard){
                    for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                        if(selectCardReader.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                            paymentProds.paymentsAddons[i].isSelectedAddOn=false;
                        }
                    }                    
                }
                
            }
        }
        
        component.set("v.listAvailableGroupAddOns",paymentProds);
        for(var i=0; i< paymentProds.paymentsAddons.length; i++){
            for(var j=0; j< listAvailableAddOn.length; j++){
                if(listAvailableAddOn[j].itemData.ProductCode == paymentProds.paymentsAddons[i].itemData.ProductCode){
                    listAvailableAddOn[j].isSelectedAddOn = paymentProds.paymentsAddons[i].isSelectedAddOn;
                }
            }
            
        }
        if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
            if(paymentProds.paymentsAddons[index].isSelectedAddOn == false){
                if(defaultSelected.includes(paymentProds.paymentsAddons[index].itemData.ProductCode)){
                    for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                        if(defaultSelected.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                            for(var j = 0; j<listSelectedAddOnProd.length; j++){
                                if(listSelectedAddOnProd[j].selectedItemData.Name__c == paymentProds.paymentsAddons[i].itemData.Name){
                                    listSelectedAddOnProd[j].isRemoved = true;
                                }
                            } 
                        }
                    }            
                }else if(paymentsCardReader.includes(paymentProds.paymentsAddons[index].itemData.ProductCode)){                
                    var isRemoveCardSelected = true;
                    for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                        if(paymentsCardReader.includes(paymentProds.paymentsAddons[i].itemData.ProductCode) && paymentProds.paymentsAddons[i].isSelectedAddOn==true){
                            isRemoveCardSelected = false;
                        }
                    }
                    for(var j = 0; j<listSelectedAddOnProd.length; j++){                
                        if(listSelectedAddOnProd[j].selectedItemData.Name__c == name){
                            listSelectedAddOnProd[j].isRemoved = true;
                        }
                    }
                    if(isRemoveCardSelected){
                        for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                            if(selectCardReader.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                                for(var j = 0; j<listSelectedAddOnProd.length; j++){
                                    if(listSelectedAddOnProd[j].selectedItemData.Name__c == paymentProds.paymentsAddons[i].itemData.Name){
                                        listSelectedAddOnProd[j].isRemoved = true;
                                    }
                                } 
                            }
                        } 
                    }           
                }else{
					for(var j = 0; j<listSelectedAddOnProd.length; j++){
                        if(listSelectedAddOnProd[j].selectedItemData.Name__c == name){
                            listSelectedAddOnProd[j].isRemoved = true;
                        }
                    }
                }
            }
        }
        
        var isRemoveChargeback = true;
        for(var i=0; i< paymentProds.paymentsAddons.length; i++){
            if(paymentGroupArr.includes(paymentProds.paymentsAddons[i].itemData.ProductCode) && paymentProds.paymentsAddons[i].isSelectedAddOn==true){
                isRemoveChargeback=false;
            }
        }
        for(var i=0; i< paymentProds.paymentsAddons.length; i++){            
            if(paymentProds.paymentsAddons[i].itemData.ProductCode=='Chargeback_fees'){
                if(isRemoveChargeback){
                    paymentProds.paymentsAddons[i].isSelectedAddOn=false;
                }else{
                    paymentProds.paymentsAddons[i].isSelectedAddOn=true;
                }
                
            }
            for(var j = 0; j<listSelectedAddOnProd.length; j++){
                if(listSelectedAddOnProd[j].selectedItemData.Name__c == paymentProds.paymentsAddons[i].itemData.Name){
                   if(paymentProds.paymentsAddons[i].isSelectedAddOn==true){
                        listSelectedAddOnProd[j].isRemoved = false;
                    }else{
                        listSelectedAddOnProd[j].isRemoved = true;                    
                    }
                }
            }
            for(var k=0; k< listAvailableAddOn.length; k++){
                if(listAvailableAddOn[k].itemData.ProductCode == paymentProds.paymentsAddons[i].itemData.ProductCode){
                    listAvailableAddOn[k].isSelectedAddOn = paymentProds.paymentsAddons[i].isSelectedAddOn;
                    if(paymentProds.paymentsAddons[i].isSelectedAddOn==true){
                        listAvailableAddOn[k].isRemoved = false;
                    }else{
                        listAvailableAddOn[k].isRemoved = true;                    
                    }
                    
                }
            }
        }
        
        
        component.set("v.defaultLoad", "defaultLoad");
        component.set("v.listAvailableGroupAddOns",paymentProds);
        component.set("v.listSelectedAddOnProd", listSelectedAddOnProd);
        component.set("v.listAvailableAddOns",listAvailableAddOn);
        
    },
    paymentPanel: function(component, event, helper) {
        
        var paymentProds = component.get("v.listAvailableGroupAddOns");
        var listAvailableAddOn = component.get("v.listAvailableAddOns");
        var listSelectedAddOnProd = component.get("v.listSelectedAddOnProd");
        if(component.get("v.countryCode")!='USD'){
            paymentProds.isShowPaymentSection==false
        }
        if(paymentProds.isShowPaymentSection==false){            
            for(var i=0; i< paymentProds.paymentsAddons.length; i++){ 
                paymentProds.paymentsAddons[i].isSelectedAddOn = false;
                if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
                    for(var j = 0; j<listSelectedAddOnProd.length; j++){
                        if(listSelectedAddOnProd[j].selectedItemData.Name__c == paymentProds.paymentsAddons[i].itemData.Name){
                            listSelectedAddOnProd[j].isRemoved = true;                        
                        }
                    }
                }
                for(var k=0; k< listAvailableAddOn.length; k++){
                    if(listAvailableAddOn[k].itemData.ProductCode == paymentProds.paymentsAddons[i].itemData.ProductCode){
                        listAvailableAddOn[k].isSelectedAddOn = false;
                        listAvailableAddOn[k].isRemoved = true;                         
                    }
                }
            }
        }
        if(paymentProds.isShowPaymentSection==true){
        	const defaultSelected = ['Payments_T2P_DBCard', 'Payments_T2P_CDCard_AMEX', 'Payments_T2P_CDCard_M_V_D','Chargeback_fees'];
		if(component.get("v.countryCode")=='AUD'){
                if(!defaultSelected.includes('BECSDD')){
                    defaultSelected.push('BECSDD');
                }
            }else{
                if(!defaultSelected.includes('ACH')){
                    defaultSelected.push('ACH');
                }
            }
			for(var i=0; i< paymentProds.paymentsAddons.length; i++){
                if(defaultSelected.includes(paymentProds.paymentsAddons[i].itemData.ProductCode)){
                    paymentProds.paymentsAddons[i].isSelectedAddOn=true;
                    if(!($A.util.isUndefined(listSelectedAddOnProd) || $A.util.isEmpty(listSelectedAddOnProd))){
                        for(var j = 0; j<listSelectedAddOnProd.length; j++){
                            if(listSelectedAddOnProd[j].selectedItemData.Name__c == paymentProds.paymentsAddons[i].itemData.Name){
                                listSelectedAddOnProd[j].isRemoved = false;                        
                            }
                        }
                    }
                    for(var k=0; k< listAvailableAddOn.length; k++){
                        if(listAvailableAddOn[k].itemData.ProductCode == paymentProds.paymentsAddons[i].itemData.ProductCode){
                            listAvailableAddOn[k].isSelectedAddOn = true;
                            listAvailableAddOn[k].isRemoved = false;
                        }
                    }
            	}
            }
        }
        component.set("v.defaultLoad", "defaultLoad");
        component.set("v.listAvailableGroupAddOns",paymentProds);
        component.set("v.listSelectedAddOnProd", listSelectedAddOnProd);
        component.set("v.listAvailableAddOns",listAvailableAddOn);
    },
})