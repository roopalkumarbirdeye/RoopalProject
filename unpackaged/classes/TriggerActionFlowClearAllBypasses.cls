/**
 * @description       : Sets the static bypass to false for all objects, apex actions, or flow actions.
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
public inherited sharing class TriggerActionFlowClearAllBypasses {
	@InvocableMethod(
		category='Trigger Action Flow'
		label='Clear All Bypasses'
		description='Sets the static bypass to false for all objects, apex actions, or flow actions.'
	)
	public static void clearAllBypasses(List<String> requests) {
		TriggerActionFlowBypassProcessor bypassProcessor = new ClearBypassesProcessor();
		for (String myRequest : requests) {
			bypassProcessor.execute(myRequest, myRequest);
		}
	}

	private class ClearBypassesProcessor extends TriggerActionFlowBypassProcessor {
		protected override void processApexBypasses(String name) {
			MetadataTriggerHandler.clearAllBypasses();
		}

		protected override void processFlowBypasses(String name) {
			TriggerActionFlow.clearAllBypasses();
		}

		protected override void processObjectBypasses(String name) {
			TriggerBase.clearAllBypasses();
		}
	}
}