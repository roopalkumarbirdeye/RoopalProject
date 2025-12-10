/*****************************************************************************************
* Class         : RestValidatesContacts 
* Purpose       : Rest api To Validates Contacts 
* Created       : June 18, 2020   Om Shankar   
* Modifications : Om Shankar on July 30,2020 as part of BIRDEYE-72007
*****************************************************************************************/
@RestResource(urlMapping='/ValidatesContacts/*') 
global with sharing class RestValidatesContacts{
    public static  DataWrapper dataWrap;
    public static string successMessage;
    public static string code='500';
    public static ValidatedWrapper vWrap;
    public static List<ValidatedWrapper> lstOfdataProcessed;
    //------------------------------------------------------------------------------------
    // Method Name: doPost
    // Arguments  : none
    // Purpose    : called on POST request
    //------------------------------------------------------------------------------------
    @HttpPost 
    global static ResponseWrapper doPost() {
        RestRequest  req = RestContext.request;
        RestResponse res = RestContext.Response;
        try{
            
            String bodyStr = RestContext.request.requestBody.toString();
            system.debug('Request Body--->'+bodyStr );
            RequestWrapper request = (RequestWrapper)JSON.deserialize(bodyStr, RequestWrapper.class);
            system.debug('request--->'+request );
            //DataWrapper dataWrap = new DataWrapper();
            if(request.contactsToValidates<> null && !request.contactsToValidates.isempty()){
                dataWrap=SearchContacts(request);
                system.debug('dataWrap--'+dataWrap);
                if(dataWrap <> null){
                    return new ResponseWrapper('200', 'Records fetched successfully', dataWrap);
                }
                
                else{
                    res.statuscode=Integer.valueof(code);
                    return new ResponseWrapper('205', successMessage , dataWrap);
                }
                
            }
            if(request.contactsToValidates== null || request.contactsToValidates.isempty() ){
                res.statuscode=Integer.valueof('400');
                return new ResponseWrapper('400', 'Bad Data Request', null); 
            }
            return null;
        }        
        catch(Exception ex){
            System.debug('The Errors are  --->>> ' + ex.getMessage());
            res.statuscode=Integer.valueof('500');
            return new ResponseWrapper('500', ex.getMessage(), null);
        }
    }
    
    //------------------------------------------------------------------------------------
    // Method Name: SearchContacts
    // Arguments  : Request
    // Purpose    : return DataWrapper
    //------------------------------------------------------------------------------------
    Private Static DataWrapper SearchContacts(RequestWrapper incReq){
        try{
            Opportunity OppObj;
            set<id>contactIds=new set<id>();
            map<string,id> mapMatchedContact=new map<string,id>();
            List<contact> matchingContacts =new List<contact>();
            lstOfdataProcessed=new List<ValidatedWrapper>();
            map<string,contact> mapIdToContacts=new map<string,contact>();
            dataWrap=new DataWrapper();
            set<string> setOfemails=new set<string>();
            map<Id,List<contact>> AccountToDuplicateContacts=new map<Id,List<contact>>();
            List<Opportunity> lstopty=[SELECT Accountid,Id FROM OPPORTUNITY WHERE id=:incReq.OpportunityId];
            if(!lstopty.isempty()){
                OppObj=lstopty.get(0);
            }
            for(ContactWrapper wrapObj:incReq.contactsToValidates){
                if(wrapObj.email!=null){
                    setOfemails.add(wrapObj.email.toLowercase());
                }
            }
            if(!setOfemails.isempty()){
                for(Contact con:[SELECT Id,Name,FirstName,LastName,Title,User_Title__c,Accountid,Phone,mobilephone,email FROM CONTACT WHERE email IN :setOfemails AND email !=null ]){
                    mapIdToContacts.put(con.email.tolowercase(),con );
                }
            }
            for(ContactWrapper wrap:incReq.contactsToValidates){
                
                contact con=new contact(); 
                con.firstName=wrap.firstName!=null?wrap.firstName:'';
                con.lastName=wrap.lastName!=null?wrap.lastName:'';
                con.phone=wrap.phone!=null?wrap.phone:'';
                con.MobilePhone=wrap.mobile!=null?wrap.mobile:'';
                con.User_Title__c=wrap.title!=null?wrap.title:'';
                //con.title=wrap.title!=null?wrap.title:'';
                con.email=wrap.email!=null?wrap.email:'';
                con.accountid=mapIdToContacts.get(wrap.email.toLowercase())!=null?mapIdToContacts.get(wrap.email.toLowercase()).accountId:null;
                Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(new List<Contact>{con});
                 system.debug(results);
                //if(!results[0].getduplicateresults().isempty() && results[0].getduplicateresults()[0].getMatchResults()[0].size>0)
                //{      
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
                                    
                                    
                                    if(mresult.getentitytype()=='Contact')
                                    {
                                        contactIds.add(matchRecord.getrecord().id);
                                    }
                                    
                                }
                            }
                        }
                        
                    }                   
                    
                    
               // } 
            } 
            if(!contactIds.isempty())
            {
                matchingContacts = [select id,firstname,lastname,Accountid,account.name,phone,mobilephone,email,owner.name from Contact where id in : contactIds ];
            } 
            if(!matchingContacts.isempty()) {  
                List<Contact> tempList;         
                for(Contact conObj :matchingContacts){
                    if(conObj.accountId!=null){
                        if(AccountToDuplicateContacts.get(conObj.accountId)!=null){
                            AccountToDuplicateContacts.get(conObj.accountId).add(conObj);
                        }else{
                            tempList=new  List<Contact>(); 
                            tempList.add(conObj);
                            AccountToDuplicateContacts.put(conObj.accountId,tempList);
                        }
                        
                    }
                    if(conObj.Accountid==OppObj.Accountid){
                        System.debug('Matched found');
                        mapMatchedContact.put(conObj.email.toLowercase(),OppObj.Accountid);
                    }
                    if(conObj.Accountid!=OppObj.Accountid){
                        System.debug('wrong contact found');
                        mapMatchedContact.put(conObj.email.toLowercase(),conObj.Accountid);
                        
                    }
                }
            }
                      
            for(ContactWrapper wrap:incReq.contactsToValidates){
                if(mapMatchedContact.get(wrap.email.toLowercase())!=null){
                    if(mapMatchedContact.get(wrap.email.toLowercase())==OppObj.Accountid){
                        vWrap=new ValidatedWrapper();
                        vWrap.validContact=wrap;
                        if(AccountToDuplicateContacts.get(OppObj.Accountid)!=null){
                                vWrap.isValid=AccountToDuplicateContacts.get(OppObj.Accountid).size()>=1?true:false;
                        }
                        lstOfdataProcessed.add(vWrap);
                    }
                    if(mapMatchedContact.get(wrap.email.toLowercase())!=OppObj.Accountid){
                        vWrap=new ValidatedWrapper();
                        vWrap.validContact=wrap;
                        vWrap.isValid=false;
                        lstOfdataProcessed.add(vWrap);
                    }
                }
                if(mapMatchedContact.get(wrap.email.toLowercase())==null){
                    vWrap=new ValidatedWrapper();
                    vWrap.validContact=wrap;
                    vWrap.isValid=true;
                    lstOfdataProcessed.add(vWrap);
                } 
                    
            }
            dataWrap.processedDataList=lstOfdataProcessed;
        }
        catch(Exception ex){
            system.debug( ex);
            code='500';
            successMessage=ex.getmessage();
            return null; 
        }
        return dataWrap;
    }  
    
    
    //------------------------------------------------------------------------------------
    // Wrapper class for DataWrapper data 
    //------------------------------------------------------------------------------------     
    public class DataWrapper{
        
        public List<ValidatedWrapper> processedDataList;
        
    }  
    //------------------------------------------------------------------------------------
    // Wrapper class for ContactWrapper data 
    //------------------------------------------------------------------------------------     
    public class ContactWrapper{ 
        public String firstName;
        public String lastName;
        public String email; 
        public String phone;     
        public String mobile;
        public String title;
    }
    
    public class ValidatedWrapper{ 
        public ContactWrapper validContact; 
        public boolean isValid; 
    }
    //----------------------------------------------------------------------------------
    //Request Wrapper for Incoming request
    public class RequestWrapper{
        public List<ContactWrapper> contactsToValidates;
        public string OpportunityId;
    }
    //------------------------------------------------------------------------------------
    // Wrapper class for response
    //------------------------------------------------------------------------------------   
    global  class ResponseWrapper{
        public string statusCode;
        public String message;
        public DataWrapper data;
        
        public ResponseWrapper(string statusCode, String message, DataWrapper data){
            this.statusCode= statusCode;
            this.message  = message;
            this.data     = data;  
        }
    }
}