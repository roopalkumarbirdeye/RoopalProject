public without sharing class Log {
    private static Log currentInstance;
    private List<LogMessage> buffer;
    private Log(){
        buffer = new List<LogMessage>();
    }

    public static Log get(){
        if(currentInstance==null){
            currentInstance=new Log();
        }
        return currentInstance;
    }
    public void add(String messageToLog, String source, String parentId){
        this.buffer.add(new LogMessage(messageToLog, source, parentId)); 
    }
    public void add(Exception exceptionToLog, String source ){
        this.buffer.add(new LogMessage(exceptionToLog, source)); 
    }
    
    public void publish(){
        if(this.buffer == null || this.buffer.size() == 0){
            return;
        }
        List<SObject> rawLogs=new List<SObject>();
        for(LogMessage msg:this.buffer){
            rawLogs.add(msg.toEvent());
        }
        EventBus.publish(rawLogs);
        this.buffer.clear();
    }
    public void publish(String messageToLog, String source, String parentId){
        this.buffer.add(new LogMessage(messageToLog, source, parentId)); 
        this.publish();
    }
    public void publish(Exception exceptionToLog, String source){
        this.buffer.add(new LogMessage(exceptionToLog, source)); 
        this.publish();
    }
}