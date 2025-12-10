public class TAF_Opportunity_AfterInsert implements TriggerAction.AfterInsert {
    
    public void AfterInsert(List<Opportunity> newList){
        System.debug('AfterInsert TAF_Opportunity_AfterInsert');
        List<Opportunity> oppFromLeadList = new List<Opportunity>();
        List<Lead> leadsToUpdate = new List<Lead>();
        List<Contact> contactsToUpdate = new List<Contact>();
        Map<id,Opportunity> mapOpp=new Map<id,Opportunity>();
        try{
            
            for(Opportunity newOpp: newList){
                if(newOpp.CRM_Detail__c!=null ||  newOpp.CRM_Tool_Other__c !=null /*|| newOpp.Total_Customers__c!=null */|| newOpp.Primary_Competitor__c != null){
                    mapOpp.put(newOpp.accountid,newOpp);
                }
                if(newOpp.StageName != null){
                String leadStage = (newOpp.StageName == 'Qualify' && newOpp.Qualify_Date_Time__c <> null) ? 'SAL' : OpportunityTriggerHandler_New.featchLeadStage(newOpp.StageName); 
                   if(newOpp.Lead_ID__c != null){
                      Lead leadObj = new Lead();
                      leadObj.Id = newOpp.Lead_ID__c;
                      leadObj.Lead_Life_Cycle__c = newOpp.StageName;
                      //leadObj.Opportunity_ACV__c = newOpp.Annual_Revenue__c;
                          /*if(!String.isBlank(leadStage)){
                              leadObj.Lead_Stage__c = leadStage;
                          }*/                    
                      leadsToUpdate.add(leadObj);
                   }
                    if( (newOpp.ContactId != null || newOpp.Business_Contact__c != null) && !String.isBlank(leadStage)){
                        Contact con = new Contact();
                        if(newOpp.ContactId != null){
                            con.Id = newOpp.ContactId;
                            con.Contact_Stage__c = leadStage;
                        }
                        else{
                            con.Id = newOpp.Business_Contact__c;
                        }
                        con.Contact_Status__c = 'Converted';
                        contactsToUpdate.add(con);
                    }
                }                
                
            }
            OpportunityTriggerHandler_New.restoreAccountApiOfOpportunity(newList); //BIRDEYE-118113                
            OpportunityTriggerHandler_New.updateAccountSDR(newList);
            
            OpportunityTriggerHandler_New.updateAccount4mOppoAfter(mapOpp, null);
            if(leadsToUpdate.size() > 0 || contactsToUpdate.size() > 0){
                OpportunityTriggerHandler_New.updateleadAfterInsert(leadsToUpdate, contactsToUpdate);
            } 
            OpportunityTriggerHandler_New.updateEngagementStatus(newList , null);
            OpportunityTriggerHandler_New.updatePaidPeriodDateOnAccount(newList , null);
            OpportunityTriggerHandler_New.updateBAAOnCompleteStatus(newList , null);
            OpportunityTriggerHandler_New.createQualificationForm(newList, null);
            OpportunityTriggerHandler_New.onNewBusinessOppUpdateAccCustomerType(newList, null);
        //    OpportunityTriggerHandler_New.createTechStacks(newList, null);
            //system.enqueuejob(new ChildLevelAccountBillingHelper(newList));
            OpportunityTriggerHandler_New.updateDownsellOppOwner(newList, null);
            //OpportunityTriggerHandler_New.createNewOpportunity(newList, null);
            OpportunityTriggerHandler_New.updateNextQtyPriceCpq(newList,null);
            OpportunityTriggerHandler_New.closeWonAutoRenewalOpp(newList, null);
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('TAF_Opportunity_AfterInsert\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }
}