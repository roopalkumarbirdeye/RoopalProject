public class SelectProdCustomLookUpCtrl {
    public static void fetchLookUpValues(String searchKeyWord, String ObjectName) {
    }
    public static void justIncrement(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
    
  /* msai - 16Sept2025 - Peacock Deprecation 
   @AuraEnabled
    public static List < sObject > fetchLookUpValues(String searchKeyWord, String ObjectName) {
        system.debug('ObjectName-->' + objectName);
        String searchKey = searchKeyWord + '%';
        objectName = 'User';
        List < sObject > returnList = new List < sObject > ();
        
        // Create a Dynamic SOQL Query For Fetch Record List with LIMIT 5   
        String sQuery =  'select id, Name from ' +objectName + ' where Name LIKE: searchKey order by createdDate DESC limit 5';
        List < sObject > lstOfRecords = Database.query(sQuery);
        
        for (sObject obj: lstOfRecords) {
            returnList.add(obj);
        }
        return returnList;
            
    }
    */
}