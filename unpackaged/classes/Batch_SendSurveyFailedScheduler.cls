global class Batch_SendSurveyFailedScheduler implements Schedulable {

   global void execute(SchedulableContext SC) {
      Batch_SendSurveyFailed b = new Batch_SendSurveyFailed(); 
      Integer batchsize=Integer.valueOf(Label.BatchSizeSendSurvey);
      database.executebatch(b,batchsize);      
   }
   
}