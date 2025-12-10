global class Batch_CreateBusinessReviewCases implements Database.Batchable<sObject>, Database.Stateful{
    public String query {get;set;} 
    public string subquery{get;set;}
    public Date threeMonths;
    public Date dt90Days;
    public Date dt45Days;
    public QuaterLogic__c quaterlogic;
    global List<String> exception_List = new List<String>();
    
    global Batch_CreateBusinessReviewCases ()
    {
        initQueryCreate();        
    }
    public void initQueryCreate(){        
        threeMonths=Datetime.now().dategmt().addMonths(-3);
        dt90Days=Datetime.now().dategmt().addDays(-90);
        dt45Days=Datetime.now().dategmt().addDays(45);
        system.debug('threeMonths--->'+threeMonths );                  
        subquery='SELECT id,Case_Reason_dependent__c ,status,casenumber from Cases WHERE ';
        subquery= batchProcessUtil.initQuery(subquery,'BRCaseIN','SubQuery');
        query='SELECT id,Type, Next_Review_Case_Creation_Date__c,Original_Contract_Start_Date__c,Account_Status__c,CC_Rep__c,CC_Rep__r.IsActive,Onboard_Rep__c,Onboard_Rep__r.IsActive,createddate, Customer_Segment__c, ( '+subquery +' ) FROM ACCOUNT  WHERE ';
        query= batchProcessUtil.initQuery(query,'BRCase','Query');
        system.debug(json.serialize(query));
        system.debug('query inside initQueryCreate Final->'+json.serialize(query) );                  
        
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        System.debug('--scope--'+scope.size());
        List<Account> lstAccount = new List<Account>();
        list<Case> lstCase = new List<Case>();
        Map<String, QuaterLogic__c> mcs = QuaterLogic__c.getAll();
        System.debug('tets==='+mcs.get(String.valueOf(date.today().month())).Quarter__c);
        try{ 
            for(Account Obj :scope){
                if(Obj.Customer_Segment__c!='Small Business'){
                    Obj.Next_Review_Case_Creation_Date__c=Datetime.now().dategmt().addMonths(3);
                    Obj.Next_QBR_Date__c=Datetime.now().dategmt().addMonths(3);
                }
                Case tempCase= new Case();
                tempCase.priority='Medium';
                tempCase.Status='New';
                tempCase.origin='System generated';
                tempCase.Type='Support';
                tempCase.Case_Reason_dependent__c='Business review';
                
                tempCase.subject='Quarterly business review - '+mcs.get(String.valueOf(date.today().month())).Quarter__c+' '+date.today().year();

                //tempCase.subject='Setup Quarterly business review';
                tempCase.Description='Setup Quarterly business review';
                tempCase.accountId = Obj .Id;
                /*if(!Obj.cases.isempty()){
               
                   if(Obj.Onboard_Rep__c != null && Obj.Onboard_Rep__r.IsActive && !(Obj.Onboard_Rep__c == Label.Lead_Owner_Assignment)) 
                    {
                        tempCase.ownerId= Obj.Onboard_Rep__c;
                    }
           
                }
                else */
                
                if(Obj.CC_Rep__c != null && Obj.CC_Rep__r.IsActive && !(Obj.CC_Rep__c == Label.Lead_Owner_Assignment) )
                {
                    tempCase.ownerId= Obj.CC_Rep__c;
                }
                else if(Obj.CC_Rep__c == null || Obj.CC_Rep__r.IsActive == false  || Obj.CC_Rep__c == Label.Lead_Owner_Assignment)
                {   
                    if(Obj.Customer_Segment__c=='Mid Market'){
                        tempCase.ownerId=Label.Owner_Mid_Market_Review_Cases;
                    }
                    
                    if(Obj.Customer_Segment__c=='Commercial'){
                        tempCase.ownerId=Label.Owner_Commercial_Review_Cases;
                    }
                    
                    if(Obj.Customer_Segment__c=='Enterprise'){
                        tempCase.ownerId=Label.Owner_Enterprise_Review_Cases;
                    }
                    
                    if(Obj.Customer_Segment__c=='Channel'){
                        tempCase.ownerId=Label.Owner_Channel_Review_Cases;
                    }
                    //commented as part of https://birdeye.atlassian.net/browse/BIRDEYE-78564
                    //uncommented as part of BIRDEYE-109456
                    if(Obj.Customer_Segment__c=='Small Business'){
                        tempCase.origin='Web';
                        tempCase.Type='Support';
                        tempCase.Case_Reason_dependent__c='Business review';
                        tempCase.Modules__c='QBR - Yes';
                        tempCase.Sub_module__c=null;
                        tempCase.ownerId=Obj.CC_Rep__c == null ? Label.Marketing_User: Obj.CC_Rep__c;
                    }
                }
                tempCase.auto_assignment__c=true;
                
                lstCase.add(tempCase);
                
            }
            if(lstCase.size()>0){
                insert lstCase;
                update scope;
            }
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_CreateBusinessReviewCases.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateBusinessReviewCases-->', String.join(exception_List,'\n'));
    }
    
}