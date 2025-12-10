global class Batch_deleteUnusedReports implements Database.Batchable<sObject>,Database.Stateful,Database.AllowsCallouts{
    public List<String> exception_List = new List<String>();
    global Database.QueryLocator start(Database.BatchableContext BC){
        string  query; 
        if(Test.isRunningTest()){
            query = 'Select Id,LastRundate from Report USING SCOPE allPrivate where LastrunDate<N_Months_AGO:6 order by Lastrundate desc LIMIT 1';
        }else{
           query ='Select Id,LastRundate from Report USING SCOPE allPrivate where LastrunDate<N_Months_AGO:6 order by Lastrundate desc';
        }
        //string  query='Select Id,LastRundate from Report where Id=\'00O5C000000f0hIUAQ\'';
        System.debug('finalquery'+query);
        return Database.getQueryLocator(query);
    }   
    
    global void execute(Database.BatchableContext BC, List<Report> reportList){
        try
        {   
            System.debug('reportList --> '+reportList);
            Http http;
            HttpRequest intRequest;
            String sfdcURL = URL.getSalesforceBaseUrl().toExternalForm(); 
            String endPointUrl = sfdcURL + '/services/data/v34.0/analytics/reports/'; 
            HttpResponse response;
            if(reportList.size()>0){
                for(Report rep:reportList){
                    http = new Http();
                    intRequest = new HttpRequest();
                    endPointUrl=endPointUrl+rep.Id;
                    system.debug('endPointUrl-->'+endPointUrl);
                    intRequest.setMethod('DELETE');     
                    intRequest.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionID()); 
                    intRequest.setEndpoint(endPointUrl);
                    intRequest.setHeader('Content-Type', 'application/json');
                    intRequest.setHeader('Accept', 'application/json');
                    intRequest.setTimeout(20000);
                    response= http.send(intRequest);
                    System.debug('getStatusCode --> '+response.getStatusCode());
                    if (response.getStatusCode() == 200|| response.getStatusCode()==204 ){
                    
                    }
                }
            }
        }catch(Exception ex){
            System.debug('Exception --> '+ex.getMessage()+' Stack_trace --> '+ex.getStackTraceString());
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());  
            Log.get().publish(ex, 'Batch_UpdateLeadAssigneddatetime.execute');
        }
        
    }
    global void finish(Database.BatchableContext BC){
        if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_deleteAllReports', String.join(exception_List,'\n'));
    }
}