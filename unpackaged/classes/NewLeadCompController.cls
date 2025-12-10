public class NewLeadCompController {
    public static user curuser;
    public static List<lead> matchingLeads{get;set;}
    public static List<contact> matchingContacts{get;set;}
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('NewLeadCompController');
    
    public NewLeadCompController() {
        curuser = [Select id,name,userrole.name FROM User where ID =: Userinfo.getUserId()];
        matchingLeads = new List<lead>();
        matchingContacts = new List<Contact>();
    }
    
    @AuraEnabled
    public static List<Map<String,String>> getLeadChannels(String leadSource){
        List<Map<String,String>> selectOpt = new List<Map<String,String>>();
        selectOpt.add(new Map<String, String>{'value' => '', 'label' => '--None--'});
        if(leadSource == 'Web Lead') {
            selectOpt.add(new Map<String, String>{'value' => 'Customer Referrals', 'label' => 'Customer Referrals'});
            selectOpt.add(new Map<String, String>{'value' => 'Paid Field Marketing', 'label' => 'Paid Field Marketing'});
        }else {
            String labels = label.ChannelValues;
            labels = labels.trim();
            List<String> labelSet = labels.split(',');
            for( String eachLabel : labelSet ){
                selectOpt.add(new Map<String, String>{'value' => eachLabel, 'label' => eachLabel});
            } 
        }
        System.debug('selectOpt --> '+selectOpt);
        return selectOpt;        
    }
    
    /*@AuraEnabled
    public static String checkLoginUser() {
        System.debug( 'checkLoginUser --> ');
        curuser = [Select id,name,Profile.Name,userrole.name FROM User where ID =: Userinfo.getUserId()];
        //List<String> restrictedRoles = System.Label.RestrictedRoles.split(',');
        List<String> restrictedRoles = rolesUsed.get('NewLead-RestrictLeadCreation').split(',');
        Set<String> strRole = new Set<String>();
        for(String str : restrictedRoles) {
        	strRole.add(str.trim());
        }
        if(curuser.profile.name != 'System Administrator' && String.isNotBlank( curuser.userrole.name ) && !strRole.contains(curuser.userrole.name)) {
            throw new AuraHandledException(label.ManualLeadOnlyBySDR);
        }else {
            return 'success';
        }
        
        	/*if(( String.isNotBlank( curuser.userrole.name ) && 
                 !curuser.userrole.name.containsIgnoreCase( 'SDR' ) &&
                 !curuser.userrole.name.equalsIgnoreCase( 'Tradeshow Sales Manager' ) &&
                 !curuser.userrole.name.equalsIgnoreCase( 'Marketing Manager' ) && 
                 ( curuser.profile.name != 'System Administrator' ) ) ) { 
                     System.debug(' ManualLeadOnlyBySDR --> '+label.ManualLeadOnlyBySDR );
                throw new AuraHandledException(label.ManualLeadOnlyBySDR);  
            }else {
                return 'success';
           }*/
    //}
    
    Public class WrapResponse{
        @AuraEnabled Public String message;
        @AuraEnabled Public Boolean isSuccess;
        @AuraEnabled Public String recordId;
    }
    
    @AuraEnabled
    public static WrapResponse saveRecords(String leadSource, String leadObj, String channel, String bContName,String bEmail,String bName ){
        String recordId;
        Lead objLead;
        WrapResponse WrapResponseObj = new WrapResponse();
        try{
            System.debug( 'bContName --> '+bContName+' bEmail--> '+bEmail+'bName --> '+bName );
            String LeadCampaignKW;
            if( channel == 'Customer Referral' ){
                    if(  bContName !=null && bName !=null && bEmail !=null){
                    List<contact> tempList = ([SELECT Id  FROM contact  WHERE email = :bEmail And name =: bContName and account.name=:bName  limit 1]);
                    System.debug( 'tempList --> '+tempList );
                    if(tempList.size() > 0 && tempList !=null ){
                        LeadCampaignKW = bContName.deleteWhitespace()+'|'+bName.deleteWhitespace()+'|'+bEmail.deleteWhitespace();
                    }else{
                       WrapResponseObj.isSuccess = false;
                       WrapResponseObj.message = 'Business contact name,business name and business email does not match'; 
                       return WrapResponseObj;
                    }
                }    
            }
            
            
            /*
            curuser = [Select id,name,Profile.Name,userrole.name FROM User where ID =: Userinfo.getUserId()];
            if(( String.isNotBlank( curuser.userrole.name ) && !curuser.userrole.name.containsIgnoreCase( 'SDR' ) && ( curuser.profile.name != 'System Administrator' ))) { 
                WrapResponseObj.isSuccess = false;
                WrapResponseObj.message = label.ManualLeadOnlyBySDR; 
                return WrapResponseObj;
                
                //throw new AuraHandledException(label.ManualLeadOnlyBySDR);  
            }else
            {*/
            Set<id> contactIds = new Set<Id>();
            Set<id> leadIds = new Set<Id>();
            Boolean restrictRole=false;                
            objLead = (Lead)JSON.deserialize(leadObj, Lead.class);
                
            	/*
                List<RoleRestriction__c> roleRestriction = RoleRestriction__c.getall().values();
                Userrole userorle=[Select id,Name from userrole where id=:UserInfo.getUserRoleId()];
                            
                for(RoleRestriction__c rc:roleRestriction) {
                    if(userorle.Name!=null && userorle.Name.contains(rc.Name) && !userorle.Name.contains('Manager') ) {
                        if(userorle.Name.contains('Sales Rep')) {
                            restrictRole=false;
                            break;
                        }
                        /* else if(userorle.Name.contains('Tradeshow Sales Manager') || userorle.Name.contains('Marketing Manager')) {
                            restrictRole=true;
                            break;
                        } 
                        else {
                            restrictRole=true;
                            break;
                        }
                    }
                }
                
                if(restrictRole){
                    //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,'Lead creation is not allowed for AE/BDR User'));
                    //throw new AuraHandledException('Lead creation is not allowed for AE/BDR User');
                    throw new AuraHandledException('You are not allowed to create a lead manually');
                }else if(objLead.industry__c == 'Other') {
                    //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Industry should not be Other.'));
                    throw new AuraHandledException('Industry should not be Other.');
                }else {
                    //ApexPages.getmessages().clear();
                }
                */
            if(objLead.industry__c == 'Other'){
                //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Industry should not be Other.'));
                throw new AuraHandledException('Industry should not be Other.');
            }
            if(leadSource == 'Web Lead'){
                System.debug( 'In If --> ' );
                objLead.leadsource='Web Lead';
                objLead.Marketing_Channel__c = channel;     
                if(channel == 'Customer Referrals') {
                    objLead.Lead_Campaign__c = 'customer_referral';
                    objLead.Lead_Medium__c = 'salesforce';
                    objLead.Lead_Campaign_KW__c = objLead.firstname+objLead.LastName+ ' | ' + objLead.company +' | '+ objLead.Email;
                }
                if(channel == 'Paid Field Marketing') {
                    objLead.Lead_Campaign__c = 'tradeshow' ; // Campaign source
                    objLead.Lead_Medium__c  = 'EVENTS'; // Campaign medium
                    objLead.Lead_Sub_Campaign__c = objLead.TradeshowName__c; //Campaign Name    
                }
            }
                
            	/*
                   
                if(!restrictRole && leadSource<>null && objLead.industry__c<>'Other' && objLead.lastname<>null && objLead.company<>null) {
                    Boolean bypass=false;
                    
                    if((leadSource!='Inbound Call' && leadSource!='Customer Referral') && userorle.Name.contains('Small Business Sales Rep')) {
                        bypass=true;
                    }else if(leadSource!='Customer Referral' && userorle.Name.contains('Sales Rep') && leadSource!='Web Lead') {
                        bypass=true;
                    }else if(userorle.Name.contains('Tradeshow Sales Manager') || userorle.Name.contains('Marketing Manager')) {
                        bypass=true;
                    }
                    
                    if(bypass){
                        //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,'Lead creation is not allowed for AE/BDR User'));
                        //throw new AuraHandledException('Lead creation is not allowed for AE/BDR User');
                        throw new AuraHandledException('You are not allowed to create a lead manually');
                    }
                    //BIRDEYE-91611 -Convert Contact Name from Text to Lookup Field for Customer Referral leads
                    Boolean Lookupacc_conmismatch=false;
                    /*if(leadSource=='Customer Referral'){
                        if(  bookName !=null && CBusName !=null && CBusContactEmail !=null){
                        List<contact> tempList = ([SELECT Id  FROM contact  WHERE email = :CBusContactEmail And name =: bookName and account.name=:CBusName  limit 1]);
                        if(tempList.size() > 0 && tempList !=null )
                        {
                        objLead.Lead_Campaign_KW__c=bookName.deleteWhitespace()+'|'+CBusName.deleteWhitespace()+'|'+CBusContactEmail.deleteWhitespace();
                        }
                        else
                        {
                        Lookupacc_conmismatch =true;
                        
                        }
                        }
                        else{
                        Lookupacc_conmismatch =true;
                        }
                        }
                        if (Lookupacc_conmismatch){
                        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.Error,'Business contact name,business name and business email does not match'));
                        
                        }*/
                                            
                    //else{         
                    
            if(leadSource=='Inbound Call'){
                objLead.leadsource='Inbound Call';
                objLead.lead_campaign__c='';
                objLead.Lead_Sub_Campaign__c='';
                objLead.Lead_Campaign_KW__c='';
                objLead.Marketing_Channel__c = channel;     
            }
                    /*
                    else if(leadSource=='Trade Show') {
                        objLead.leadsource='Trade Show';
                        objLead.lead_campaign__c='Trade show';
                        //objLead.Lead_Sub_Campaign__c=objlead.TradeshowName__c;
                        // objLead.Lead_Campaign_KW__c='';
                    }
                    else if(leadSource=='Customer Referral') {
                        objLead.leadsource='Web Lead';
                        objLead.lead_campaign__c='customer_referral';
                        objLead.Lead_Sub_Campaign__c='Login';
                        //objLead.Lead_Campaign_KW__c=bookName.deleteWhitespace()+'|'+CBusName.deleteWhitespace()+'|'+CBusContactEmail.deleteWhitespace();
                    }*/
            else if(leadSource=='Live Chat') {
                objLead.leadsource='Live Chat';
                //objLead.lead_campaign__c=channel;
                objLead.Lead_Sub_Campaign__c='';
                objLead.Lead_Campaign_KW__c='';
                objLead.Marketing_Channel__c = channel;
            }else if(leadSource=='Web Lead') {
                objLead.leadsource='Web Lead';
                objLead.Marketing_Channel__c = channel;     
                if(channel == 'Customer Referrals') {
                    objLead.Lead_Campaign__c = 'customer_referral'; // Campaign source
                    objLead.Lead_Medium__c = 'salesforce'; // Campaign medium  
                    objLead.Lead_Campaign_KW__c = objLead.firstname+objLead.LastName+ ' | ' + objLead.company +' | '+ objLead.Email;
                }
                if(channel == 'Paid Field Marketing') {
                    objLead.Lead_Campaign__c = 'tradeshow' ; // Campaign source
                    objLead.Lead_Medium__c  = 'events'; // Campaign medium
                    objLead.Lead_Sub_Campaign__c = objLead.TradeshowName__c; //Campaign Name    
                }
            }else if(leadSource=='Self Generated') {
                objLead.leadsource='Outbound Lead';
                if(curuser.userrole.name.contains('SDR')) {
                    objLead.Lead_campaign__c='SDR_generated';
                }else if(curuser.userrole.name.contains('Sales')) {
                    objLead.Lead_campaign__c='AE_generated';
                }              
                objLead.Lead_Sub_Campaign__c='';
                objLead.Lead_Campaign_KW__c='';
            }else if(leadSource=='Inbound Email Response') {
                objLead.leadsource='Web Lead';
                objLead.lead_campaign__c=channel; 
            }
            system.debug(objLead);                                        
                    
            Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(new List<lead>{objLead});
            
            if(!results[0].getduplicateresults().isempty() && results[0].getduplicateresults()[0].getMatchResults()[0].size>0){      
                system.debug(results[0].getduplicateresults()[0].getMatchResults()[0].size);
                for(Datacloud.FindDuplicatesResult result : results){
                    for(Datacloud.DuplicateResult resultobj : result.duplicateresults){
                        for(Datacloud.MatchResult mresult : resultobj.getmatchresults()){
                            for(Datacloud.MatchRecord matchRecord : mresult.getMatchRecords()){
                                system.debug(mresult.getentitytype());
                                if(mresult.getentitytype()=='Lead'){
                                    leadIds.add(matchRecord.getrecord().id);
                                }
                                if(mresult.getentitytype()=='Contact'){
                                    contactIds.add(matchRecord.getrecord().id);
                                }
                                
                            }
                        }
                    }
                }                   
                if(leadIds.size()>0){
                    matchingLeads = [select id,industry__c,business_location__c,firstname,lastname,company,phone,mobilephone,email,status,owner.name from lead where id in : leadIds limit 5];
                } 
                if(contactIds.size()>0){
                    matchingContacts = [select id,firstname,lastname,Accountid,account.name,phone,mobilephone,email,owner.name from Contact where id in : contactIds limit 5];
                }   
            }else{
                insert objLead;
                recordId = objLead.Id;
                WrapResponseObj.isSuccess = true;
                WrapResponseObj.message = 'Lead Created Successfully'; 
                WrapResponseObj.recordId = recordId;
            }
        }catch(Exception e){
            //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,e.getMessage()));
            System.debug('debug log for catching '+e.getMessage()+'line'+e.getLineNumber());
            batchProcessUtil.sendErrorNotificationEmail ('Newleadcontroller\n',e.getMessage()+'\n'+e.getStackTraceString()+'\n'+e.getLineNumber());
            Log.get().publish(e, 'NewLeadCompController.saveRecords'); 
            WrapResponseObj.isSuccess = false;
            WrapResponseObj.message = 'Business contact name,business name and business email does not match'; 
            //throw new AuraHandledException(e.getMessage());
        }
        return WrapResponseObj;
    }
    
    @AuraEnabled
    public static List<ListView> getListViews() {
        List<ListView> listviews = [SELECT Id, Name FROM ListView WHERE SobjectType = 'Lead' and Name='Recently Viewed Leads'];
        return listviews;
    }
}