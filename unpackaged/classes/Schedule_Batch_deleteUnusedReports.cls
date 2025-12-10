/*
 * @Created Date:- 18th July 2023
 * @Author : Om Shankar
 * @Description : This is Schedule class is used to execute batch class Batch_deleteUnusedReports
 * @Company : BirdEye
 * @Name : Schedule_Batch_deleteUnusedReports
 */
public class Schedule_Batch_deleteUnusedReports implements Schedulable{

    public void execute(SchedulableContext sc){
        
        Batch_deleteUnusedReports objReports = new Batch_deleteUnusedReports();
        Database.executeBatch(objReports,100);
    }
}