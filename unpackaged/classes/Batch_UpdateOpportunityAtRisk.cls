/**********************************************************************
* Name                     : Batch_UpdateOpportunityName
* Description              : This class created to update Opportunity At Risk field based on Age Date on Opportunity @Userstory:BIRD-82648
* Author                   : yash.sharma@birdeye.com
* Modification Log:
*----------------------------------------------------------------------
* Developer                              Date          	Description
*----------------------------------------------------------------------
* yash.sharma@birdeye.com      			14-Oct-2024     Class Created BIRD-82648
***********************************************************************/
public class Batch_UpdateOpportunityAtRisk implements Database.Batchable<sObject>,Database.Stateful{
    
    string data;
    public List<String> exception_List = new List<String>();
    MAP<String, Integer> mapOfSegmentAndAge = new MAP<String, Integer>();
    
    public Batch_UpdateOpportunityAtRisk(){
        this.data = 'Sales Cycle';
        mapOfSegmentAndAge.put('Mid Market', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Mid Market').Value__c );
        mapOfSegmentAndAge.put('Commercial', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Commercial').Value__c);
        mapOfSegmentAndAge.put('Enterprise', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Enterprise').Value__c);
        mapOfSegmentAndAge.put('Channel', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Channel').Value__c);
    }
    
    public Batch_UpdateOpportunityAtRisk( String data){
        this.data = data;
        mapOfSegmentAndAge.put('Mid Market', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Mid Market').Value__c );
        mapOfSegmentAndAge.put('Commercial', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Commercial').Value__c);
        mapOfSegmentAndAge.put('Enterprise', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Enterprise').Value__c);
        mapOfSegmentAndAge.put('Channel', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Channel').Value__c);
    }
    
    public List<Opportunity> start(Database.BatchableContext BC){
        /*if(Test.isRunningTest()){
            return [SELECT Id, Name, Opportunity_at_Risk__c, Opportunity_at_Risk_Reason__c, AgeInDays FROM Opportunity where IsClosed = false And Opportunity_at_Risk__c = false And Type = 'New Business' and Upsell_Type__c ='New' and Opportunity_Sales_Segment__c != null];
        }else */
        if(data == 'Sales Cycle'){
            return [SELECT Id, Name, Opportunity_at_Risk__c,Opportunity_at_Risk_Reason__c, AgeInDays FROM Opportunity where IsClosed = false And Opportunity_at_Risk__c = false And Type = 'New Business' and Upsell_Type__c ='New' and Opportunity_Sales_Segment__c != null and ( (Opportunity_Sales_Segment__c = 'Mid Market' and AgeInDays >=:mapOfSegmentAndAge.get('Mid Market')) Or (Opportunity_Sales_Segment__c = 'Commercial' and AgeInDays >=:mapOfSegmentAndAge.get('Commercial') ) OR (Opportunity_Sales_Segment__c = 'Enterprise' and AgeInDays >=:mapOfSegmentAndAge.get('Enterprise')) Or (Opportunity_Sales_Segment__c = 'Channel'  and AgeInDays >=:mapOfSegmentAndAge.get('Channel')))];
        }else if(data == 'Average Stage'){
            return [SELECT Id, Name, Opportunity_at_Risk__c,Opportunity_at_Risk_Reason__c, Type, StageName, Opportunity_Sales_Segment__c,LastStageChangeInDays FROM Opportunity where IsClosed = false And Opportunity_at_Risk__c = false And Type != 'Renewal' and Opportunity_Sales_Segment__c != null and StageName != null and Type != null and LastStageChangeInDays != null and (StageName = 'Align' Or StageName = 'Acceptance' Or StageName = 'Negotiate' Or StageName = 'Finalize')];
        }else{
            return [SELECT Id, Opportunity_at_Risk__c, Opportunity_at_Risk_Reason__c, LastActivityDate, LastActivityInDays FROM Opportunity where IsClosed = false And Type != 'Renewal' and Opportunity_Sales_Segment__c != null and StageName != null and Type != null and LastActivityDate != null];
        }
    }
    
    public void execute(Database.BatchableContext BC, List<Opportunity> newOpps)
    {
        List<Opportunity> OppToUpdate = new List<Opportunity>();
        try
        {
            for(Opportunity oppLine:newOpps){
                
                If(data == 'Sales Cycle'){
                    oppLine.Opportunity_at_Risk__c = true;
                    oppLine.Opportunity_at_Risk_Reason__c = oppLine.Opportunity_at_Risk_Reason__c != '' ? oppLine.Opportunity_at_Risk_Reason__c+'; '+'Sales Cycle longer than average' : 'Sales Cycle longer than average';
                    OppToUpdate.add(oppLine);
                }else if(data == 'Average Stage'){
                    String mapKey =  oppLine.Type == 'New Business' ? 'NB '+oppLine.StageName+' '+oppLine.Opportunity_Sales_Segment__c : 'EB '+oppLine.StageName+' '+oppLine.Opportunity_Sales_Segment__c;
                    Integer daysBw = Forecasting__c.getInstance(mapKey) != null ? (Integer)Forecasting__c.getInstance(mapKey).Value__c : null;
                    If(oppLine.Type != null && oppLine.StageName != null && oppLine.Opportunity_Sales_Segment__c != null && daysBw != null && oppLine.LastStageChangeInDays > daysBw){
                        oppLine.Opportunity_at_Risk__c = true;
                        //oppLine.Opportunity_at_Risk_Reason__c = oppLine.Opportunity_at_Risk_Reason__c != '' ? oppLine.Opportunity_at_Risk_Reason__c+'; '+'Stage Duration is longer than average' : 'Stage Duration is longer than average';
                         
                    }else{
                        oppLine.Opportunity_at_Risk__c = false;
                    }
                    OppToUpdate.add(oppLine);
                }else If(data == 'days Before'){
                    date daysBefore = System.today().addDays(-10);
                    date lastActivityDate = oppLine.LastActivityDate;
                    if(oppLine.LastActivityDate <= daysBefore && !oppLine.Opportunity_at_Risk_Reason__c.contains('No activity in last 10 days.')){
                        oppLine.Opportunity_at_Risk__c = true;
                        //oppLine.Opportunity_at_Risk_Reason__c = oppLine.Opportunity_at_Risk_Reason__c != '' ? oppLine.Opportunity_at_Risk_Reason__c+'; '+'No activity in last 10 days.' : 'No activity in last 10 days.';
                    }else if(oppLine.LastActivityDate > daysBefore){
                        oppLine.Opportunity_at_Risk__c = false;
                    }
                    OppToUpdate.add(oppLine);
                }
            }
            if(OppToUpdate.size() > 0){
                OpportunityTriggerHandler_New.runBatchOpportunityAtRisk = true;
                List<Database.SaveResult> updateResults = Database.update(OppToUpdate, false);
                String errString = '';
                // Iterate through each returned result
                for (Database.SaveResult sr : updateResults) {
                    if (sr.isSuccess()) {// Operation was successful, so get the ID of the record that was processed
                    }else {
                        // Operation failed, so get all errors                
                        for(Database.Error err : sr.getErrors()) {
                            System.debug('sr.getId() : '+sr.getId());
                            errString+=sr.getId()+' '+err.getStatusCode()+' '+err.getMessage()+' '+err.getFields()+'\n'; Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'Fields that affected this error: ' + err.getFields()+ '\n', 'Batch_UpdateOpportunityAtRisk.execute', sr.getId());}
                    }
                }
            }
            //update OppToUpdate;
            Log.get().publish();
        }catch(exception ex){ exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().add(ex, 'Batch_UpdateOpportunityName.execute ');}
    }
    
    public void finish(Database.BatchableContext BC){
        if(data == 'Sales Cycle'){
            Batch_UpdateOpportunityAtRisk oppBatch = new Batch_UpdateOpportunityAtRisk('Average Stage');
            Database.executeBatch(oppBatch, 10);
        }
        if(data == 'Average Stage'){
            Batch_UpdateOpportunityAtRisk oppBatch = new Batch_UpdateOpportunityAtRisk('days Before');
            Database.executeBatch(oppBatch, 10);
        }
    }
}