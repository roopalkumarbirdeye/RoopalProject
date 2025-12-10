/**
 * @description       : QueueableForCase
 * @author            : Piyush
 * @group             : BizApps
 * @last modified on  : 10-19-2023
 * @last modified by  : Piyush
**/
public with sharing class CaseQueueableJob implements Queueable {
    public List<Task> Activities = new List<Task>();
    public CaseQueueableJob(List<Task> Activities){
        This.Activities = Activities;
    }    
    public void execute(QueueableContext context){
        Insert Activities;
    }
}