trigger CaseCommentTrigger on CaseComment (After insert) {
  //  if(trigger.isAfter){
      //  CaseCommentTriggerHandler.updateCaseLastModifiedDateTime(trigger.new);
    //}
      if(sObject_Trigger_Setting__mdt.getInstance('CaseComment') != null && sObject_Trigger_Setting__mdt.getInstance('CaseComment')?.Has_Run_Trigger_Frame_Work__c){
        //CaseCommentTriggerHandler Class as Helper Class
        //Search TAF_CaseComment_AfterInsert Class for before and After Method Called from Trigger
        new MetadataTriggerHandler().run();
        Log.get().publish();
    }
}