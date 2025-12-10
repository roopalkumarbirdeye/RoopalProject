public class FindOnProspector {
@AuraEnabled  
public static Lead getLeadDetails(Id leadId){    
    List<Lead> lstLead=new List<Lead>();

    try{
            if(Schema.sObjectType.Lead.isAccessible()){
                lstLead=[Select Id,State,City,Industry__c,Status from Lead where id =:leadId]; 
            }
                    
    } 
    catch(Exception ex) 
    { 
    
    }
   return !lstLead.isempty()?lstLead[0]:null;
}
    @AuraEnabled  
    public static Account getAccountDetails(Id accId){    
        List<Account> lstAccount=new List<Account>();
        
        try{
            if(Schema.sObjectType.Account.isAccessible()){
                lstAccount=[Select Id,Account_Status__c,Industry,RecordType.Name,BillingCity,BillingState from Account where id =:accId]; 
            }
            
        } 
        catch(Exception ex) 
        { 
        }
       return !lstAccount.isempty()?lstAccount[0]:null;

    }
    
    @AuraEnabled  
    public static Opportunity getOppDetails(Id oppId){    
        List<Opportunity> lstOpp=new List<Opportunity>();
        
        try{
            if(Schema.sObjectType.Opportunity.isAccessible()){
                lstOpp=[SELECT Id,AccountId,Account.BillingState,StageName,Industry__c,Account.BillingCity from Opportunity where id =:oppId]; 
            }
            else{
                return null;
            }
            
        } 
        catch(Exception ex) 
        { 
        }
        
       return !lstOpp.isempty()?lstOpp[0]:null;
    }

}