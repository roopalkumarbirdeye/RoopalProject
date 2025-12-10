trigger SalesAIContent on SalesAIContent__c (before update) {
    Pattern p = Pattern.compile('(?i)FIELD_CUSTOM_VALIDATION_EXCEPTION:\\s*(.*?)\\s*You can look up');
    for (SalesAIContent__c saiRec : Trigger.new) {
        SalesAIContent__c oldRec = Trigger.oldMap.get(saiRec.Id);
        if (saiRec.Approval_Status_Failed__c != null && saiRec.Approval_Status_Failed__c != oldRec.Approval_Status_Failed__c && String.isNotBlank(saiRec.Approval_Status_Failed__c)){
            Matcher m = p.matcher(saiRec.Approval_Status_Failed__c);
            if (m.find()) {
                saiRec.Approval_Status_Failed__c = m.group(1).trim();
            }
        }
    }
}