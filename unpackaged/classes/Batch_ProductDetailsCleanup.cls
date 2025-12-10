/*
* @Created Date:- 29th May 2023
* @Author : Piyush Mittal
* @Description : This job is used to clean up Product Details in Salesforce on Weekly basic
* BIRDEYE-102419
*/
public with sharing class Batch_ProductDetailsCleanup implements Database.Batchable<sObject>,schedulable {
    
    static final String objectType = 'ProductDetailsCleanup';
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        // collect the batches of records or objects to be passed to execute
        //String query = label.Batch_ProductDetailsQuery;
        String query = 'SELECT Id,Enabled__c FROM Product_Detail__c WHERE ';
        query = BatchProcessUtil.initQuery(query,objectType,'Query');
        System.debug('query --> '+query);
        return Database.getQueryLocator(query); 
    }  

    public void execute(Database.BatchableContext bc, List<Product_Detail__c> productDetails){
        try{
            Database.Delete(productDetails, false);                
        }catch(exception ex){batchProcessUtil.sendErrorNotificationEmail ('Batch_ProductDetailsCleanup.execute method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); }    
        
    }

    public void finish(Database.BatchableContext bc){
        String chron_exp = createCron();
        System.schedule('Batch_ProductDetailsCleanup: ' + System.now().getTime(), chron_exp, new Batch_ProductDetailsCleanup() );
    }

    public void execute(schedulableContext sc){ 
        Database.executeBatch( new Batch_ProductDetailsCleanup(),200);
    }

    Public String createCron(){
        Datetime sysTime = System.now();
        sysTime = sysTime.addDays(Integer.ValueOF(Label.Batch_ProductDetailsFrequency));
        String chron_exp = '' + sysTime.second() + ' ' + sysTime.minute() + ' ' + sysTime.hour() + ' ' + sysTime.day() + ' ' + sysTime.month() + ' ? ' + sysTime.year();  
        return chron_exp;
    }
}