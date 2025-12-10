trigger LoggingTrigger on Log_Event__e (after insert) {
    LogEventTriggerHandler.insertLog(Trigger.new); 
}