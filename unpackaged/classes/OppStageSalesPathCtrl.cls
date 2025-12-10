/*
* @Created Date:- 30th APRIL 2019
* @Author : Naresh Kumar
* @Description : Class used for the lightning component
*              : Salesforce Lightning Component
* @Company : BirdEye
* @Name : OppStageSalesPathCtrl
*/
public class OppStageSalesPathCtrl {
    
    /*
    * @Created Date:- 1st May 2019
    * @Author : Naresh Kumar
    * @Description : This is method is used to get fieldset name
    *              : Salesforce Lightning Component
    * @Company : BirdEye
    * @Name : getFieldSetName
    */
    @AuraEnabled
    public static String getFieldSetName(String stageName, String recordId){
        
        System.debug(':: stageName :: '+stageName);
        System.debug(':: recordId :: '+recordId);
        String fieldSetName = '';
        String recordTypeName = '';
        boolean isChannelUpmarketExisting = false;
        List<Opportunity> opp = new List<Opportunity>();
        try{
            if(String.isNotEmpty(recordId)){
                opp = [SELECT RecordTypeId, Opportunity_Sales_Segment__c, Type,StageName,account.Actual_Locations__c from Opportunity where Id =: recordId];
                Id recTypeId =opp[0].RecordTypeId;
                List<String> stages = new List<String>{'Qualify', 'Discovery', 'Align', 'Acceptance', 'Negotiate'};
                //BIRD-142864
                if(opp[0].Type == 'Existing Business' && opp[0].Opportunity_Sales_Segment__c != 'Small Business' && opp[0].Opportunity_Sales_Segment__c!='Mid Market' && stages.contains(stageName)){
                    isChannelUpmarketExisting = true;
                }
                System.debug(':: recTypeId :: '+recTypeId);
                recordTypeName = Schema.SObjectType.Opportunity.getRecordTypeInfosById().get(recTypeId).getname();
                System.debug(':: recordTypeName :: '+recordTypeName);
                if(opp[0].Opportunity_Sales_Segment__c=='Mid Market' && opp[0].Type !='Renewal'){
                    recordTypeName='Direct - Small Business';
                }
            }
            
            
            if(String.isNotEmpty(stageName) && String.isNotEmpty(recordTypeName)){
                
                List<Opportunity_Sales_Path__c > listFielSet;
                if(isChannelUpmarketExisting){
                    listFielSet = [select Field_Set__c  from Opportunity_Sales_Path__c WHERE 
                                                                Stage__c =: stageName AND Upmarket_Channel_Existing_Business__c = true LIMIT 1];
                }
                else{
                    listFielSet = [select Field_Set__c  from Opportunity_Sales_Path__c WHERE 
                                                                Record_Type__c =: recordTypeName AND Stage__c =: stageName AND Upmarket_Channel_Existing_Business__c = false LIMIT 1];
                    
                }
                
                
                System.debug(':: listFielSet :: '+listFielSet);
                if(listFielSet != null && listFielSet.size() > 0)
                    fieldSetName = listFielSet[0].Field_Set__c;
            }
            
        }catch(exception e){
            System.debug(':: Exception :: '+e.getMessage());
            System.debug(':: Exception at line :: '+e.getLineNumber());
        }
        System.debug(':: fieldSetName :: '+fieldSetName);
        return fieldSetName;
    }
    /*
    * @Created Date:- 2nd May 2019
    * @Author : Naresh Kumar
    * @Description : This is method is used to get current Opportunity stage basis on Opportunity Id
    *              : Salesforce Lightning Component
    * @Company : BirdEye
    * @Name : getOppStage
    */
    @AuraEnabled
    public static SalesPathWraper getOppStage(String oppId){
        
        SalesPathWraper objWrap = new SalesPathWraper();
        String stageValue = '';
        try{
            if(String.isNotEmpty(oppId)){
                List<Opportunity> listOpp = [SELECT stageName,Payment_Status__c from Opportunity Where Id =: oppId];
                if(listOpp != null && listOpp.size() >0){
                    objWrap.stageValue = listOpp[0].stageName;
                    objWrap.opp = listOpp[0];
                }
            }
        }catch(exception e){
            System.debug(':: Exception :: '+e.getMessage());
            System.debug(':: Exception at line :: '+e.getLineNumber());
        }
        
        String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
        objWrap.profileName = profileName;
        objWrap.listStageValues = getStageFieldValues(oppId);
        
        System.debug(':: objWrap :: '+objWrap);
        return objWrap;
    }
    
    /*
    * @Created Date:- 2nd May 2019
    * @Author : Naresh Kumar
    * @Description : This is method is used to update Opportunity stage value
    *              : Salesforce Lightning Component
    * @Company : BirdEye
    * @Name : updateOppStageValue
    */
    @AuraEnabled
    public static boolean updateOppStageValue(String stageName, String oppId){
    
    boolean updated = true;
    
        try{
        
            Opportunity objOpp = new Opportunity(stageName = stageName, Id=oppId);
            update objOpp;
            
        }catch(exception e){
            System.debug(':: Exception :: '+e.getMessage());
            System.debug(':: Exception at line :: '+e.getLineNumber());
            updated = false;            
        }
        return updated;
    }
     /*
    * @Created Date:- 2nd March 2020
    * @Author : Naresh Kumar
    * @Description : This is method is used to get Picklist values
    *              : Salesforce Lightning Component
    * @Company : BirdEye
    * @Name : getPicklistFieldValues
    */
    @AuraEnabled
    public static List<String> getStageFieldValues(String OppId){
        
        List<String> picklistValues = new List<String>();
        
        try{
            
            Opportunity obj = [SELECT RecordTypeId,Opportunity_Sales_Segment__c,Type FROM Opportunity WHERE Id =: OppId]; 
            String opportunitySegment = Schema.SObjectType.Opportunity.getRecordTypeInfosById().get(obj.recordtypeid).getname();
            System.debug(':: opportunitySegment ::'+opportunitySegment);
            if(obj.Opportunity_Sales_Segment__c=='Mid Market' && obj.Type!='Renewal' ){
                    opportunitySegment='Direct - Small Business';
              }
            
            List<Opportunity_Sales_Path__c> listStageValues = [SELECT Stage__c FROM Opportunity_Sales_Path__c WHERE Record_Type__c =: opportunitySegment ORDER BY Order__c ASC];
            //List<OpportunityStageValues__c> listStageValues = OpportunityStageValues__c.getAll().values();
            System.debug(':: listStageValues :: '+listStageValues);
            for (Opportunity_Sales_Path__c stageVal : listStageValues) {                   
                picklistValues.add(stageVal.Stage__c); 
            }
            System.debug(':: picklistValues :: '+picklistValues);
        }catch(Exception ex){
            
        }
        
        return picklistValues;
    }
    
    public class SalesPathWraper{
        @AuraEnabled
        public List<String> listStageValues;
        @AuraEnabled
        public String stageValue;
        @AuraEnabled
        public String profileName;
        @AuraEnabled
        public Opportunity opp;
        
        public SalesPathWraper(){
            this.listStageValues = new List<String>();
            this.stageValue = '';
            this.profileName = '';
            this.opp = new Opportunity();
        }
    }
    
    @AuraEnabled
    public static OppReOpenWrapper getPreviousStageName(String oppId){
        String prevStage = '';
        String accId = '';
        OppReOpenWrapper wrapper = new OppReOpenWrapper();
        try{
            List<Account> parentAccount = new List<Account>();
            
            List<Opportunity> opp = new List<Opportunity>();
            opp = [Select Id, Name, AccountId, Type, StageName, CloseDate, Account.Segment__c,(SELECT Id, Field, CreatedDate, OldValue, NewValue FROM Histories where Field = 'StageName' order by createddate desc LIMIT 1) from Opportunity where Id=:oppId];
            if(opp[0].AccountId !=null){
                parentAccount = [Select Id, Name, BillingCountry, (Select Id, Name,StageName from Opportunities where Type = 'New Business' AND StageName='Closed Lost' order by createddate desc limit 1) from Account where Id =: opp[0].AccountId];
                    if(parentAccount[0].Opportunities.size() > 0 && parentAccount[0].Opportunities[0].Id == oppId){
                        if((Test.isRunningTest()) || (opp[0].Histories.size() > 0 && opp[0].Account.Segment__c !=null)){
                        //    Integer age = Date.valueOf(opp[0].Histories[0].CreatedDate).daysBetween(Date.valueOf(System.now()));
                        	Integer age = opp[0].CloseDate.daysBetween(Date.valueOf(System.now()));
                            if(age < 90){
                               if(!Test.isRunningTest()){
                                     prevStage =  (String)opp[0].Histories[0].OldValue;                                                       
                               }
                               wrapper.prevStage = prevStage;
                             	wrapper.userTimeZone = String.valueOf(UserInfo.getTimeZone());                                                
                            }
                		}
                        
                    }
            }
            
        }
        catch(exception e){
            Log.get().publish(e, 'OppStageSalesPathCtrl.getPreviousStageName');
        }        
        return wrapper;
    }
    
    
    //BIRD-13175
 /*   @AuraEnabled
    public static List<String> getAccountTechStackVendors(String accId){
        List<String> accountTechStacks = new List<String>();
        try{
            Account parentAcc = [Select Id, Name, (Select Id, Vendor__c from Tech_Stack__r) from Account where Id=: accId];
            if(parentAcc.Tech_Stack__r.size() > 0){
                for(Tech_Stack__c vendor : parentAcc.Tech_Stack__r){
                    if(vendor.Vendor__c != null){
                        accountTechStacks.add(vendor.Vendor__c);
                    }
                }
            }
        }
        catch(exception e){
            Log.get().publish(e, 'OppStageSalesPathCtrl.getAccountTechStackVendors');
        }
        return accountTechStacks;
    }   */
    
    public class OppReOpenWrapper{
        
        @AuraEnabled
        public String prevStage;
        @AuraEnabled
        public String userTimeZone;
        
        public OppReOpenWrapper(){
            this.prevStage = '';
            this.userTimeZone = '';
        }
    }

}