/**
 * @description       : Show error message class
 * @author            : Ravi and Yash
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
public inherited sharing class TriggerActionFlowAddError {
	@InvocableMethod(
		category='Trigger Action Flow'
		label='Add Error'
		description='Adds an error to an sObject'
	)
	public static void addError(List<Request> requests) {
		for (Request myRequest : requests) {
			if (!String.isBlank(myRequest.fieldName)) {
				myRequest.record.addError(myRequest.fieldName, myRequest.errorMessage);
			} else {
				myRequest.record.addError(myRequest.errorMessage);
			}
		}
	}

	public class Request {
		@InvocableVariable(
			label='Record'
			description='Record to add the error to'
			required=true
		)
		public SObject record;
		@InvocableVariable(
			label='Field Name'
			description='API name of corresponding field'
		)
		public String fieldName;
		@InvocableVariable(
			label='Error Message'
			description='Error Message'
			required=true
		)
		public String errorMessage;
	}
}