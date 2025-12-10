public with sharing class CustomLookupParentController {

    @AuraEnabled
    public static List<RecordsData> fetchRecords(String objectName, String filterField, String filter, String searchString, String value) {
        try {
            List<RecordsData> recordsDataList = new List<RecordsData>();System.debug('debug log for value '+value) ;
            String query = 'SELECT Id, ' + filterField + ' FROM '+objectName + ' WHERE ';
            if(String.isNotBlank(filter) && filter != '') { 
                if(objectName == 'Contact') {
                	query += 'AccountId =: filter AND ';
                    if(String.isNotBlank(value) && value != '') {
                        query += 'Id = \''+ value + '\' LIMIT 100';
                    } else {
                        query += 'Name LIKE ' + '\'' + String.escapeSingleQuotes(searchString.trim()) + '%\' LIMIT 100';
                    }
                }else {
                    
                    if(String.isNotBlank(value) && value != '') {
                   // } else {
                        query += 'Name LIKE ' + '\'' + String.escapeSingleQuotes(searchString.trim()) + '%\' LIMIT 100';
                    }else{
                        query += 'Id IN (SELECT AccountId FROM Contact WHERE Id =: filter) LIMIT 100';
                    }
                }
            }else {
                if(String.isNotBlank(value) && value != '') {
                    query += 'Id = \''+ value + '\' LIMIT 100';
                } else {
                    query += 'Name LIKE ' + '\'' + String.escapeSingleQuotes(searchString.trim()) + '%\' LIMIT 100';
                }
            }
            System.debug('debug log for query '+query) ;
            for(SObject s : Database.query(query)) {
                if(objectName == 'Contact') {
	            	recordsDataList.add( new RecordsData((String)s.get('Name'), (String)s.get('id'), (String)s.get('Email')) );
                }else {
                    recordsDataList.add( new RecordsData((String)s.get('Name'), (String)s.get('id')) );
                }
	        }
            return recordsDataList;
	    } catch (Exception err) {
	    	if ( String.isNotBlank( err.getMessage() ) && err.getMessage().contains( 'error:' ) ) {
                throw new AuraHandledException(err.getMessage().split('error:')[1].split(':')[0] + '.');
            } else {
                throw new AuraHandledException(err.getMessage());
            }
	    }
    }

    public class RecordsData {
        @AuraEnabled public String label;
        @AuraEnabled public String value;
        @AuraEnabled public String email;
        public RecordsData(String label, String value, String email) {
            this.label = label;
            this.value = value;
            this.email = email;
        }
        
        public RecordsData(String label, String value) {
            this.label = label;
            this.value = value;
           
        }
    }
}