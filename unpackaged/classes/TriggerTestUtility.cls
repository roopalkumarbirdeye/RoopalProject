/**
 * @description       : Test utility class for generate dummy Id on Sobject.
 * @group             : BizApps
 * @last modified on  : 02-17-2023
 * @last modified by  : Ravi
**/
@IsTest
public class TriggerTestUtility {
	static Integer myNumber = 1;

	public static Id getFakeId(Schema.SObjectType sObjectType) {
		String result = String.valueOf(myNumber++);
		return (Id) (sObjectType.getDescribe().getKeyPrefix() +
		'0'.repeat(12 - result.length()) +
		result);
	}
}