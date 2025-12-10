public with sharing class UsageVFController {

    public String selDate { get; set; }
   
    public date fromDate{get;set;}
    public date toDate{get;set;}
    public datetime fromDt{get;set;}
    public datetime toDt{get;set;}
    public String busId{get;set;}

    public List<MessengerAPIResponse> lstResponse{get;set;}
    public MessengerAPIResponse objMAPI; 
    public requestBody reqBody{get;set;}
    public map<String,String> mapAcc{get;set;}
    public map<String,Account> mapToAcc{get;set;}
    
    public List<SelectOption> getDateOptions()
    {
    List<SelectOption> Options = new List<SelectOption>();
    options.add(new SelectOption('Today','Today'));
    options.add(new SelectOption('Yesterday','Yesterday'));
    options.add(new SelectOption('This Week','This Week'));
    options.add(new SelectOption('This Month','This Month'));
    options.add(new SelectOption('Custom','Custom'));

    return Options;
    }
    
    public void setDateRange() {
    selDate='Custom';
    adjustDate();    
    }
    
    public Void adjustDate()
    {
    if(seldate=='Today')
    {
    fromdate=datetime.now().dategmt();
    todate=datetime.now().dategmt();
    }
    if(seldate=='Yesterday')
    {
    fromdate=datetime.now().dategmt().adddays(-1);
    todate=datetime.now().dategmt().adddays(-1);
    }
    if(seldate=='This Week')
    {
    fromdate=datetime.now().dategmt().toStartofWeek();
    todate=fromdate.adddays(6);
    }
    if(seldate=='This Month')
    {
   // datetime dt = datetime.now();
    fromDate=datetime.now().dategmt().toStartOfMonth();
    toDate=fromDate.addMonths(1).addDays(-1);
    }
   
    getUsage();
    }

    public UsageVFController()
    {
        datetime dt=datetime.now();
        //fromDate=dt.date().toStartOfMonth();
        //toDate=fromDate.addMonths(1).addDays(-1);
        fromdate=date.today();
        todate=date.today();
        fromDt=datetime.newinstancegmt(fromDate,Time.newInstance(0, 0, 0, 0));               
        toDt=datetime.newinstancegmt(toDate,Time.newInstance(23, 59, 59, 59));
        reqBody = new requestBody();
        reqBody.businessIds = new List<String>();
        reqBody.startIndex=0;
        selDate='Today';
        reqBody.fetchAll=1;
        mapAcc= new Map<String,String>();
        mapToAcc=new Map<String,Account>();
    }

    public void getUsage()
    {
        try
        {
            WebChat_Messenger_API__c objAPI=WebChat_Messenger_API__c.getinstance('Messenger API');
            objMAPI = new MessengerAPIResponse(); 
              
            if(objAPI<>null && fromDate<>null && toDate<>null)
            {
            if(fromDate<=toDate)
            {            
               system.debug(userinfo.gettimezone().getDisplayName());
                
                fromDt=datetime.newinstancegmt(fromDate,Time.newInstance(0, 0, 0, 0));               
                toDt=datetime.newinstancegmt(toDate,Time.newInstance(23, 59, 59, 59));

                reqBody.startDate=fromDt.format('yyyy-MM-dd HH:mm:ss',userinfo.gettimezone().getDisplayName());
                reqBody.endDate=toDt.format('yyyy-MM-dd HH:mm:ss',userinfo.gettimezone().getDisplayName());
                
                if(objAPI.record_count__c<>null)
                {
                reqBody.count=integer.valueOf(objAPI.record_count__c);
                }             

                system.debug(toDt);
                Set<Id> accIds = new Set<Id>();
                Http http = new Http();
                HttpResponse response;
                HttpRequest request = new HttpRequest();
                request.setEndpoint(objAPI.api_url__c);
                request.settimeout(Integer.valueOf(objAPI.time_out__c)*1000);
                request.setMethod('POST');
                request.setHeader('Content-Type','application/json');
                request.setHeader('Accept','application/json'); 
                system.debug(reqBody.createbody(reqBody));
                request.setbody(reqBody.createbody(reqBody));
                system.debug(request);
                response=http.send(request);
                system.debug(response.getbody());
                if(response.getStatusCode()==200)
                {
                    lstResponse = objMAPI.parse(response.getbody()); 
                    for(MessengerAPIResponse objRes : lstResponse)
                    {
                    if(objRes.accountNumber<>null && objRes.accountNumber<>'')
                    accIds.add(objRes.sfdcId);
                    mapAcc.put(objRes.accountNumber,'NA');
                    }
                    system.debug('Size of set--'+accIds.size());
                    for(String str: mapAcc.keyset() ){
                    system.debug('mapAcc-----Str >'+str +' '+mapAcc.get(str));
                    }
                  for(Account objAcc : [Select id,accountnumber,owner.name from account where id in : accIds]){
                  if(mapAcc.get(objAcc.accountnumber)!=null){
                     mapAcc.put(objAcc.accountnumber,objAcc.owner.name); 
                     mapToAcc.put(objAcc.accountnumber,objAcc);                  
                  }
                  }
                system.debug('mapAcc----->'+mapAcc);
                system.debug('Size of Map To Account'+mapToAcc.size());
                    for(String str: mapAcc.keyset() ){
                    system.debug('mapAcc-----Str >'+str +' '+mapAcc.get(str));
                    }
                 if(lstResponse.isempty())   
                 ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No Records found'));                  
                                     
                }
                else
                {
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No Records found'));        
                } 
            }  
            else
            {
             ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'From Date should be less than/Equal to To Date.'));
             lstResponse=null;
            }  
           } 
        }        
        catch(Exception e)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Please contact your system administrator.'+e.getmessage())); 
        }
        

    }

    public class MessengerAPIResponse{

        public String accountNumber{get;set;}
        public String accountName{get;set;}
        public Integer webchatInitiated{get;set;}
        public Integer customerSent{get;set;}
        public Integer businessSentWeb{get;set;}
        public Integer businessSentMob{get;set;}
        public String sfdcId{get;set;}
        
        public  List<MessengerAPIResponse> parse(String json) {
            return (List<MessengerAPIResponse>) System.JSON.deserialize(json, List<MessengerAPIResponse>.class);
        }
    }


    public class requestBody
    {
        public String startDate{get;set;}
        public String endDate{get;set;}
        public Integer startIndex{get;set;}
        public Integer count{get;set;}
        public List<String> businessIds{get;set;}
        public Integer fetchAll{get;set;}

        public String createBody(Object reqBody) {
            system.debug(reqBody);
            return (String)System.JSON.serialize(reqBody);
        }

    }
    
  
    

}