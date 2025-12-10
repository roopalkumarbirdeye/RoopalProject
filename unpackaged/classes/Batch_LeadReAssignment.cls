/*
    Name:Om Shankar
    Modified Date:31-05-2021
    Userstory:BIRDEYE-85207
    Change:line # 99 value has been modified to 6 from 24
    Description: Now lead will be reassigned after 6 business  hours instead of 24 hours
    Modified by Om shankar as part of BIRDEYE-89757 on 23/09/21
     Modified by Om shankar as part of BIRDEYE-92316 on 03/12/21
    */
global class Batch_LeadReAssignment implements Database.Batchable<sObject>, Database.Stateful {
    
    public String query{get;set;}
    public date dt;
    public datetime dTime{get;set;}
    public User birdeyeAdminUser;
    
    global List<String> exception_List = new List<String>();
    public Integer chunkSize = 200;
    
    public String batchMode = 'smb';
    
    public Batch_LeadReAssignment(String batchMode){
        this.batchMode = batchMode; 
        initQuery();
    }
    
    public Batch_LeadReAssignment(){
        initQuery();
    }
    
    public void initQuery(){
        dt = date.today();
        dTime=datetime.now().addhours(-2);
        this.query = ' SELECT ID,Assigned_Date_Time__c,auto_assignment__c,ownerid, LT_Lead_URL__c,Lead_URL__c FROM Lead WHERE Assigned_Date_Time__c != null AND  Assigned_Date_Time__c <=:dTime  ';
        List<Lead_Reassignment_Config__c> LeadReassignmentConfig = new List<Lead_Reassignment_Config__c>();
        if(Lead_Reassignment_Config__c.getAll() != null){
            LeadReassignmentConfig = Lead_Reassignment_Config__c.getAll().values();   
        }        
        
        String filterLogic = '';
        Map<String, String> dataSet = new Map<String, String>();
        for(Lead_Reassignment_Config__c lrc : LeadReassignmentConfig){
            if(lrc.Name.startsWithIgnoreCase(batchMode) && !lrc.Name.equalsIgnoreCase(batchMode+'FilterLogic')){            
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
                dataSet.put(lrc.Name.toLowerCase(), fieldValueSet);    
            } 
            if(lrc.Name.equalsIgnoreCase(batchMode+'FilterLogic') && lrc.ConfigType__c.equalsIgnoreCase(batchMode)){
                filterLogic = lrc.FilterLogic__c.toLowerCase();
            }              
        }
        system.debug('filterLogic '+filterLogic );
        system.debug(' dataSet '+dataSet);
        for(String fieldIndex : dataSet.keySet()){
            filterLogic = filterLogic.replace(fieldIndex, dataSet.get(fieldIndex));    
        }
        
        if(String.isNotBlank(filterLogic)){
            this.query += ' AND '+filterLogic;  
        }
        System.debug(' Query -- '+this.query);
        
        //birdeyeAdminUser = [SELECT ID FROM User WHERE Name='BirdEye Inc.' limit 1];
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator( query ); 
    }
   
    global void execute(Database.BatchableContext BC, List<Lead> scope) {
        if(chunkSize == null){
            chunkSize = scope.size();
        }
    
        List<Lead> lstLeadtoUpdate = new List<Lead>();
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true; 
        // Get the default business hours
        BusinessHours bh = [SELECT Id FROM BusinessHours WHERE name=:'Sales'];
        datetime dtnow = datetime.now();
                  
        for( Lead ld : scope ){ 
            if(!((ld.LT_Lead_URL__c!=null && ld.LT_Lead_URL__c.containsIgnoreCase('/cal')) || (ld.Lead_URL__c!=null &&  ld.Lead_URL__c.containsIgnoreCase('/cal')))){

                datetime aDT = ld.Assigned_Date_Time__c;
                Date gmtDate = aDT.dateGmt();
                Time gmtTime = aDT.timeGmt();
                DateTime gmtDTime = DateTime.newInstanceGmt(gmtDate, gmtTime);    
                system.debug(gmtDTime +'``'+ dtnow );
                Double milliseconds = BusinessHours.diff(bh.id,gmtDTime, dtnow );                 
                decimal Diff = (Decimal.valueOf(milliseconds)).Divide((60*60*1000), 2);
                system.debug(Diff);
                if(Diff>=1)
                {
                    ld.auto_assignment__c = false;
                    ld.Owner_Change_Email_Sent__c = false;
                    ld.ownerid=label.Super_Admin_User_Id;
                    ld.setOptions(dmo);
                    lstLeadtoUpdate.add(ld);
                }
            }
        }
        
        try {
            if(!lstLeadtoUpdate.isempty())
            {
            Database.SaveResult[] SaveResultList = Database.update(lstLeadtoUpdate,false);  
            
            for(integer i=0; i<lstLeadtoUpdate.size();i++){
                String msg='';
                If(!SaveResultList[i].isSuccess()){
                        msg += lstLeadtoUpdate.get(i).id + '\n'+'Error: "';        
                        for(Database.Error err: SaveResultList[i].getErrors()){  
                             msg += err.getmessage()+'"\n\n';
                        } 
                }
                if(msg!=''){
                    exception_List.add(msg);
                    Log.get().add(msg, 'Batch_LeadReAssignment.execute', lstLeadtoUpdate.get(i).id);
                }
            }  
         } 
            Log.get().publish(); 
        } catch(Exception e) {
            System.debug(e);
            Log.get().publish(e, 'Batch_LeadReAssignment.execute');
        }
    }   
    
    global void finish(Database.BatchableContext BC) {    
        // execute any post-processing operations
        batchProcessUtil.sendErrorNotificationEmail ('LeadReAssignment Batch', String.join(exception_List,'\n'));
        exception_List.clear();
        if(batchMode == 'smb'){
            Database.executeBatch(new Batch_LeadReAssignment('ent'), chunkSize);            
        }else{
            System.debug('No need to chain another batch job ');
        }
        
    }
}