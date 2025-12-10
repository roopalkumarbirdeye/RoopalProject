/*
 * @Created Date:- 03th June 2024
 * @Author : Yash Sharma
 * @Description : This is Schedule class is used to execute batch class Batch_BEConnectorCaseCreationOnAcc
 * @Company : BirdEye
 * @Name : Schedule_BEConnectorCaseCreationOnAcc
 */
public class Schedule_BEConnectorCaseCreationOnAcc implements Schedulable{
    
    public void execute(SchedulableContext sc){        
        Batch_BEConnectorCaseCreationOnAcc objCase = new Batch_BEConnectorCaseCreationOnAcc();
        Database.executeBatch(objCase);
    }

}