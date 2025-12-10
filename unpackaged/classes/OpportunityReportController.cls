public with sharing class OpportunityReportController {
    
    public String strStartDate{get;set;}
    public String strEndDate{get;set;}
    
    private Date startDate{get;set;}
    private Date endDate{get;set;}
    
    
    
    Date yearStartDate;
    Date yearEndDate; 
    
    public String getCSVHeader(){
    	return 'Touch Start Date,'+strStartDate+',Touch End Date,'+strEndDate+'\r\n\r\n'+'User,Lead Last Touched,Opps Last Touched,Unique Demos Completed\r\n';
    }
    
    private map<Id, User> mapUserById;
    public list<DataWrapper> lstDataWrapper{get;set;}
     
    public OpportunityReportController(){
        //init();
        mapUserById = new map<Id, User>( [SELECT Id, Name FROM User WHERE IsActive=true Order By Name ] );
        
        String sDate = ApexPages.currentPage().getParameters().get('startdate');
        String eDate = ApexPages.currentPage().getParameters().get('enddate');
        
        if( String.isNotBlank( sDate ) && String.isNotBlank( eDate ) ){
        	try{
        		strStartDate = sDate;
        		strEndDate = eDate;
	            getTouchedData();
	        }catch( Exception e){}
        }
    }
    
    public void getTouchedData(){
        if( validateDates() ){
            lstDataWrapper = new list<DataWrapper>();
            
            map<Id, Integer> mapLeadCountByOwnerId = getSObjectTouchCountByOwnerId( 'Lead' );
            map<Id, Integer> mapOpptyCountByOwnerId = getSObjectTouchCountByOwnerId( 'Opportunity' );
            map<Id, Integer> mapUDCCountByOwnerId = getUniqueDemosCompleted();
            
            for( User userObj : mapUserById.values() ){
                Integer leadTotal = mapLeadCountByOwnerId.get( userObj.Id ) != null ? mapLeadCountByOwnerId.get( userObj.Id ) : 0;
                Integer opptyTotal = mapOpptyCountByOwnerId.get( userObj.Id ) != null ? mapOpptyCountByOwnerId.get( userObj.Id ) : 0;
                Integer uniqueDemosCompleted = mapUDCCountByOwnerId.get( userObj.Id ) != null ? mapUDCCountByOwnerId.get( userObj.Id ) : 0;
                lstDataWrapper.add( new DataWrapper( userObj.Id, userObj.Name, leadTotal, opptyTotal, uniqueDemosCompleted) );
            }
        }
    }
    
    private map<Id, Integer> getUniqueDemosCompleted(){
    	map<Id, Integer> mapUDCCountByOwnerId = new map<Id, Integer>();
    	for( AggregateResult arrResult: [SELECT Count(Id) counter, OwnerId ownerId FROM Task 
    										WHERE CreatedDate>=:startDate AND CreatedDate<=:endDate AND
    										Sales_Event_Type__c='1st Demo Complete'
    										group by OwnerId ]){
    		Id ownerId = (Id) arrResult.get('ownerId');
            Integer counter = ( Integer ) arrResult.get('counter');
            mapUDCCountByOwnerId.put( ownerId, counter );
    	}
    	return mapUDCCountByOwnerId;
    }
    
    private map<Id, Integer> getSObjectTouchCountByOwnerId( String objectType ){
        
        set<Id> setSObjIds = new set<Id>();
        map<Id, Integer> mapSObjCountByOwnerId = new map<Id, Integer>();
        
        String SObjectQuery = 'SELECT count(Id) counter, OwnerId ownerId FROM '+objectType+' '+
	        					' WHERE ( LastModifiedDate>=:startDate AND LastModifiedDate<=:endDate ) '+
	        					' group by OwnerId ';
        
        for( AggregateResult sobj : Database.Query( SObjectQuery ) ){
            Id ownerId = (Id) sobj.get('ownerId');
            Integer counter = ( Integer ) sobj.get('counter');
            mapSObjCountByOwnerId.put( ownerId, counter );
        }
        
        String firstId = '';
        String lastId = '';
        
        list<SObject> firstRecord = new list<SObject>( Database.query( 'SELECT Id FROM '+objectType+' '+
	        											' WHERE ( LastModifiedDate>=:startDate AND LastModifiedDate<=:endDate ) '+
	        											' order by Id asc limit 1 ' ));
	    
	    list<SObject> lastRecord = new list<SObject>( Database.query( 'SELECT Id FROM '+objectType+' '+
	        											' WHERE ( LastModifiedDate>=:startDate AND LastModifiedDate<=:endDate ) '+
	        											' order by Id desc limit 1 ' ));
        
        if( !firstRecord.isEmpty() ){
        	firstId = (String)firstRecord.get(0).get('Id');
        }
        
        if( !lastRecord.isEmpty() ){
        	lastId = (String)lastRecord.get(0).get('Id');
        }
        
        String idOnlyQuery = 'SELECT Id FROM '+objectType+' '+
	        					' WHERE ( LastModifiedDate>=:startDate AND LastModifiedDate<=:endDate ) '+ 
	        					' AND Id>=\''+firstId+'\' AND Id<=\''+lastId+'\' ' ;
        
        list<SObject> lstObjects = new list<SObject>( Database.query( idOnlyQuery ) );
        //map<Id, SObject> mapSObjectByIds = new map<Id, SObject>(Database.query( idOnlyQuery ));
        
        //setSObjIds.addAll( mapSObjectByIds.keyset() );
        
        /*String SObjectQuery = 'SELECT Id, LastModifiedDate, OwnerId FROM '+objectType+' '+
	        					' WHERE ( LastModifiedDate>=:startDate AND LastModifiedDate<=:endDate ) ' ;
                                
        for( SObject sobj : Database.Query( SObjectQuery ) ){
            setSObjIds.add( (Id)sobj.get('Id') );
            Id ownerId = (Id) sobj.get('OwnerId');
            if( mapSObjCountByOwnerId.get( ownerId ) != null ){
                mapSObjCountByOwnerId.put(ownerId, mapSObjCountByOwnerId.get( ownerId ) + 1 );
            }else{
                mapSObjCountByOwnerId.put( ownerId, 1 );
            }
        }*/
        
        String activityQuery = 'SELECT Count(Id) counter, OwnerId ownerId FROM Task '+
                                'WHERE ActivityDate>=:startDate AND ActivityDate<=:endDate AND '+
                                ( objectType == 'Opportunity' ? ' WhatId NOT IN:lstObjects AND What.Type=\'Opportunity\' ' : ' WhoId NOT IN:lstObjects AND Who.Type=\'Lead\'' )+
                                ' AND Subject != \'Outreach\''+
                                'group by OwnerId ';
        map<Id, Integer> mapActivityCountByOwnerId = new map<Id, Integer>();
        for( AggregateResult sobj : Database.Query( activityQuery ) ){
            Id ownerId = (Id) sobj.get('OwnerId');
            if( mapActivityCountByOwnerId.get( ownerId ) != null ){
                mapActivityCountByOwnerId.put(ownerId, mapActivityCountByOwnerId.get( ownerId ) + 1 );
            }else{
                mapActivityCountByOwnerId.put( ownerId, 1 );
            }
        }
        
        map<Id, Integer> mapTotalCountByOwnerId = new map<Id, Integer>();
        for( Id userId : mapUserById.keyset() ){
            Integer total = 0;
            if( mapSObjCountByOwnerId.get( userId ) != null ) total += mapSObjCountByOwnerId.get( userId );
            if( mapActivityCountByOwnerId.get( userId ) != null ) total += mapActivityCountByOwnerId.get( userId );
            
            mapTotalCountByOwnerId.put( userId, total );
        }
        
        return mapTotalCountByOwnerId;
    }
    
    public PageReference exportAsCSV(){
    	if( !validateDates() ){
    		return null;
    	}
    	return new PageReference( '/apex/OpportunityReportExport?startdate'+strStartDate+'&enddate='+strEndDate );
    }
    
    private Boolean validateDates(){
        
        if( String.isBlank( strStartDate ) || String.isBlank( strEndDate ) ){
        	ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.Error, 'Start and End date are required.'));
            return false;
        }
        try{
            startDate = Date.parse( strStartDate );
            endDate = Date.parse( strEndDate ); 
        }catch( Exception e){
            ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.Error, 'Invalid date formate. Please enter date in mm/dd/yyyy format.'));
            return false;
        }
        if( startDate >= endDate ){
            ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.Error, 'Start date can not be greater than and equal to End date.'));
            return false;
        } 
        return true;
    }
    
    public class DataWrapper{
        public Id userId{get;set;}
        public String UserName{get;set;}
        
        public Integer leadCount{get;set;}
        public Integer opptyCount{get;set;}
        public Integer uniqueDemosCompleted{get;set;}
        
        public DataWrapper(){
            
        }
        
        public DataWrapper( Id userId, String username, Integer leadCount, Integer opptyCount, Integer uniqueDemosCompleted){
            this.userId = userId;
            this.username = username;
            this.leadCount = leadCount;
            this.opptyCount = opptyCount;
            this.uniqueDemosCompleted = uniqueDemosCompleted;
        }
    }
}