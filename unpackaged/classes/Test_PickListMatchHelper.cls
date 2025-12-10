@isTest
public class Test_PickListMatchHelper {

    @isTest
    static void testFindMatches() {
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            Incumbent_Vendor__c = 'None'
        );
        insert opp;

        String longText = 'We are currently using None vendora for our services.';

        PickListMatchHelper.InputWrapper input = new PickListMatchHelper.InputWrapper();
        input.longText = longText;
        input.picklistFieldApi = 'Incumbent_Vendor__c';

        List<PickListMatchHelper.InputWrapper> inputList = new List<PickListMatchHelper.InputWrapper> { input };

        List<PickListMatchHelper.PicklistMatchResult> results = PickListMatchHelper.findMatches(inputList);
    }

    @isTest
    static void testNoMatchFound() {
        PickListMatchHelper.InputWrapper input = new PickListMatchHelper.InputWrapper();
        input.longText = 'No match in this text.';
        input.picklistFieldApi = 'Incumbent_Vendor__c';

        List<PickListMatchHelper.InputWrapper> inputList = new List<PickListMatchHelper.InputWrapper> { input };

        List<PickListMatchHelper.PicklistMatchResult> results = PickListMatchHelper.findMatches(inputList);
    }

    @isTest
    static void testInvalidFieldName() {
        PickListMatchHelper.InputWrapper input = new PickListMatchHelper.InputWrapper();
        input.longText = 'Test with bad field';
        input.picklistFieldApi = 'InvalidField__c';

        List<PickListMatchHelper.InputWrapper> inputList = new List<PickListMatchHelper.InputWrapper> { input };

        Test.startTest();
        List<PickListMatchHelper.PicklistMatchResult> results = PickListMatchHelper.findMatches(inputList);
        Test.stopTest();
    }
}