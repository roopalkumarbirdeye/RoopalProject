/*
 * @Created Date:- 10th APRIL 2019
 * @Author : Naresh
 * @Description : This schedular will call AccountUpdateZoomInfoBatch batch.
 * @Company : BirdEye
 * @Name : AccountUpdateZoomInfoSchedule
 */
global class Schedule_AccountUpdateZoomInfo implements Schedulable {

    global void execute(SchedulableContext SC) {
        Batch_AccountUpdateZoomInfo obj = new Batch_AccountUpdateZoomInfo('ZoomInfoAPI');
        Database.executeBatch(obj,100);
    }
}