/*
 * @Created Date:- 27th June 2018
 * @Author : Naresh Kr. Saini
 * @Description : This is Schedule class is used to execute batch class Batch_BEConnectorCaseCreation
 * @Company : BirdEye
 * @Name : Schedule_BEConnectorCaseCreation
 */
public class Schedule_BEConnectorCaseCreation implements Schedulable{

    public void execute(SchedulableContext sc){
        
        Batch_BEConnectorCaseCreation objCase = new Batch_BEConnectorCaseCreation();
        Database.executeBatch(objCase);
    }
}