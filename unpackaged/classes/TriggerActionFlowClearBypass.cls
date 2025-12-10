/**
 * @description       : Sets the static bypass to false for this object, apex action, or flow action..
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
public inherited sharing class TriggerActionFlowClearBypass {
	@InvocableMethod(
		category='Trigger Action Flow'
		label='Clear Bypass'
		description='Sets the static bypass to false for this object, apex action, or flow action.'
	)
	public static void clearBypass(List<Request> requests) {
		TriggerActionFlowBypassProcessor bypassProcesser = new FlowClearBypassProcessor();
		for (Request myRequest : requests) {
			bypassProcesser.execute(myRequest.bypassType, myRequest.name);
		}
	}

	public class Request {
		@InvocableVariable(
			label='Name'
			description='API Name of the trigger action flow, class, or sObject'
			required=true
		)
		public String name;
		@InvocableVariable(
			label='Bypass Type'
			description='Apex, Flow, or Object'
			required=true
		)
		public String bypassType;
	}

	private class FlowClearBypassProcessor extends TriggerActionFlowBypassProcessor {
		protected override void processApexBypasses(String name) {
			MetadataTriggerHandler.clearBypass(name);
		}

		protected override void processFlowBypasses(String name) {
			TriggerActionFlow.clearBypass(name);
		}

		protected override void processObjectBypasses(String name) {
			TriggerBase.clearBypass(name);
		}
	}
}