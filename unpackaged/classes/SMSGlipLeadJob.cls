//send sms/glip message to sales reps on assign
public class SMSGlipLeadJob implements Queueable, Database.AllowsCallouts{ 
    SMS_API__C ObjSMS;
    String apiKey;
    String businessID;
    String requestURL;
    List<Task> lstTask;
    Map<id,user> idUserMap;
    List<lead> lstLead;    
    
    public SMSGlipLeadJob (Map<id,id> leadownermap){
        ObjSMS = SMS_API__C.getInstance('Lead SMS API');
        lstTask = new List<Task>();
        idUserMap = new Map<id,User>([Select name,id,email,mobilephone from user where mobilephone<>null and isactive=true and id in:leadOwnerMap.values()]);
        lstLead = new List<lead>([Select id,email,mobilephone,Phone,ownerid,industry__c,owner.name,company from lead where id in:leadOwnerMap.keyset()]);    
        
    }
    
    Public Class LeadSMS
    {
        public String message;
        public String receiverPhone;   
        public String receiverEmail; 
        public String sendSMS;
        public String sendGlip;
    }
    
    Public Class bodyWrapper
    {
        public String code;
        public String message;
        public String smsResponse;
        public String glipResponse;
        
    }
    
    public static String convertSMSBody(LeadSMS objSMS){
        if(objSMS != null)
        return JSON.serialize(objSMS);
        else
        return '{}';
    }
    
    
    public void execute(QueueableContext context) {
        
        try
        {
            if(ObjSMS<>null && (ObjSMS.Enable_SMS__c || objSMS.Enable_Glip_Message__c) && idUserMap<>null && lstlead<>null)
            { 
                for(Lead objLead : lstLead)      
                {                
                    APIKey=ObjSMS.BirdEye_API_Key__c;
                    requestURL=ObjSMS.API_URL__c;
                    businessID=ObjSMS.Business_ID__c;
                    
                    requestURL=requestURL.replace('<BusinessID>',businessID);
                    requestURL=requestURL+'?api_key='+APIKey;
                    system.debug(requestURL);
                    String fixedBody='New Lead:';
                    system.debug(idUserMap);
                    system.debug(objLead.ownerid);
                    if(idUserMap.get(objLead.ownerid)<>null && idUserMap.get(objLead.ownerid).MobilePhone<>null)
                    {
                        LeadSMS objLeadSMS = new LeadSMS(); 
                        //+(objlead.Email<>null?' Email: '+objlead.Email:'')
                        objLeadSMS.message=fixedBody+(objlead.company<>null?' '+objlead.company:'')+(objlead.industry__c<>null?' Industry: '+objlead.industry__c:'')+(objlead.Phone<>null?' Phone: '+objlead.Phone:'')+(objlead.MobilePhone<>null?' Mobile: '+objlead.MobilePhone:'')+' '+URL.getSalesforceBaseUrl().toExternalForm()+'/'+objLead.id;
                        String mobilePhone=idUserMap.get(objLead.ownerid).MobilePhone;
                        MobilePhone=MobilePhone.replace('(','');
                        MobilePhone=MobilePhone.replace(')','');
                        MobilePhone=MobilePhone.replace('-','');
                        MobilePhone=MobilePhone.replace(' ','');
                        String email=idUserMap.get(objLead.ownerid).email;
                        String name=idUserMap.get(objLead.ownerid).name;
                        
                        bodyWrapper objWrap;
                        
                        objLeadSMS.receiverPhone=MobilePhone;
                        objLeadSMS.receiverEmail=email;    
                        objLeadSMS.sendSMS=((ObjSMS.Enable_SMS__c==True && MobilePhone<>null)?'true':'false');  
                        objLeadSMS.sendGlip=((ObjSMS.Enable_Glip_Message__c==True && email<>null)?'true':'false'); 
                        httpresponse response;         
                        Http http = new Http();
                        HttpRequest request = new HttpRequest();
                        request.setEndpoint(requestURL);
                        request.settimeout((Integer)objSMS.Time_Out__c*1000);
                        request.setMethod('POST');
                        request.setHeader('Content-Type','application/json');
                        request.setHeader('Accept','application/json');
                        String requestBodyJson = convertSMSBody(objLeadSMS);
                        request.setBody(requestBodyJson);
                        system.debug(convertSMSBody(objLeadSMS));
                        response = new httpresponse();
                        
                        if(!Test.isRunningTest())
                        {                              
                            response = http.send(request);
                        }
                        
                        if(Test.isRunningTest())
                        {
                            response.setstatuscode(200);
                            response.setBody('{"code": "200","message": "Success","smsResponse": "Sent","glipResponse": "Received email id"}');
                        }
                        
                        system.debug(response.getStatusCode()+'``'+response);
                        // If the request is successful
                        if(response.getStatusCode()==200) 
                        {
                            ObjWrap=(bodyWrapper)json.deserialize(response.getbody(),bodyWrapper.class);
                            Task T = new Task();
                            T.Subject = 'New Lead notification SMS sent to '+objLead.owner.name+' '+idUserMap.get(objLead.ownerid).MobilePhone+(ObjWrap!=null && ObjWrap.glipResponse<>null && (!ObjWrap.glipResponse.containsignorecase('Cannot find receiver email id'))?' and Glip Notification sent to '+name:'');
                            T.Description = 'New Lead notification SMS sent to '+objLead.owner.name+' '+idUserMap.get(objLead.ownerid).MobilePhone+(ObjWrap!=null && ObjWrap.glipResponse<>null && (!ObjWrap.glipResponse.containsignorecase('Cannot find receiver email id'))?' and Glip Notification sent to '+name:''); //string
                            T.OwnerId =objLead.ownerid; //user id
                            T.WhoId = objLead.id; //record id
                            T.activitydate=datetime.now().date();
                            T.Status='Completed';
                            lstTask.add(T);
                        }
                        else
                        {
                            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > SMSGlipLeadJob.execute\n',response.getbody()+'\n'+objlead.id);
                            
                        } 
                    //    Log.get().add('Request : '+request+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody() , 'SMSGlipLeadJob.execute', objLead.Id);
                    	Log.get().add('Request : '+request+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody() , 'SMSGlipLeadJob.execute', objLead.Id);
                    }  
                    
                }
                if(!lstTask.isempty())
                {
                    insert lstTask;
                }
            } 
            Log.get().publish();
        }
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > SMSGlipLeadJob.execute\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'SMSGlipLeadJob.execute');
        }
        
        
    }
}