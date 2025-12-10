public without sharing class FindOnGoogleController {
@AuraEnabled  
public static string getsearchText(Id leadId){    
    string searchText =''; 
    try{
        List<Lead> lstLead;
            if(Schema.sObjectType.Lead.isAccessible()){
                lstLead=[Select Id,Company,Zip_Code__c from Lead where id =:leadId]; 
            }
        else{
                    return searchText='Some Error Occurred';
            }
            if(lstLead[0].Zip_Code__c!='' && lstLead[0].Zip_Code__c!=null) 
            { 
                searchText=lstLead[0].Company+' '+lstLead[0].Zip_Code__c; 
            } 
            else 
            { 
                searchText=lstLead[0].Company; 
            } 
            
    } 
    catch(Exception ex) 
    { 
        searchText='Some Error Occurred';
    }
    
    return searchText;
}

    @AuraEnabled  
public static string getQueryString(Id oppId){    
    string queryStr=''; 
    
    try{
           List<Opportunity> oppList;
            if(Schema.sObjectType.Opportunity.isAccessible()){
                 oppList=[SELECT Lead_name__c,Account.name,lead_name__r.company,lead_name__r.zip_code__c from Opportunity where id =:oppId];
                }
            else{
                    return queryStr='Some Error Occurred';
            }
    
        System.debug('Opplist Lead Name'+oppList[0].Lead_name__c);
        if(oppList[0].Lead_name__c==null) 
        { 
        if(oppList[0].Account.Name!='' && oppList[0].Account.Name!=null ) 
        { 
            queryStr=oppList[0].Account.Name; 
        } 
        else 
        { 
            queryStr='No Lead/Account found linked to Opportunity.'; 
        } 
    } 
    else 
    { 
        if(oppList[0].Lead_name__r.Zip_Code__c!='' && oppList[0].Lead_name__r.Zip_Code__c!=null) 
        { 
            queryStr=oppList[0].Lead_name__r.Company+' '+oppList[0].Lead_name__r.Zip_Code__c; 
        } 
        else 
        { 
            queryStr=oppList[0].Lead_name__r.Company; 
        } 
    } 
} 
catch(Exception ex) 
{ 
    queryStr='Some Error Occurred';
}
    
    return queryStr;
}

}