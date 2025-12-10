/*
 * @Created Date:- 27th June 2018
 * @Author : Faisal Khan
 * @Description : This is Schedule class is used to execute batch class Batch_BEConnectorEmailTrigger
 * @Company : BirdEye
 * @Name : Schedule_BEConnectorCaseCreation
 */
public class Schedule_Batch_BEConnectorEmailTrigger implements Schedulable{

    public void execute(SchedulableContext sc){
        
        Batch_BEConnectorEmailTrigger objCase = new Batch_BEConnectorEmailTrigger();
        Integer bsize = Execution_Batch_Size__c.getinstance('BEConnectorEmailTrigger')<>null?Integer.valueOf(Execution_Batch_Size__c.getinstance('BEConnectorEmailTrigger').batch_size__c):200;
        Database.executeBatch(objCase);
    }
}