({
	doInit : function(component, event, helper) {
		helper.getRetentionScore(component, event);
        helper.getAnnualOnlyCondition(component, event); //BIRD-148795
	}
})