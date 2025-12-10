public class Newleadcontroller {
    
    public string leadType{get;set;}
    public string leadCampaign{get;set;}
    
    public Lead objLead{get;set;}
    public List<lead> matchingLeads{get;set;}
    public List<contact> matchingContacts{get;set;}
    public String CBusName{get;set;}
    public string bookName{get;set;}
    public string bookId{get;set;}
    public string accountid{get;set;}
    public String CBusContactEmail{get;set;}
    public String uiTheme{get;set;}
    public user curuser;
    
    
    public Newleadcontroller(ApexPages.StandardController controller) {
        
        uiTheme = UserInfo.getUiThemeDisplayed();
        
        if (!Test.isRunningTest())
        {
            controller.addFields(new List<String>{'company','lastname','firstname','email','phone','leadsource'});
        }
        objLead= (lead)controller.getrecord();
        //objLead.Status='New';
        matchingLeads = new List<lead>();
        matchingContacts = new List<Contact>();
        curuser=[select userrole.name from user where id =: userinfo.getuserid()];
        
    }
    
    public List<selectOption> getleadsources()
    {
        List<SelectOption> options = new List<SelectOption>(); 
        options.add(new SelectOption('Inbound Call','Inbound Call')); 
        options.add(new SelectOption('Customer Referral','Customer Referral'));
        options.add(new SelectOption('Live Chat','Live Chat')); 
        options.add(new SelectOption('Self Generated','Self Generated'));
        options.add(new SelectOption('Inbound Email Response','Inbound Email Response'));
        options.add(new SelectOption('Trade Show','Trade Show'));
        return options;
        
    }
    
    public List<selectOption> getleadcampaigns()
    {
        List<SelectOption> options = new List<SelectOption>();        
        options.add(new SelectOption('','--None--'));
        
        if(LeadType=='Live Chat')
        {
            options.add(new SelectOption('bing','bing')); 
            options.add(new SelectOption('SEM','SEM'));
            options.add(new SelectOption('SEO','SEO'));
            options.add(new SelectOption('facebook','facebook')); 
            options.add(new SelectOption('twitter','twitter'));
            options.add(new SelectOption('LinkedIn','LinkedIn'));
            options.add(new SelectOption('Youtube','Youtube'));
            options.add(new SelectOption('Instagram','Instagram'));
            options.add(new SelectOption('Direct','Direct'));
            options.add(new SelectOption('web_referral','web_referral'));
            options.add(new SelectOption('customer_referral','customer_referral'));        
        }
        
        if(LeadType=='Inbound Email Response' || LeadType=='Live Chat')
        {
            options.add(new SelectOption('nurture_email','nurture_email')); 
            options.add(new SelectOption('product_email','product_email'));
            options.add(new SelectOption('marketing_email','marketing_email')); 
            if(LeadType=='Inbound Email Response')
            {
                options.add(new SelectOption('bdlead','bdlead'));
            }
        }
        
        
        return options;
        
    }
    
    public void doSave()
    {
        try
        {
            Set<id> contactIds = new Set<Id>();
            Set<id> leadIds = new Set<Id>();
            
            Boolean restrictRole=false;
            List<RoleRestriction__c> roleRestriction = RoleRestriction__c.getall().values();
            Userrole userorle=[Select id,Name from userrole where id=:UserInfo.getUserRoleId()];
            
            
            for(RoleRestriction__c rc:roleRestriction){
                if(userorle.Name!=null && userorle.Name.contains(rc.Name) && !userorle.Name.contains('Manager') ){
                    if(userorle.Name.contains('Sales Rep')){
                        restrictRole=false;
                        break;
                    }
                    else{
                        restrictRole=true;
                        break;
                    }
                    
                }
            }
            
            if(restrictRole){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,'Lead creation is not allowed for AE/BDR User'));
                
            }
            
            else if(objLead.industry__c=='Other'){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Industry should not be Other.'));
            }
            else
                ApexPages.getmessages().clear();
            
            
            
            if(!restrictRole && leadtype<>null && objLead.industry__c<>'Other' && objLead.lastname<>null && objLead.company<>null)
                
            {
                
                Boolean bypass=false;
                
                if((leadType!='Inbound Call' && leadType!='Customer Referral') && userorle.Name.contains('Small Business Sales Rep')){
                    bypass=true;
                }
                
                else if(leadType!='Customer Referral' && userorle.Name.contains('Sales Rep')){
                    bypass=true;
                }
                
                if(bypass){
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,'Lead creation is not allowed for AE/BDR User'));
                }
                //BIRDEYE-91611 -Convert Contact Name from Text to Lookup Field for Customer Referral leads
                Boolean Lookupacc_conmismatch=false;
                if(leadType=='Customer Referral'){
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
                           
                }
                //end 
                
                else{         
                    
                    if(leadType=='Inbound Call')
                    {
                        objLead.leadsource='Inbound Call';
                        objLead.lead_campaign__c='';
                        objLead.Lead_Sub_Campaign__c='';
                        objLead.Lead_Campaign_KW__c='';
                        
                    }
                    else if(leadType=='Trade Show')
                    {
                        objLead.leadsource='Trade Show';
                        objLead.lead_campaign__c='Trade show';
                        //objLead.Lead_Sub_Campaign__c=objlead.TradeshowName__c;
                        // objLead.Lead_Campaign_KW__c='';
                        
                    }
                    
                    else if(leadType=='Customer Referral')
                    {
                        
                        objLead.leadsource='Web Lead';
                        objLead.lead_campaign__c='customer_referral';
                        objLead.Lead_Sub_Campaign__c='Login';
                        
                                objLead.Lead_Campaign_KW__c=bookName.deleteWhitespace()+'|'+CBusName.deleteWhitespace()+'|'+CBusContactEmail.deleteWhitespace();
                       
                    }
                    else if(leadType=='Live Chat')
                    {
                        objLead.leadsource='Live Chat';
                        objLead.lead_campaign__c=leadCampaign;
                        objLead.Lead_Sub_Campaign__c='';
                        objLead.Lead_Campaign_KW__c='';
                        
                        
                    }
                    else if(leadType=='Self Generated')
                    {
                        objLead.leadsource='Outbound Lead';
                        if(curuser.userrole.name.contains('SDR'))
                        {
                            objLead.Lead_campaign__c='SDR_generated';
                        }
                        else if(curuser.userrole.name.contains('Sales'))
                        {
                            objLead.Lead_campaign__c='AE_generated';
                        }              
                        objLead.Lead_Sub_Campaign__c='';
                        objLead.Lead_Campaign_KW__c='';
                        
                    }
                    else if(leadType=='Inbound Email Response')
                    {
                        objLead.leadsource='Web Lead';
                        objLead.lead_campaign__c=leadCampaign; 
                    }
                    
                    system.debug(objLead);
                    
                    //insert objLead;
                    //Return(new pagereference('/'+objLead.id+'/e'));
                    
                    Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(new List<lead>{objLead});
                    
                    if(!results[0].getduplicateresults().isempty() && results[0].getduplicateresults()[0].getMatchResults()[0].size>0)
                    {      
                        system.debug(results[0].getduplicateresults()[0].getMatchResults()[0].size);
                        
                        for(Datacloud.FindDuplicatesResult result : results)
                        {
                            for(Datacloud.DuplicateResult resultobj : result.duplicateresults)
                            {
                                
                                for(Datacloud.MatchResult mresult : resultobj.getmatchresults())
                                {
                                    
                                    for(Datacloud.MatchRecord matchRecord : mresult.getMatchRecords())
                                    {
                                        system.debug(mresult.getentitytype());
                                        
                                        if(mresult.getentitytype()=='Lead')
                                        {
                                            leadIds.add(matchRecord.getrecord().id);
                                        }
                                        if(mresult.getentitytype()=='Contact')
                                        {
                                            contactIds.add(matchRecord.getrecord().id);
                                        }
                                        
                                    }
                                }
                            }
                            
                        }                   
                        if(leadIds.size()>0)
                        {
                            matchingLeads = [select id,industry__c,business_location__c,firstname,lastname,company,phone,mobilephone,email,status,owner.name from lead where id in : leadIds limit 5];
                        } 
                        if(contactIds.size()>0)
                        {
                            matchingContacts = [select id,firstname,lastname,Accountid,account.name,phone,mobilephone,email,owner.name from Contact where id in : contactIds limit 5];
                        }   
                    }  
                    else
                    {
                        upsert objLead;
                    } 
                } 
                
            }
            
        }
        catch(Exception e)
        {
            //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Some error occured, please contact your system administrator.'));
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,e.getMessage()));
            batchProcessUtil.sendErrorNotificationEmail ('Newleadcontroller\n',e.getMessage()+'\n'+e.getStackTraceString()+'\n'+e.getLineNumber());
            Log.get().publish(e, 'Newleadcontroller.doSave'); 
        }
        
    }   
    
    
    
    public void onChangeType()
    {
        matchingleads.clear();
        matchingcontacts.clear();
        
    }
    
}