({
	loadResellerPlans : function(component, event){
        
        var OpportunityId = component.get("v.OpportunityId");
        var objOpportunity = component.get("v.objOpportunity");
        var defaultLoad = component.get("v.defaultLoad");
        console.log("defaultLoad00"+defaultLoad);
        //alert(":: OpportunityId . :: "+OpportunityId);
        console.log("billfrequency"+ component.get("v.billFrequency"));
        if(objOpportunity.Pilot_Type__c !=null && objOpportunity.Pilot_Type__c!='No Pilot'){
            var billfrequencyopp = component.get("v.billFrequency");
        }
        else {
             var billfrequencyopp = objOpportunity.Billing_Frequency__c;
        }
        var action = component.get("c.getResellerPlans");
        action.setParams({
            "opId":OpportunityId,
            "billfrequency" :  billfrequencyopp
        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            console.log(': state:: '+state);
            if (state === "SUCCESS"){
                var resellerPlans = response.getReturnValue();
                console.log(":: resellerPlans---------->Display :: "+JSON.stringify(resellerPlans));
                component.set("v.resellerPlans", resellerPlans);
                var prodId = resellerPlans[0].prod2.Id;
                component.set("v.selectProdId", prodId);
                this.getResellerPlanPriceHelper(component, event, prodId);
                if(!($A.util.isUndefined(defaultLoad) && $A.util.isEmpty(defaultLoad)) && objOpportunity.Pilot_Type__c !=null && objOpportunity.Pilot_Type__c!='No Pilot'){
                this.getResellerOptionalProdsHelperPilot(component, event, prodId);
                }
                else {
                   this.getResellerOptionalProdsHelper(component, event, prodId);  
                   
                }
            }else{
                //component.set("v.showSpinner", false);
            }
        });
        $A.enqueueAction(action);
    },
    
    getResellerPlanPriceHelper : function(component, event, prodId){
        
        //alert(":: selectProductHelper  prodId :: "+prodId);
        var OpportunityId = component.get("v.OpportunityId");
        var currencyCode = component.get("v.currencyCode");
        var action = component.get("c.calculateResellerPlanPrice");
        action.setParams({
            "productId": prodId,
            "oppId": OpportunityId,
            "currencyCode" :currencyCode 
        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            console.log(': state:: '+state);
            if (state === "SUCCESS"){
                component.set("v.showSpinner", false);
                
                var resellerWrap = response.getReturnValue();
                console.log(":: resellerWrap :: "+JSON.stringify(resellerWrap.listSelectedPlan));
                
                component.set("v.resellerSelectedPlan", resellerWrap.listSelectedPlan);
                component.set("v.resellerProds", resellerWrap.listOptionalProds);
            }
        });
        $A.enqueueAction(action);
    },
    
    getResellerOptionalProdsHelper : function(component, event, prodId){
        
        console.log(":: selectProductHelper  prodId :: "+prodId);
          var objOpportunity = component.get("v.objOpportunity");
         var OpportunityId = component.get("v.OpportunityId");
        var countrycode =component.get("v.countryCode");
        console.log('countrycode000'+countrycode);
        if (countrycode =='USD'){
            countrycode='United States';
        }
        var action = component.get("c.getResellerOptionalProds");
        action.setParams({
            "productId": prodId,
            "oppId": OpportunityId,
            "billingCountry":countrycode
        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            console.log(': state:: '+state);
            if (state === "SUCCESS"){
                component.set("v.showSpinner", false);
                
                var resellerProds = response.getReturnValue();
                console.log(":: resellerProds :: "+JSON.stringify(resellerProds));
				const dlcProductArr = ['reg_fee_standard','reg_fee_low_volume','texting_campaign_fee_standard','texting_campaign_fee_low_volume','reg_fee_tollfree','texting_campaign_fee_tollfree'];
                if(!($A.util.isUndefined(resellerProds) && $A.util.isEmpty(resellerProds))){
                    for(var i = 0; i < resellerProds.length; i++){
                        //BIRDEYE-91579-Managed Services SKU (Birdeye Prime)->SFDC Changes-->
                        //BIRD-77578
                        if(resellerProds[i].optionalProds.Name__c == "Benchmarking" || resellerProds[i].optionalProds.Name__c == "Mass Texting" || resellerProds[i].optionalProds.Name__c == "Appointments Pro"  || resellerProds[i].optionalProds.Name__c == "Appointments" || resellerProds[i].optionalProds.Name__c == "Listings Core AI" || resellerProds[i].optionalProds.Name__c == "Listings Hospitality" || resellerProds[i].optionalProds.Name__c == "Reviews Core" || resellerProds[i].optionalProds.Name__c == "Listings Healthcare" || resellerProds[i].optionalProds.Name__c == "Messaging AI"
                          || resellerProds[i].optionalProds.Name__c == "Competitors AI" || resellerProds[i].optionalProds.Name__c == "Reviews Core AI" || resellerProds[i].optionalProds.Name__c == "Insights AI" || resellerProds[i].optionalProds.Name__c == "Reviews" || resellerProds[i].optionalProds.Name__c == "Yelp Reviews" || resellerProds[i].optionalProds.Name__c == "Yelp Listings" || resellerProds[i].optionalProds.Name__c == "Yelp Bundle"){
                            resellerProds[i].isSelectedProd = false;
                          //  break;
                        }
                        if (objOpportunity.Pilot_Type__c !=null && objOpportunity.Pilot_Type__c!='No Pilot'  && ( resellerProds[i].optionalProds.Name__c == 'Social AI' || resellerProds[i].optionalProds.Name__c == 'Listings AI')){
                             resellerProds[i].isSelectedProd = false;
                        }
                        if(dlcProductArr.includes(resellerProds[i].optionalProds.Product2.ProductCode)){
                            resellerProds[i].productDisplayStr = 'hide';
                        }
                        if (objOpportunity.Pilot_Type__c !=null && objOpportunity.Pilot_Type__c!='No Pilot' && ( resellerProds[i].optionalProds.Name__c == 'Social AI' || resellerProds[i].optionalProds.Name__c == 'Listings AI' ||  resellerProds[i].optionalProds.Name__c == 'Messaging AI' || resellerProds[i].optionalProds.Name__c == 'Reviews AI')){
                            resellerProds[i].optionalProds.Quantity =10;
                        }
                    }
                }
                component.set("v.resellerProds", resellerProds);
                 console.log(":: resellerProds22 :: "+JSON.stringify(resellerProds));
            }
        });
        $A.enqueueAction(action);
    },
    getResellerOptionalProdsHelperPilot : function(component, event, prodId){
         var resellerProdsPilot =component.get("v.resellerProds");
          component.set("v.showSpinner", true);
        console.log(":: selectProductHelper  prodId :: "+prodId);
          var objOpportunity = component.get("v.objOpportunity");
         var OpportunityId = component.get("v.OpportunityId");
        var countrycode =component.get("v.countryCode");
        console.log('countrycode000'+countrycode);
        if (countrycode =='USD'){
            countrycode='United States';
        }
        var action = component.get("c.getResellerOptionalProds");
        action.setParams({
            "productId": prodId,
            "oppId": OpportunityId,
            "billingCountry":countrycode
        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            console.log(': state:: '+state);
            if (state === "SUCCESS"){
                component.set("v.showSpinner", false);
                
                var resellerProds = response.getReturnValue();
                console.log(":: resellerProds :: "+JSON.stringify(resellerProds));
				const dlcProductArr = ['reg_fee_standard','reg_fee_low_volume','texting_campaign_fee_standard','texting_campaign_fee_low_volume','reg_fee_tollfree','texting_campaign_fee_tollfree'];
                if(!($A.util.isUndefined(resellerProds) && $A.util.isEmpty(resellerProds))){
                    for(var i = 0; i < resellerProds.length; i++){
                        //BIRDEYE-91579-Managed Services SKU (Birdeye Prime)->SFDC Changes-->
                        //BIRD-77578
                        if(resellerProds[i].optionalProds.Name__c == "Benchmarking" || resellerProds[i].optionalProds.Name__c == "Mass Texting" || resellerProds[i].optionalProds.Name__c == "Appointments Pro"  || resellerProds[i].optionalProds.Name__c == "Appointments" || resellerProds[i].optionalProds.Name__c == "Listings Core AI" || resellerProds[i].optionalProds.Name__c == "Listings Hospitality" || resellerProds[i].optionalProds.Name__c == "Reviews Core" || resellerProds[i].optionalProds.Name__c == "Listings Healthcare" || resellerProds[i].optionalProds.Name__c == "Messaging AI"
                          || resellerProds[i].optionalProds.Name__c == "Competitors AI" || resellerProds[i].optionalProds.Name__c == "Reviews Core AI" || resellerProds[i].optionalProds.Name__c == "Insights AI" || resellerProds[i].optionalProds.Name__c == "Reviews" || resellerProds[i].optionalProds.Name__c == "Reviews Core" || resellerProds[i].optionalProds.Name__c == "Yelp Reviews" || resellerProds[i].optionalProds.Name__c == "Yelp Listings" || resellerProds[i].optionalProds.Name__c == "Yelp Bundle"){
                            resellerProds[i].isSelectedProd = false;
                          //  break;
                        }
                        if (objOpportunity.Pilot_Type__c !=null && objOpportunity.Pilot_Type__c!='No Pilot'  && ( resellerProds[i].optionalProds.Name__c == 'Social AI' || resellerProds[i].optionalProds.Name__c == 'Listings AI')){
                             resellerProds[i].isSelectedProd = false;
                        }
                        if(dlcProductArr.includes(resellerProds[i].optionalProds.Product2.ProductCode)){
                            resellerProds[i].productDisplayStr = 'hide';
                        }
                        if (objOpportunity.Pilot_Type__c !=null && objOpportunity.Pilot_Type__c!='No Pilot' && ( resellerProds[i].optionalProds.Name__c == 'Social AI' || resellerProds[i].optionalProds.Name__c == 'Listings AI' ||  resellerProds[i].optionalProds.Name__c == 'Messaging AI' || resellerProds[i].optionalProds.Name__c == 'Reviews AI')){
                            resellerProds[i].optionalProds.Quantity =10;
                        }
                    }
                      
                     for(var i = 0; i < resellerProds.length; i++){
                         for (var j = 0; j < resellerProdsPilot.length; j++)   {
                             if (resellerProds[i].optionalProds.Name__c ==resellerProdsPilot[j].optionalProds.Name__c ){
                                 resellerProds[i].isSelectedProd = true;
                                 resellerProds[i]=resellerProdsPilot[j];
                             }
                           
                         }
                        
                       
                     }
                    for(var i = 0; i < resellerProds.length; i++){
                     if (resellerProds[i].isSelectedProd == false) {
                              //  resellerProdsPilot.push(resellerProds[i]);
                             }
                    }
                       component.set("v.resellerProds", resellerProds);
                }
               
               // component.set("v.resellerProds", resellerProds);
                 console.log(":: resellerProds22 :: "+JSON.stringify(resellerProds));
            }
        });
        $A.enqueueAction(action);
    },
    
    getOptionalProdPrice : function(component, event, helper){
        
        var isProfsPlan = component.get("v.isProfsPlan");
        var isManagedPlan = component.get("v.isProfsPlan");
        //alert(":: getOptionalProdPrice :: ");
        var objOpportunity = component.get("v.objOpportunity");
        var currencyCode = component.get("v.currencyCode");
        var selectProdId = component.get("v.selectProdId");
        //alert(":: selectAddOnProduct selectProdId :: "+selectProdId);
        var Quantity = component.get("v.resellerSelectedPlan")[0].planLineItem.Quantity;
        console.log('SahilQuanitity'+Quantity);
        var OpportunityId = component.get("v.OpportunityId");
        //alert("::OpportunityId : "+OpportunityId);
        var action = component.get("c.calculateOptionalProdPrice");
        action.setParams({
            "selectedtProds":JSON.stringify(component.get("v.resellerProds")),
            "oppId": OpportunityId,
            "selectProdId":selectProdId,
            "submonths":component.get("v.subscriptionMonths"),
            "Quantity": component.get("v.resellerSelectedPlan")[0].planLineItem.Quantity,
            "currencyCode" :currencyCode,
            "billfrequency" : objOpportunity.Billing_Frequency__c

        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            //alert(': state:: '+state);
            if(state === "SUCCESS"){
                var resellerProds = response.getReturnValue();
                const dlcProductArr = ['reg_fee_standard','reg_fee_low_volume','texting_campaign_fee_standard','texting_campaign_fee_low_volume'];
                for(var i=0; i<resellerProds.length; i++){
                    if(dlcProductArr.includes(resellerProds[i].optionalProds.Product2.ProductCode)){
                        resellerProds[i].productDisplayStr = 'hide';
                        resellerProds[i].optionalProds.UnitPrice=0;
                        resellerProds[i].optionalProds.ListPrice__c=0;
						resellerProds[i].originalListPrice = 0;
						resellerProds[i].originalUnitPrice = 0;
                        resellerProds[i].optionalProds.Quantity=0;
                    }
                }
                console.log(":: getOptionalProdPrice resellerProds :: "+JSON.stringify(resellerProds));
                component.set("v.resellerProds", resellerProds);
                var resellerPlans = component.get("v.resellerPlans");
                var resellerSelectedPlan = component.get("v.resellerSelectedPlan");
                //alert("::resellerSelectedPlan getOptionalProdPrice :: "+JSON.stringify(resellerSelectedPlan));
                //Get the event using event name. 
                var resellerFlowNavigator = $A.get("e.c:ResellerFlowNavigator"); 
                //Set event attribute value
                resellerFlowNavigator.setParams({
                    "navigateTo":"detailView",
                    "isProfsPlan":isProfsPlan,
                    "isManagedPlan":isManagedPlan,
                    "defaultLoad":component.get("v.defaultLoad"),
                    "selectProdId":component.get("v.selectProdId"),
                    "billFrequency":objOpportunity.Billing_Frequency__c,
                    "resellerSelectedPlan" : resellerSelectedPlan,
                    "resellerProds":component.get("v.resellerProds"),
                    "approver":component.get("v.approver"),
                    "subscriptionDate":component.get("v.subscriptionDate"),
                    "discount":component.get("v.discount"),
                    "objOpportunity":component.get("v.objOpportunity"),
                    "specialTerms":component.get("v.specialTerms"),
                    "discountReason":component.get("v.discountReason"),
                    // BIRDEYE-90722-Capture Reasons for 12 month agreements
                    "ReasonYear":component.get("v.ReasonYear"),
                    "payment":component.get("v.paymentType"),
                    "invoicTerm":component.get("v.invoice"),
                    "OpportunityId":OpportunityId,
                    "resellerPlans" : resellerPlans,
                    "subscriptionMonths":component.get("v.subscriptionMonths"),
                    "paidDate": component.get("v.paidDate"),
   		            "freeMonths":component.get("v.freeMonths"),
         		    "setupFeesCharged": component.get("v.setupFeesCharged"),
   		            "noofinvoices":component.get("v.noofinvoices"),
 		            "monthlyInvoice": component.get("v.monthlyInvoice"),
					"setupFeeDiscountReason": component.get("v.setupFeeDiscountReason")
                });
                resellerFlowNavigator.fire();
            }
        });
        $A.enqueueAction(action);
        
    },
    
})