public without sharing class LeadColorClass {
    @AuraEnabled
    public static String getLeadRecord(String leadId){
        String leadColorEnabled = '';
        try{
 		List<PermissionSetAssignment> perAssignments = [SELECT AssigneeId, PermissionSet.Name FROM PermissionSetAssignment WHERE PermissionSet.Name = 'LeadScoreWeightings' AND AssigneeId=:UserInfo.getUserId()];
            if(!perAssignments.isEmpty()){
            LIST<Lead> leadRec =  new LIST<Lead>([SELECT ID,Lead_Color_Data__c FROM LEAD where Id=:leadId]);
            leadColorEnabled = JSON.serialize(leadRec);
            }
           
        }catch(Exception e){ batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > LeadTriggerhandler.callLeadColoring\n',+e.getLineNumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString()); 
        Log.get().publish(e, 'LeadColorClass.getLeadRecord');}
       return leadColorEnabled;
    }

}