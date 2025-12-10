global class Batch_leadTypeUpdate implements Database.Batchable<sObject>, Database.Stateful
{
    //BIRDEYE-105614 - Auto Downgrade of Leads not being worked - Logic Enhancement - Sushant
    
    //public Date thirtyDays;
    public static Date thirtyDaysFromToday = Datetime.now().dategmt().addDays(-30);
    public static Date sevenDaysFromToday = Datetime.now().dategmt().addDays(-7);
    public static Date fourtyFiveDaysFromToday = Datetime.now().dategmt().addDays(-45);
    public static Date ninetyDaysFromToday = Datetime.now().dategmt().addDays(-90);
    public static Id marketingUserId = System.Label.Marketing_User;
    public String oppType {get;set;}
    
    Integer batchSize = Integer.ValueOf(Label.Batch_Size_Lead_Type_Update);

    public String query; 
    public String taskSubQuery{get;set;}
    global List<String> exception_List = new List<String>();
    
    global Batch_leadTypeUpdate(String leadSegment)
    {
        if (leadSegment == 'Small Business')
        {
            oppType = leadSegment;
            initQueryCreate('Small Business');
        }

        if (leadSegment == 'Mid Market')
        {
            oppType = leadSegment;
            initQueryCreate('Mid Market');
        }

        //for Lead Segment - Commercial & Enterprise
        if (leadSegment == 'UpMarket')
        {
            oppType = leadSegment;
            initQueryCreate('UpMarket');
        }
          
    }
    
    public void initQueryCreate(String leadSegment)
    
    {        
        //thirtyDays=Datetime.now().dategmt().addDays(-30);
        taskSubQuery='(SELECT id,ActivityDate  from TASKS WHERE ';
        if (leadSegment == 'Small Business')
        {
            taskSubQuery=initQuery(taskSubQuery,'TaskSB','SubQuery')+')';
        }
        else if (leadSegment == 'Mid Market')
        {
            taskSubQuery=initQuery(taskSubQuery,'TaskMM','SubQuery')+')';   
        }

        else if (leadSegment == 'UpMarket')
        {
            taskSubQuery=initQuery(taskSubQuery,'TaskUM','SubQuery')+')'; 
        }
        
        system.debug('task subquery inside initQueryCreate for segment ' +leadSegment+ ' --> '+taskSubQuery );
        
        query='SELECT id,Name,OwnerId,owner.name,status,company,createddate,MQL_DateTime__c,Segment__c, '+taskSubQuery+' FROM LEAD WHERE ';
        
        if (leadSegment == 'Small Business')
        {
            query= initQuery(query,'LeadSB','Query');
        }
        else if (leadSegment == 'Mid Market')
        {
            query= initQuery(query,'LeadMM','Query');  
        }

        else if (leadSegment == 'UpMarket')
        {
            query= initQuery(query,'LeadUM','Query');
        } 
        
        system.debug('query inside initQueryCreate Final for segment ' +leadSegment+ ' -> '+query );
    }
    
    public String initQuery(String query,String objectType,String logic){
        
        List<Lead_Type_Update__c> lstAFConfig = new List<Lead_Type_Update__c>();
        if(Lead_Type_Update__c.getAll() != null){
            lstAFConfig = Lead_Type_Update__c.getAll().values();   
        }
        else 
            return '';        
        
        String filterLogic = '';
        Map<String, String> dataSet = new Map<String, String>();
        
        for(Lead_Type_Update__c  lrc : lstAFConfig){
            if(lrc.Name.startsWithIgnoreCase(objectType) && !lrc.Name.contains('FilterLogic')){            
                String fieldValueSet = '';
                if( String.isNotBlank(lrc.QueryText__c) ){
                    fieldValueSet = ' '+lrc.QueryText__c+' ';
                }else if(lrc.FieldType__c.equalsIgnoreCase('number') || lrc.FieldType__c.equalsIgnoreCase('boolean')){
                    fieldValueSet = ' '+lrc.FieldName__c+' '+ lrc.FieldOperator__c+' '+lrc.FieldValue__c+' ';
                }else {   
                    if(lrc.FieldOperator__c.equalsIgnoreCase('not like')){              
                        fieldValueSet = ' ( NOT '+lrc.FieldName__c+' like \''+lrc.FieldValue__c+'\' ) ';
                    }else {
                        fieldValueSet = ' '+lrc.FieldName__c+' '+ lrc.FieldOperator__c+' \''+lrc.FieldValue__c+'\' ';
                    }
                }
                system.debug(' field value set > '+fieldValueSet );
                dataSet.put(lrc.Name.toLowerCase(), fieldValueSet);    
            } 
            if(lrc.Name.equalsIgnoreCase(objectType+logic+'FilterLogic')){
                filterLogic = lrc.FilterLogic__c.toLowerCase();
            }              
        }
        system.debug('filterLogic '+filterLogic );
        system.debug(' dataSet '+dataSet);
        for(String fieldIndex : dataSet.keySet()){
            filterLogic = filterLogic.replace(fieldIndex, dataSet.get(fieldIndex));    
        }
        
        if(String.isNotBlank(filterLogic)){
            query +=filterLogic;  
        }
        System.debug(' Query -- '+query);
        
        return query;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator i.e. Start Method ->'+query );
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        
        system.debug('Inside the execute method');
        System.debug('--scope--'+scope.size());
        List<Lead> lstLead = new List<Lead>();
        try{ 
            for(sObject sObj :scope){
                Lead objLead=(Lead)sObj;
                if(objLead.TASKS.size()==0){
                    //objLead.Lead_Type__c='Expired';
                    objLead.Status = 'Downgrade';
                    //objLead.OwnerId = marketingUserId;
                    objLead.Downgrade_Other_Description__c = 'Downgraded by system due to inactivity';
                    objLead.Downgrade_Reason__c = 'System update';
                    //objLead.expired_date__c= datetime.now().date();
                    
                    lstLead.add(objLead);  
                }
            }
            if(lstLead.size()>0){
                update  lstLead;
            }
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_leadTypeUpdate.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
        system.debug('Inside the finish method of the batch job');
        
        if (oppType == 'Small Business')
        {
            system.debug('Inside the finish method calling the constructor of the batch class');
            Batch_leadTypeUpdate mmLeadDowngrade = new  Batch_leadTypeUpdate('Mid Market');
            Database.executeBatch(mmLeadDowngrade,batchSize);
        }
        
        else if (oppType == 'Mid Market')
        {
            system.debug('Inside the finish method calling the constructor of the batch class');
            Batch_leadTypeUpdate umLeadDowngrade = new  Batch_leadTypeUpdate('UpMarket');
            Database.executeBatch(umLeadDowngrade,batchSize);
        }
        
        // execute any post-processing operations
        if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_leadTypeUpdate', String.join(exception_List,'\n'));
    }
    
}