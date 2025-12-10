/**
 * @description       : Returns if the bypass for this object, apex action, or flow action is set to true.
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
public inherited sharing class TriggerActionFlowIsBypassed {
	@InvocableMethod(
		category='Trigger Action Flow'
		label='Is Bypassed'
		description='Returns if the bypass for this object, apex action, or flow action is set to true.'
	)
	public static List<Boolean> isBypassed(List<Request> requests) {
		List<Boolean> results = new List<Boolean>();
		FlowIsBypassedProcesser bypassProcesser = new FlowIsBypassedProcesser();
		for (Request myRequest : requests) {
			bypassProcesser.execute(myRequest.bypassType, myRequest.name);
			results.add(bypassProcesser.getHasBeenBypassed());
		}
		return results;
	}

	public class Request {
		@InvocableVariable
		public String name;
		@InvocableVariable
		public String bypassType;
	}

	private class FlowIsBypassedProcesser extends TriggerActionFlowBypassProcessor {
		private Boolean hasBeenBypassed = false;

		public Boolean getHasBeenBypassed() {
			return this.hasBeenBypassed;
		}

		protected override void processApexBypasses(String name) {
			this.hasBeenBypassed = MetadataTriggerHandler.isBypassed(name);
		}

		protected override void processFlowBypasses(String name) {
			this.hasBeenBypassed = TriggerActionFlow.isBypassed(name);
		}

		protected override void processObjectBypasses(String name) {
			this.hasBeenBypassed = TriggerBase.isBypassed(name);
		}
	}
}