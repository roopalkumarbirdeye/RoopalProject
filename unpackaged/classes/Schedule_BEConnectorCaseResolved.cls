/*
 * @Created Date:- 27th June 2018
 * @Author : Naresh Kr. Saini
 * @Description : This is Schedule class is used to execute batch class Batch_BEConnectorCaseResolved
 * @Company : BirdEye
 * @Name : Schedule_BEConnectorCaseResolved
 */
public class Schedule_BEConnectorCaseResolved implements Schedulable{

    public void execute(SchedulableContext sc){
        
        Batch_BEConnectorCaseResolved objCase = new Batch_BEConnectorCaseResolved();
        Database.executeBatch(objCase);
    }
}