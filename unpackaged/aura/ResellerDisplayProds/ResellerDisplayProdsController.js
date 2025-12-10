({
	doInit : function(component, event, helper){
        var defaultLoad = component.get("v.defaultLoad");
        //alert("::defaultLoad :: "+defaultLoad);
       var opp = component.get("v.objOpportunity");
        if(opp!=null){
            
            component.set("v.currencyCode",opp.CurrencyIsoCode);

        }
     if(opp.Pilot_Type__c !=null && opp.Pilot_Type__c!='No Pilot'){
          console.log('SD3333333');
            component.set("v.billFrequency", 'Monthly'); 
            component.set("v.objOpportunity.Billing_Frequency__c", 'Monthly'); 
             component.set("v.billingfrequencybooleanpilot", false);
         component.set("v.pilotcheck",true);
         // helper.getProductsOnLoad(component, event, helper);
       }
        if(defaultLoad != "prev" || (opp.Pilot_Type__c !=null && opp.Pilot_Type__c!='No Pilot')){
           // alert("loadResellerPlans calling....")
            helper.loadResellerPlans(component, event, helper);   
       }
        
        
	},
    goBackToOpp : function (component, event, helper){
        var OpportunityId = component.get("v.OpportunityId");
        window.location.href = "/"+OpportunityId;
    },
     onChangeFrequency : function (component, event, helper) {         
         var objOpportunity = component.get("v.objOpportunity");
         component.set("v.showSpinner", true); 
         component.set("v.specialTerms","");
         component.set("v.resellerProds", "");
         component.set("v.resellerSelectedPlan", "");
         component.set("v.defaultLoad",'');
         helper.loadResellerPlans(component, event, helper);
    },

    onChangeUpdateCurrency:function (component, event, helper) {

        var objOpportunity = component.get("v.objOpportunity");
        objOpportunity.CurrencyIsoCode = component.get("v.currencyCode");
        component.set("v.objOpportunity",objOpportunity);
        component.set("v.showSpinner", true); 
        component.set("v.specialTerms","");
		component.set("v.resellerProds", "");
        component.set("v.resellerSelectedPlan", "");
        component.set("v.defaultLoad",'');
        
        helper.getResellerPlanPriceHelper(component, event, component.get("v.selectProdId"));
        helper.getResellerOptionalProdsHelper(component, event, component.get("v.selectProdId"));
    },
    
    onChangeRadio : function (component, event, helper){

        component.set("v.showSpinner", true);
        var selectedId = event.getSource().get("v.text");
        var selectProdName = event.getSource().get("v.name");
        //alert(selectedId+"::selectedId -- "+selectProdName);
        component.set("v.selectProdName", selectProdName);
        component.set("v.specialTerms","");
        component.set("v.selectProdId", selectedId);
        component.set("v.defaultLoad", selectProdName);
		component.set("v.resellerProds", "");
        component.set("v.resellerSelectedPlan", "");
        
        
        var features = component.get("v.appointmentProFeatures");
        var appointmentPro = []
        for(let i=0; i < features.length ; i++ ){
            appointmentPro.push({name: features[i].name,
                                 description : features[i].description,
                                 selected : true});
            
        }
        component.set("v.appointmentProFeatures", appointmentPro);
        
        
        helper.getResellerPlanPriceHelper(component, event, selectedId);
        helper.getResellerOptionalProdsHelper(component, event, selectedId);
    },
    
    goToNext : function(component, event, helper){
        
        component.set("v.showSpinner", true);
        var defaultLoad = component.get("v.defaultLoad");
        console.log("::goToNext--defaultLoad :: "+defaultLoad);
        var selectProdName = component.get("v.selectProdName");
        var objOpportunity = component.get("v.objOpportunity");
        var selectProdId = component.get("v.selectProdId");
        var resellerPlans = component.get("v.resellerPlans");
        var resellerProds = component.get("v.resellerProds");
        var resellerSelectedPlan = component.get("v.resellerSelectedPlan");
        
        console.log("::: resellerProds >>> "+JSON.stringify(resellerProds[0]));
        
        var listSelectedList = component.get("v.resellerProds");
        var features = component.get("v.appointmentProFeatures");
        for(let i = 0; i < listSelectedList.length; i++){
            if(listSelectedList[i].optionalProds.Name__c == 'Appointments Pro' && listSelectedList[i].isSelectedProd){
                let featureSelected = false;
                for(let j=0; j < features.length ; j++ ){
                    if(features[j].selected){
                        featureSelected = true;
                    }
                }
                if(!featureSelected){
                    component.set("v.showSpinner", false);
                    component.set("v.toastmsg", "Please select at least one Feature when choosing Appointments Pro.");
                    component.set("v.toastType", "warning");
                    component.set("v.showHideMessage", true);
                    setTimeout(function(){ component.set("v.showHideMessage", false); }, 4000);
                    return null;
                }  
            }
        }
        
        if(defaultLoad == "prev"){
            
            //Get the event using event name. 
            var resellerFlowNavigator = $A.get("e.c:ResellerFlowNavigator"); 
            //Set event attribute value
            resellerFlowNavigator.setParams({
                "navigateTo":"detailView",
                "defaultLoad":component.get("v.defaultLoad"),
                "selectProdId":component.get("v.selectProdId"),
                "billFrequency":objOpportunity.Billing_Frequency__c,
                "resellerSelectedPlan" : resellerSelectedPlan,
                "resellerProds":resellerProds,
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
                "OpportunityId":component.get("v.OpportunityId"),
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
        }else{
            console.log("::calling getOptionalProdPrice....");
            helper.getOptionalProdPrice(component, event, helper);
        }
        
    },
})