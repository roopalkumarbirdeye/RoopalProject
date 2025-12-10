/**
 * @description       : Sets the static bypass to true for this object, apex action, or flow action.
 * @author            : Ravi and Yash
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
public inherited sharing class TriggerActionFlowBypass {
	@InvocableMethod(
		category='Trigger Action Flow'
		label='Bypass'
		description='Sets the static bypass to true for this object, apex action, or flow action.'
	)
	public static void bypass(List<Request> requests) {
		TriggerActionFlowBypassProcessor bypassProcessor = new FlowBypassProcessor();
		for (Request myRequest : requests) {
			bypassProcessor.execute(myRequest.bypassType, myRequest.name);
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

	private class FlowBypassProcessor extends TriggerActionFlowBypassProcessor {
		protected override void processApexBypasses(String name) {
			MetadataTriggerHandler.bypass(name);
		}

		protected override void processFlowBypasses(String name) {
			TriggerActionFlow.bypass(name);
		}

		protected override void processObjectBypasses(String name) {
			TriggerBase.bypass(name);
		}
	}
}