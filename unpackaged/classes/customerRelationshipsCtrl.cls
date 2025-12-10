public class customerRelationshipsCtrl {
    @AuraEnabled(cacheable=true)
    public static list<Contact> fetchContactData(String accountId){
        list<Contact> lstCon = [SELECT Id, Name, Title, Email,Department__c,Role__c, Owner.Name, BE_Contact__c, BE_Contact__r.Name, Engagement__c FROM Contact WHERE AccountId =: accountId And Role__c != null ORDER by Role__c DESC NULLS LAST];
        return lstCon;
    }

    @AuraEnabled
    public static list<Contact> fetchContactData2(String accountId){
        list<Contact> lstCon = [SELECT Id, Name, Title, Email,Department__c,Role__c, Owner.Name, BE_Contact__c, BE_Contact__r.Name, Engagement__c FROM Contact WHERE AccountId =: accountId And Role__c != null ORDER by Role__c DESC NULLS LAST];
        return lstCon;
    }
    
    /*@AuraEnabled(cacheable=true)
    public static List<String> getRoleValue(){
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Contact.Role__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry f : ple){
            options.add(f.getValue());
        }
        System.debug('options : '+options);
        return options;
    }*/
    
}