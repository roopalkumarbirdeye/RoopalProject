@RestResource(urlMapping='/convertlead/*')
global with sharing class RestLeadConvert {            
    
    @HttpGet
    global static LeadConversionResponse doGet() {
        String ret = 'fail';
        LeadConversionResponse obj;
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try{
            String leadId = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);   
            //BIRDEYE-121764
            String EmailRec ='';
            String phoneRec ='';
            String mobilephoneRec ='';
            Id Contactdupid ;
            Id AccountdupId ;
            List<Lead > Leadduplist =New List<Lead>();
            Lead Lead =new lead();
            lead = [SELECT Id, FirstName, LastName,MobilePhone, Phone,Email,ConvertedAccountId,ConvertedContactId FROM Lead WHERE Id = :leadId];
            if (lead !=null ){
                EmailRec= lead.Email;
                phoneRec= lead.Phone;
                mobilephoneRec= lead.MobilePhone;
                Leadduplist =[Select id , FirstName, LastName,MobilePhone, Phone,Email,ConvertedAccountId,ConvertedContactId from Lead where IsConverted=true AND  Email =:EmailRec AND (Phone =:phoneRec OR MobilePhone=: mobilephoneRec ) order by createddate asc];
                if (Leadduplist !=null && Leadduplist.size()>0){
                    if(Leadduplist.size()==1 ){
                        for (Lead lerec :Leadduplist){
                            Contactdupid=lerec.ConvertedContactId;
                            AccountdupId =lerec.ConvertedAccountId;
                        }
                    }
                    else if (Leadduplist.size()>1){
                        //Throw Error 
                        throw new accountCodeException('Conversion fail due to more than 1 duplicate lead converted');
                    }
                    
                }
            }
            if ((Leadduplist !=null && Leadduplist.size()==1 ) || Leadduplist.size()==0 ){
                Database.LeadConvert lc = new Database.LeadConvert();
                lc.setLeadId(leadId);
                if(Leadduplist !=null && Leadduplist.size()==1 ){
                    lc.setAccountId(AccountdupId);
                    lc.setContactId(Contactdupid); 
                }
                LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
                lc.setConvertedStatus(convertStatus.MasterLabel);           
                Database.LeadConvertResult lcr ;
                lcr = Database.convertLead(lc);
                system.debug('*****lcr.isSuccess()'+lcr.isSuccess());            
                ret = 'ok';
                
                obj = new LeadConversionResponse();
                obj.status = 'Success';
                obj.errorMessage = null;
                Lead leadObj = [Select l.ConvertedOpportunityId, l.ConvertedContactId, l.ConvertedAccountId From Lead l WHERE Id=:leadId];
                //obj.convertedContactId = leadObj.ConvertedContactId;
                obj.convertedAccountId = leadObj.ConvertedAccountId;
                obj.convertedOpportunityId = leadObj.ConvertedOpportunityId;
            }
        }
        catch(accountCodeException ex){
            accountCodeException aa;
            system.debug('***NOT CONVERTED**');  
            System.debug('----> Exception: '+ex.getMessage() );  
            obj = new LeadConversionResponse();
            obj.status = 'failed';
            obj.errorMessage = ex.getMessage();
            //obj.convertedAccountId = obj.convertedOpportunityId = null;
        }
        return obj;
    }
    
    global class LeadConversionResponse{
        public String status{get;set;}
        public String errorMessage{get;set;}
        //public String convertedContactId{get;set;}
        public String convertedAccountId{get;set;}
        public String convertedOpportunityId{get;set;}
    }
    public class accountCodeException extends Exception {
    }
}