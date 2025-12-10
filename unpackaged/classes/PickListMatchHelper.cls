public class PickListMatchHelper {
    @InvocableMethod(label='Find Matching Picklist Value')
    public static List<PicklistMatchResult> findMatches(List<InputWrapper> inputList) {
        List<PicklistMatchResult> results = new List<PicklistMatchResult>();

        for (InputWrapper input : inputList) {
            String content = input.longText != null ? input.longText.toLowerCase() : '';
            String fieldApi = input.picklistFieldApi;
            String matchedValue = null;
            try {
                Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Opportunity.fields.getMap();

                if (fieldMap.containsKey(fieldApi)) {
                    Schema.DescribeFieldResult fieldDescribe = fieldMap.get(fieldApi).getDescribe();

                    if (fieldDescribe.getType() == Schema.DisplayType.Picklist) {
                        List<Schema.PicklistEntry> picklistValues = fieldDescribe.getPicklistValues();

                        for (Schema.PicklistEntry entry : picklistValues) {
                            String label = entry.getLabel().toLowerCase();
                            if (content.contains(label)) {
                                matchedValue = entry.getValue();
                                break;
                            }
                        }
                    }
                }
            } catch (Exception e) {System.debug('Error processing field: ' + fieldApi + ' - ' + e.getMessage());}
            results.add(new PicklistMatchResult(matchedValue));
        }
        return results;
    }

    public class InputWrapper {
        @InvocableVariable(required=true)
        public String longText;

        @InvocableVariable(required=true)
        public String picklistFieldApi;
    }

    public class PicklistMatchResult {
        @InvocableVariable
        public String matchedPicklist;

        public PicklistMatchResult(String value) {
            this.matchedPicklist = value;
        }
    }
}