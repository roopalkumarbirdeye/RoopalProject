/**
 * @description       : Test class for TriggerActionFlowIsBypassed class.
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
@IsTest
private class TriggerActionFlowIsBypassedTest {
	private static final String MY_STRING = 'MY_STRING';
	private static List<TriggerActionFlowIsBypassed.Request> requests = new List<TriggerActionFlowIsBypassed.Request>();
	private static TriggerActionFlowIsBypassed.Request request = new TriggerActionFlowIsBypassed.Request();
	private static Exception myException;

	@IsTest
	private static void isBypassedObjectShouldSucceedWithValidRequest() {
		request.Name = MY_STRING;
		request.bypassType = TriggerActionConstants.OBJECT_STRING;
		requests.add(request);

		List<Boolean> isBypassed = TriggerActionFlowIsBypassed.isBypassed(requests);

		System.Assert.areEqual(
			1,
			isBypassed.size(),
			'We should only have one result for our request'
		);
		System.Assert.areEqual(
			TriggerBase.isBypassed(MY_STRING),
			isBypassed[0],
			'The result should contain the same result as the TriggerBase'
		);
	}

	@IsTest
	private static void isBypassedApexShouldSucceedWithValidRequest() {
		request.Name = MY_STRING;
		request.bypassType = TriggerActionConstants.APEX_STRING;
		requests.add(request);

		List<Boolean> isBypassed = TriggerActionFlowIsBypassed.isBypassed(requests);

		System.Assert.areEqual(
			1,
			isBypassed.size(),
			'We should only have one result for our request'
		);
		System.Assert.areEqual(
			MetadataTriggerHandler.isBypassed(MY_STRING),
			isBypassed[0],
			'The result should contain the same result as the MetadataTriggerHandler'
		);
	}

	@IsTest
	private static void isBypassedFlowShouldSucceedWithValidRequest() {
		request.Name = MY_STRING;
		request.bypassType = TriggerActionConstants.FLOW_STRING;
		requests.add(request);

		List<Boolean> isBypassed = TriggerActionFlowIsBypassed.isBypassed(requests);

		System.Assert.areEqual(
			1,
			isBypassed.size(),
			'We should only have one result for our request'
		);
		System.Assert.areEqual(
			TriggerActionFlow.isBypassed(MY_STRING),
			isBypassed[0],
			'The result should contain the same result as the TriggerActionFlow'
		);
	}

	@IsTest
	private static void isBypassedShouldFailWithInvalidType() {
		request.Name = MY_STRING;
		request.bypassType = MY_STRING;
		requests.add(request);

		try {
			List<Boolean> isBypassed = TriggerActionFlowIsBypassed.isBypassed(
				requests
			);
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