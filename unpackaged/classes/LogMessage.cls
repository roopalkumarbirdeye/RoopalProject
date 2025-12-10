public without sharing class LogMessage {
    public string requestId{
        get{
            if(requestId==null){
                requestId=Request.getCurrent().getRequestId();
            }
            return requestId;
        }
        private set;
    }
    public string quiddity{
        get{
            if(quiddity==null){
                quiddity=Request.getCurrent().getQuiddity().name();
            }
            return quiddity;
        }
        
        private set;
    }
    public String message {get;set;}
	public String source ;
    public String parentId ;
    public LogSeverity severity;
    
    public SObject toEvent(){
        return new Log_Event__e(
            Message__c=this.message,
            Request_Id__c=this.requestId,
            Quiddity__c=this.quiddity,
            Log_Type__c=this.severity?.name(),
            Source__c= this.source,
            Parent_Id__c = this.parentId,
            User_Id__c = UserInfo.getUserId()
            
        );
    }
    public LogMessage( String message, String source, String parentId){
        this.message=message;
        this.severity = LogSeverity.DEBUG;
        this.source = source;
        this.parentId = parentId;
        
    }
    public LogMessage(Exception ex, String source){
       // this.message= 'Exception: ['+ex.getTypeName()+'] '+ 'Cause :['+ex.getCause()+' ]';
       this.message=String.format(
            'Exception : Exception Type : {0} , Exception Message : {1} , Exception Stack trace : {2} , Exception Cause : {3} , Exception Line Number : {4} ',
            new List<String>{
                ex.getTypeName(),
                ex.getMessage(),
                ex.getStackTraceString(),
                String.valueOf(ex.getCause()),
                String.valueOf(ex.getLineNumber())
            }
       );
        this.severity = LogSeverity.ERROR;
        this.source = source;
    }
}