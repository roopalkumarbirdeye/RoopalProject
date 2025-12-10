/**
 * @description       : Flow bypass abstact class for while execute triggers.
 * @author            : Ravi and Yash
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
public inherited sharing abstract class TriggerActionFlowBypassProcessor {
	public void execute(String requestType, String requestName) {
		if (!TriggerActionConstants.REQUEST_TYPES.contains(requestType)) {
			throw new IllegalArgumentException(TriggerActionConstants.INVALID_TYPE);
		} else if (requestType == TriggerActionConstants.FLOW_STRING) {
			this.processFlowBypasses(requestName);
		} else if (requestType == TriggerActionConstants.APEX_STRING) {
			this.processApexBypasses(requestName);
		} else if (requestType == TriggerActionConstants.OBJECT_STRING) {
			this.processObjectBypasses(requestName);
		}
	}

	protected abstract void processApexBypasses(String requestType);
	protected abstract void processFlowBypasses(String requestType);
	protected abstract void processObjectBypasses(String requestType);
}