/*
Name: LeadAttackCalculation 
Created Date: 05 Mar 2021
Author:Om Shankar
JIRA:
*/
public class LeadAttackCalculation{
    @future(callout=true)
    public static void CallLeadAttackCalculation(Map<id,datetime> leadtoCallTime){
        API_Config__c apiConfig;
        String requestURL;
        List<Lead> lstLead ;
   //     List<Exception_Log__c > lstMesseges= new List<Exception_Log__c >(); 
        Map<id,datetime> finalleadtoCallTime;
        List<LeadAttackWrap> lstobjLeadWrap=new List<LeadAttackWrap>(); 
        apiConfig = API_Config__c.getInstance('LeadAttackAPI');
        //lstTask = new List<Task>();
        finalleadtoCallTime=leadtoCallTime;
        lstLead = new List<lead>([Select id,Phone,MQL_DateTime__c,Timezone__c,MobilePhone,LeadSource,OwnerId,Assigned_Date_Time__c,Web_Submit_Date_Time__c,Email FROM LEAD WHERE id IN :leadtoCallTime.keyset()  AND LeadSource='Web Lead' AND (Phone!=null OR MobilePhone!=null OR Email!=null)]);    
        try{
            if(apiConfig<>null && apiConfig.Enabled__c && finalleadtoCallTime<>null && lstlead<>null){ 
                requestURL=apiConfig.API_URL__c;
                system.debug(requestURL);
                for(Lead objLead : lstLead)      
                {                
                 
                    if(finalleadtoCallTime<>null && finalleadtoCallTime.get(objLead.id)<>null)
                    {
                        LeadAttackWrap objLeadWrap = new LeadAttackWrap(); 
                        objLeadWrap.leadId=objLead.id;
                        objLeadWrap.callStartTime=finalleadtoCallTime.get(objLead.id);
                        objLeadWrap.leadAssignedDate=objLead.Assigned_Date_Time__c;
                        //objLeadWrap.webSubmitDate=objLead.Web_Submit_Date_Time__c;
                        //objLeadWrap.mqlDateTime=objLead.MQL_DateTime__c;
                        
                        //BIRDEYE-125597 - Use Web Submit Date/Time and if it is blank, use MQL Date/Time
                        objLeadWrap.mqlDateTime = objLead.Web_Submit_Date_Time__c != null?objLead.Web_Submit_Date_Time__c:objLead.MQL_DateTime__c;
                        //BIRDEYE-125597 - End
                        objLeadWrap.timezone=objLead.Timezone__c;
                        lstobjLeadWrap.add(objLeadWrap);
                    }
                }
                if(lstobjLeadWrap!=null && !lstobjLeadWrap.isempty()){
                    
                    
                    httpresponse response;         
                    Http http = new Http();
                    HttpRequest request = new HttpRequest();
                    request.setEndpoint(requestURL);
                    request.settimeout((Integer)apiConfig.Time_Out__c*1000);
                    request.setMethod('POST');
                    request.setHeader('Content-Type','application/json');
                    request.setHeader('Accept','application/json'); 
                    String requestBodyJson = convertRequestBody(lstobjLeadWrap);
                    request.setBody(requestBodyJson);
                    system.debug(convertRequestBody(lstobjLeadWrap));
                    response = new httpresponse();
                    
                    if(!Test.isRunningTest())
                    {                              
                        response = http.send(request);
                    }
                    
                    if(Test.isRunningTest())
                    {
                        response.setstatuscode(200);
                    }
                    
                    system.debug(response.getStatusCode()+'``'+response);
                    // If the request is successful
              /*      if(response.getStatusCode()==200) 
                    {   
                         lstMesseges.add(new Exception_Log__c(Class_Name__c='LeadAttackCalculation.success',Type__c='Debug',Error_Description__c='REQUEST: '+request+'\n'+'RESPONSE: '+response+'\n'+lstobjLeadWrap,HTTP_Status_Code__c='200',User__c=userinfo.getUserId())); 
                        //batchProcessUtil.sendErrorNotificationEmail ('Success:LeadAttackCalculation .CallLeadAttackCalculation\n',response.getbody()+'\n'+lstobjLeadWrap);
                    }
                    else
                    {
                        lstMesseges.add(new Exception_Log__c(Class_Name__c='LeadAttackCalculation.error',Type__c='Debug',Error_Description__c='REQUEST: '+request+'\n'+'RESPONSE: '+response+'\n'+lstobjLeadWrap,HTTP_Status_Code__c='500',User__c=userinfo.getUserId()));
                       //batchProcessUtil.sendErrorNotificationEmail ('Error: LeadAttackCalculation .CallLeadAttackCalculation\n',response.getbody()+'\n'+lstobjLeadWrap);
                        
                    }  */
                //    Log.get().add('Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'LeadAttackCalculation.CallLeadAttackCalculation', null);
                	Log.get().add('Request : '+request + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'LeadAttackCalculation.CallLeadAttackCalculation', null);
                }  
                
                
            /*    if(!lstMesseges.isempty())
                {
                    insert lstMesseges;
                } */
                Log.get().publish();
            } 
        }
        Catch(Exception e)
        {
            //lstMesseges.add(new Exception_Log__c(Class_Name__c='LeadAttackCalculation.error',Type__c='Debug',Error_Description__c='REQUEST: '+request+'\n'+'RESPONSE: '+response+'\n'+lstobjLeadWrap,HTTP_Status_Code__c='500',User__c=userinfo.getUserId()));
            batchProcessUtil.sendErrorNotificationEmail ('Exception: LeadAttackCalculation .CallLeadAttackCalculation\n',e.getmessage()+'\n'+e.getStackTraceString()+'\n'+finalleadtoCallTime);
            Log.get().publish(e, 'LeadAttackCalculation.CallLeadAttackCalculation'); 
        }    
    }
    
    /*
public class LeadAttackCalculation implements Queueable, Database.AllowsCallouts{ 
API_Config__c apiConfig;
String requestURL;
List<Lead> lstLead ;
List<task> lstTask;    
Map<id,datetime> finalleadtoCallTime;
List<LeadAttackWrap> lstobjLeadWrap=new List<LeadAttackWrap>(); 
public LeadAttackCalculation (Map<id,datetime> leadtoCallTime){
apiConfig = API_Config__c.getInstance('LeadAttackAPI');
lstTask = new List<Task>();
finalleadtoCallTime=leadtoCallTime;
lstLead = new List<lead>([Select id,Phone,LeadSource,OwnerId,Assigned_Date_Time__c,Web_Submit_Date_Time__c FROM LEAD WHERE id IN :leadtoCallTime.keyset()  AND LeadSource='Web Lead' AND Phone!=null AND Web_Submit_Date_Time__c!=null]);    

}

Public Class LeadAttackWrap
{
public String leadId{get;set;}
public datetime leadAssignedDate{get;set;}   
public datetime webSubmitDate{get;set;}
public datetime callStartTime{get;set;}

}



public static String convertRequestBody(List<LeadAttackWrap> lstobjwrap){
if(lstobjwrap != null){
return JSON.serialize(lstobjwrap);
}
else{
return '[{}]';
}
}


public void execute(QueueableContext context) {

try
{
if(apiConfig<>null && apiConfig.Enabled__c && finalleadtoCallTime<>null && lstlead<>null)
{ 
for(Lead objLead : lstLead)      
{                

requestURL=apiConfig.API_URL__c;

system.debug(requestURL);

if(finalleadtoCallTime<>null && finalleadtoCallTime.get(objLead.id)<>null)
{
LeadAttackWrap objLeadWrap = new LeadAttackWrap(); 
objLeadWrap.leadId=objLead.id;
objLeadWrap.callStartTime=finalleadtoCallTime.get(objLead.id);
objLeadWrap.leadAssignedDate=objLead.Assigned_Date_Time__c;
objLeadWrap.webSubmitDate=objLead.Web_Submit_Date_Time__c;
lstobjLeadWrap.add(objLeadWrap);
}
}
if(lstobjLeadWrap!=null && !lstobjLeadWrap.isempty()){


httpresponse response;         
Http http = new Http();
HttpRequest request = new HttpRequest();
request.setEndpoint(requestURL);
request.settimeout((Integer)apiConfig.Time_Out__c*1000);
request.setMethod('POST');
request.setHeader('Content-Type','application/json');
request.setHeader('Accept','application/json'); 
request.setBody(convertRequestBody(lstobjLeadWrap));
system.debug(convertRequestBody(lstobjLeadWrap));
response = new httpresponse();

if(!Test.isRunningTest())
{                              
response = http.send(request);
}

if(Test.isRunningTest())
{
response.setstatuscode(200);
}

system.debug(response.getStatusCode()+'``'+response);
// If the request is successful
if(response.getStatusCode()==200) 
{   //insert log for keeping it safe

//for(Lead ldObj:lstLead)
//Lead ld = new Lead();
//ld.id = ldObj.id;

// lstTask.add(T);

}
else
{
batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > LeadAttackCalculation .execute\n',response.getbody()+'\n'+finalleadtoCallTime);

}                      
}  


if(!lstTask.isempty())
{
insert lstTask;
}
} 
}
Catch(Exception e)
{
batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > LeadAttackCalculation .execute\n',e.getmessage()+'\n'+e.getStackTraceString());
}


}
*/
    Public Class LeadAttackWrap
    {
        public String leadId{get;set;}
        public datetime leadAssignedDate{get;set;}  
        public datetime mqlDateTime{get;set;}
        //public datetime webSubmitDate{get;set;}
        public datetime callStartTime{get;set;}
        public string timezone{get;set;}
        
    }
    
    
    
    public static String convertRequestBody(List<LeadAttackWrap> lstobjwrap){
        if(lstobjwrap != null){
            return JSON.serialize(lstobjwrap);
        }
        else{
            return '[{}]';
        }
    }
}