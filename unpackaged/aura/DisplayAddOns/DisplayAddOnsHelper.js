({
	hide10DLCProducts : function(component, event,listAvailableAddOns) {
        var objOpportunity = component.get("v.objOpportunity");
	const dlcProductArr = ['reg_fee_standard','reg_fee_low_volume','texting_campaign_fee_standard','texting_campaign_fee_low_volume'];
	const yelp = ['yelplistings'];

        for(var i=0; i<listAvailableAddOns.length; i++){
            if(dlcProductArr.includes(listAvailableAddOns[i].itemData.ProductCode)){                	   
                listAvailableAddOns[i].isDisplayProduct=false;
                listAvailableAddOns[i].isAddonCalulated = 'Yes';
            }
            
            if(yelp.includes(listAvailableAddOns[i].itemData.ProductCode) && (objOpportunity.Opportunity_Sales_Segment__c == 'Commercial' || objOpportunity.Opportunity_Sales_Segment__c == 'Enterprise')){                	   
                listAvailableAddOns[i].isDisplayProduct=false;
                listAvailableAddOns[i].isAddonCalulated = 'Yes';
            }
        }
        return listAvailableAddOns;
	}
})