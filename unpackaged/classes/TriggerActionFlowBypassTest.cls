/**
 * @description       : Test class for TriggerActionFlowBypass class.
 * @author            : Ravi and Yash
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
@IsTest(isParallel=true)
private class TriggerActionFlowBypassTest {
	private static final String MY_STRING = 'MY_STRING';
	private static List<TriggerActionFlowBypass.Request> requests = new List<TriggerActionFlowBypass.Request>();
	private static TriggerActionFlowBypass.Request request = new TriggerActionFlowBypass.Request();
	private static Exception myException;

	@IsTest
	private static void bypassObjectShouldSucceedWithValidRequest() {
		request.Name = MY_STRING;
		request.bypassType = TriggerActionConstants.OBJECT_STRING;
		requests.add(request);

		TriggerActionFlowBypass.bypass(requests);

		System.Assert.isTrue(
			TriggerBase.isBypassed(MY_STRING),
			'The Object should be bypassed'
		);
	}

	@IsTest
	private static void bypassApexShouldSucceedWithValidRequest() {
		request.Name = MY_STRING;
		request.bypassType = TriggerActionConstants.APEX_STRING;
		requests.add(request);

		TriggerActionFlowBypass.bypass(requests);

		System.Assert.isTrue(
			MetadataTriggerHandler.isBypassed(MY_STRING),
			'The Apex should be bypassed'
		);
	}

	@IsTest
	private static void bypassFlowShouldSucceedWithValidRequest() {
		request.Name = MY_STRING;
		request.bypassType = TriggerActionConstants.FLOW_STRING;
		requests.add(request);

		TriggerActionFlowBypass.bypass(requests);

		System.Assert.isTrue(
			TriggerActionFlow.isBypassed(MY_STRING),
			'The Flow should be bypassed'
		);
	}

	@IsTest
	private static void bypassShouldFailWithInvalidType() {
		request.Name = MY_STRING;
		request.bypassType = MY_STRING;
		requests.add(request);

		try {
			TriggerActionFlowBypass.bypass(requests);
		} catch (Exception e) {
			myException = e;
		}

		System.Assert.areNotEqual(
			null,
			myException,
			'We should have an exception thrown in this scenario'
		);
		Assert.isInstanceOfType(
			myException,
			IllegalArgumentException.class,
			'The exception should be of the correct type'
		);
		System.Assert.areEqual(
			myException.getMessage(),
			TriggerActionConstants.INVALID_TYPE,
			'The exeption should contain the message we are looking for'
		);
	}
}