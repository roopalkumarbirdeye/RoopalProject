public class UpdateLocationRevenueController {
    
    @AuraEnabled(cacheable=true)
    public static List<Account> displayAccounts(String accId){
        return [select Id,Name,Segment_Change_Justification__c from Account where Id=:accId];
    }
    @AuraEnabled
    public static void updateRecord(String accId, String SegmentChangeJustification){
        try{
            Account acc=[select Id,Name, Segment_Change_Justification__c from Account where Id=:accId];
            acc.Segment_Change_Justification__c=SegmentChangeJustification;
            update acc;
            Case caseRecord;
            if(caseRecord == null){
                caseRecord = new Case();
                caseRecord.Issue_Type__c = 'Account Management';
                caseRecord.Issue_Category__c = 'Change Segment/Industry';
                caseRecord.Requestor__c = UserInfo.getUserId();
                caseRecord.Subject = 'Segment Change Request';
                caseRecord.Status = 'New';
                caseRecord.Description = SegmentChangeJustification;
                caseRecord.AccountId = acc.Id;
                caseRecord.Assigned_Date__c = system.now();
                insert caseRecord;
            }
        }
        catch (Exception e) {
            System.debug('Error Msg -> '+e.getmessage());
            Log.get().publish(e, 'UpdateLocationRevenueController.updateRecord');
        }
    }
    
    @AuraEnabled
    public static void updateAccRecord(String accId, String OnboardStatus){
        try{
            Account accRec= new Account();
            accRec.Id = accId;
            accRec.Onboard_Status__c='In Progress';
            AccountTriggerHandler_New.hasSkiponOnboardStatuChange = true;
            update accRec;
        }catch (Exception e) {System.debug('Error Msg -> '+e.getmessage());Log.get().publish(e, 'UpdateLocationRevenueController.updateRecord');}
    }
}