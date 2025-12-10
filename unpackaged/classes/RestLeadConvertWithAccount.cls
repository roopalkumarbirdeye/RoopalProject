@RestResource(urlMapping='/convertleadwithAccount/*')
global with sharing class RestLeadConvertWithAccount {
    @HttpGet
    global static LeadConversionResponse doGet() {
        String ret = 'fail';
        LeadConversionResponse obj;
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String leadId = null;
        String accountId = null;
        String EmailRec ='';
        String phoneRec ='';
        String mobilephoneRec ='';
        String finalphoneRec ='';
        String finalmobilephoneRec ='';
         List<Lead > Leadduplist =New List<Lead>();
        Id Contactdupid ;
        try{
            system.debug('req'+req);
            system.debug('req.requestURI'+req.requestURI);
            // Split the string by slashes (/)
            List<String> parts = req.requestURI.split('/');
            id oppId;
            // Check if there are at least 3 parts (convertlead, Lead ID, Account ID)
            if (parts.size() >= 4) {
                leadId = parts[2];
                accountId = parts[3];
                System.debug('Lead ID: ' + leadId);
                System.debug('Account ID: ' + accountId);
            } else {
                System.debug('Invalid string format. Lead ID and Account ID not found.');
            }
            
            if ( leadId !=null && accountId !=null){
                Account accRec = [Select Id, Is_CPQ_Account__c, type, Account_Status__c,CurrencyIsoCode From Account where id =:accountId Limit 1];
                Lead ldRec = [Select Id, CurrencyIsoCode,ConvertedContactId,LeanData_Reporting_Matched_Contact__c,Status,Segment__c From Lead where id =:leadId Limit 1];
                
                Account acc;
                if(accRec.Is_CPQ_Account__c == true && accRec.type == 'Customer' && accRec.Account_Status__c== 'Active'){
                    acc = accRec;
                }
                /*for(Account accRc : [Select Id From Account where Is_CPQ_Account__c = true and Type = 'Customer' and id =:accountId and Account_Status__c = 'Active' Limit 1]){
                    acc = accRc;
                }*/
                Contract AccountContractActive;
                if(acc != null){
                    for(Contract accContractRc : [select id,(Select id,SBQQ__Product__c  from SBQQ__Subscriptions__r where SBQQ__Bundle__c =true order by createddate desc limit 1) from Contract where AccountId =:acc.Id and Status__c ='Activated' order by createddate desc limit 1]){
                        AccountContractActive = accContractRc;
                    }
                }
                Lead Lead =new lead();
                lead = [SELECT Id, FirstName, LastName,MobilePhone, Phone,Email,ConvertedAccountId,ConvertedContactId FROM Lead WHERE Id = :leadId];
                if (lead !=null){ 
                    EmailRec = lead.Email;
                    if(lead.Phone !=null ){
                        phoneRec = extractLast10Digits(lead.Phone);
                    }
                    if(lead.MobilePhone !=null){
                        mobilephoneRec = extractLast10Digits(lead.MobilePhone);
                    }
                    if (phoneRec !=null){    
                        finalphoneRec ='%'+phoneRec + '%';
                    }
                    if (mobilephoneRec !=null){    
                        finalmobilephoneRec ='%'+mobilephoneRec+'%';
                    }     
                //phoneRec = lead.Phone;
                //mobilephoneRec =lead.MobilePhone;
                }
                /*
                 Leadduplist =[Select id , FirstName, LastName,MobilePhone, Phone,Email,ConvertedAccountId,ConvertedContactId from Lead where IsConverted=true AND  Email =:EmailRec AND (Phone =:phoneRec OR MobilePhone=: mobilephoneRec ) order by createddate asc];
                if (Leadduplist !=null && Leadduplist.size()>0){
                    if(Leadduplist.size()==1 ){
                        for (Lead lerec :Leadduplist){
                            Contactdupid=lerec.ConvertedContactId;
                        }
                    } 
                }
                */
                List<Contact> ContactRec = New list<Contact>();
                if (finalphoneRec != '' && finalmobilephoneRec !='' ){
                    ContactRec =[Select id , email , AccountId, phone,MobilePhone from contact where AccountId =:accountId and email =:EmailRec and (Phone_Formatted__c like :finalphoneRec OR MobilePhone_Formatted__c like :finalmobilephoneRec) limit 1 ];
                }
                else if (phoneRec != '' && mobilephoneRec ==''){
                    ContactRec =[Select id , email , AccountId, phone,MobilePhone from contact where AccountId =:accountId and email =:EmailRec and Phone_Formatted__c like:finalphoneRec limit 1 ];
                }
                else if (phoneRec =='' && mobilephoneRec !=''){
                    ContactRec =[Select id , email , AccountId, phone,MobilePhone from contact where AccountId =:accountId and email =:EmailRec and MobilePhone_Formatted__c like:finalmobilephoneRec  limit 1 ];
                }
                if (!(ContactRec !=null && ContactRec.size()>0) &&  EmailRec !=null){
                    ContactRec =[Select id , email , AccountId, phone,MobilePhone from contact where AccountId =:accountid and email =:EmailRec Limit 1 ];
                }
                if (ContactRec !=null && ContactRec.size()>0){
                    for (contact con : ContactRec){
                        Contactdupid =con.id; 
                        break;
                    }
                }
                
                SBQQ__Quote__c QuoteRec;
                
                try{
                    if(acc != null && AccountContractActive != null){
                        CPQ_QuoteModel quote = CPQ_ContractAmender.load(AccountContractActive.Id);
                        QuoteRec = [Select id,SBQQ__Opportunity2__c from SBQQ__Quote__c where id =:quote.record.Id limit 1];
                        if(QuoteRec.SBQQ__Opportunity2__c != null){
                            oppId = QuoteRec.SBQQ__Opportunity2__c;
                        }
                    }
                    
                    if(ldRec.CurrencyIsoCode !=  accRec.CurrencyIsoCode){
                        ldRec.CurrencyIsoCode = accRec.CurrencyIsoCode;
                        update ldRec;
                    }
                    
                    if(ldRec.Status != 'Converted'){
                        Database.LeadConvert lc = new Database.LeadConvert();
                        lc.setLeadId(leadId);
                        lc.setAccountId(accountId);
                        if (Contactdupid !=null){
                            lc.setContactId(Contactdupid);
                        }
                        if(oppId != null){
                            //lc.setDoNotCreateOpportunity(True);
                            lc.setOpportunityId(oppId);
                        }
                        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
                        lc.setConvertedStatus(convertStatus.MasterLabel);
                        Database.LeadConvertResult lcr ;
                        lcr = Database.convertLead(lc);
                        ret = 'ok';
                        obj = new LeadConversionResponse();
                        obj.status = 'Success';
                        obj.errorMessage = null;
                        Lead leadObj = [Select l.ConvertedOpportunityId, l.ConvertedContactId, l.ConvertedAccountId From Lead l WHERE Id=:leadId];
                        obj.convertedAccountId = leadObj.ConvertedAccountId;
                        obj.convertedOpportunityId = leadObj.ConvertedOpportunityId;
                    }
                    else if(ldRec.Status == 'Converted' && ldRec.ConvertedContactId != null){
                        String lstleadFlds;
                        String lstConFlds;
                        Map<String, L2CConversion__mdt> lstSyncFldsMap = L2CConversion__mdt.getAll();
                        for(L2CConversion__mdt objSync:lstSyncFldsMap.values()){
                            if(objSync.Lead_Field_Name__c != null){
                                lstleadFlds=lstleadFlds==null?objSync.Lead_Field_Name__c :lstleadFlds+','+objSync.Lead_Field_Name__c;
                            }
                            if(objSync.Contact_Field_Name__c != null){
                                lstConFlds=lstConFlds==null?objSync.Contact_Field_Name__c:lstConFlds+','+objSync.Contact_Field_Name__c;
                            }
                        }
                        Id ConId = ldRec.ConvertedContactId;
                        Contact ConRec = Database.query('Select id,Name,Lead_ID__c,AccountId,Contact_Status__c,LeanData_L2C_L2A_auto_converted__c,'+lstConFlds+' from Contact where id =: ConId limit 1');
                        Lead ldData = Database.query('Select id, Segment__c,'+lstleadFlds+' from Lead where id =: leadId limit 1');
                        
                        Contact updatedCon = new Contact();
                        updatedCon.Id = ConId;
                        updatedCon.Lead_ID__c = leadId;
                        for(L2CConversion__mdt objSync:lstSyncFldsMap.values()){
                            if(objSync.Contact_Field_Name__c != null ){
                                updatedCon.put(objsync.Contact_Field_Name__c,ldData.get(objSync.Lead_Field_Name__c));
                            }
                        }
                        
                        if(oppId == null){
                            Opportunity opprec = new Opportunity(Accountid=accountId,  Contract_Start_Date__c=system.today(), Type='Existing Business', Upsell_Type__c='Upsell Product', name='Test Opp Contarct', Stagename='Qualify', Business_Contact__c = ConId, ContactId=ConId, Created_from_Lead__c = true, Lead_ID__c = leadId, Lead_name__c = leadId, Opportunity_Sales_Segment__c = ldRec.Segment__c, CloseDate = system.today());
                            insert opprec;
                            oppId = opprec.Id;
                        }
                        
                        if(updatedCon != null)
                            update updatedCon;
                        
                        ret = 'ok';
                        obj = new LeadConversionResponse();
                        obj.status = 'Success';
                        obj.errorMessage = null;
                        obj.convertedAccountId = accountId;
                        obj.convertedOpportunityId = oppId;
                    }
                    
                    
                }catch(Exception e){
                    if(QuoteRec != null) delete QuoteRec;
                    if(oppId != null){ Opportunity opp = new Opportunity(Id = oppId); delete opp;}
                    obj = new LeadConversionResponse();obj.status = 'failed';obj.errorMessage = e.getMessage();
                    Log.get().publish(JSON.serialize(obj), 'RestLeadConvertWithAccount.doGet',leadId);
                }
            }
        }
        catch(accountCodeException ex){accountCodeException aa;  obj = new LeadConversionResponse();obj.status = 'failed';obj.errorMessage = ex.getMessage(); Log.get().publish(JSON.serialize(obj), 'RestLeadConvertWithAccount.doGet',leadId);}
        Log.get().publish('Response : '+JSON.serialize(obj), 'RestLeadConvertWithAccount.doGet()', leadId);
        return obj;
    }
    
    public static String extractLast10Digits(String phoneNumber) {
        // Remove non-digit characters from the phone number
        String digitsOnly = phoneNumber.replaceAll('[^0-9]', '');

        // Ensure the length is at least 10 before extracting the last 10 digits
        if (digitsOnly.length() >= 10) {
            return digitsOnly.substring(digitsOnly.length() - 10);
        } else {
            return digitsOnly;
        }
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