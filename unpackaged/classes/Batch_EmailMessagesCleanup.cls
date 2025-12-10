/*
@Name:Sushant Singh
@Userstory:BIRDEYE-116042
@Created Date:- 27th Feb  2023
@Description :One batch class for all deletion/archival related to Email Messages in Salesforce
*/

global class Batch_EmailMessagesCleanup implements Database.Batchable<sObject> 

{
    public static Date thirtyDaysFromToday = Datetime.now().dategmt().addDays(-30);
    public static Date tenDaysFromToday = Datetime.now().dategmt().addDays(-10);
    public String currentBatchType {get;set;}
    public String query {get;set;}
    Integer batchSize = Integer.ValueOf(Label.Batch_Size_EmailMessage_Cleanup);
    
    public Batch_EmailMessagesCleanup(String batchType)
    {
        //Creating the query for BIRDEYE-116042 - Subject - Phone Number Report (delete after 30 days)
        if (batchType == 'PhoneNumberReport')
        {
            currentBatchType = batchType;
            initQueryCreate('PhoneNumberReport');
        } 
        
        //BIRDEYE-114816-Job to delete internal email to Sfdc dev team (delete email after 10 days)
        if (batchType == 'sfdcDevEmails')
        {
            currentBatchType = batchType;
            initQueryCreate('SfdcDevEmails');
        }
        
        //BIRDEYE-116041- Job to delete emails with Subject - Thanks for contacting Birdeye (delete after 30 days)
        if (batchType == 'BirdeyeCustomerSupport')
        {
            currentBatchType = batchType;
            initQueryCreate('BirdeyeCustomerSupport');
        }
          
    }
    
    public void initQueryCreate(String batchType)
    {   
        
        if (batchType == 'PhoneNumberReport')
        {
            //query running -Select id,Subject,CreatedDate FROM EmailMessage where  Subject like '%Phone Number Report%'  and  createdDate<=:thirtyDaysFromToday  
            query='Select id,Subject,CreatedDate FROM EmailMessage where ';
            query= batchProcessUtil.initQuery(query,'DelEmailPhoneReport','Query');
            system.debug('query inside initQueryCreate Final for batchType - '+currentBatchType+' is ->'+query );   
        }
        
        else if (batchType == 'SfdcDevEmails')
        {
            //query running - Select id,Subject,CreatedDate FROM EmailMessage where  Subject like '%Error Occured in%'  and  ToAddress ='sfdc.dev@birdeye.com'  and  CreatedDate<:tenDaysFromToday
            query='Select id,Subject,CreatedDate FROM EmailMessage where ';
            query= batchProcessUtil.initQuery(query,'SfdcDevEmails','Query');
            system.debug('query inside initQueryCreate Final for batchType - '+currentBatchType+' is ->'+query );    
        }
        
        else if (batchType == 'BirdeyeCustomerSupport')
        {
            //query running - Select id,Subject,CreatedDate FROM EmailMessage where  Subject like '%Thank you for Contacting Birdeye Customer Support%' and FromAddress ='support@birdeye.com' and  CreatedDate<:thirtyDaysFromToday
            query='Select id,Subject,CreatedDate FROM EmailMessage where ';
            query= batchProcessUtil.initQuery(query,'BirdeyeCustomerSupport','Query');
            system.debug('query inside initQueryCreate Final for batchType - '+currentBatchType+' is ->'+query );   
        }
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<EmailMessage> emailsToDelete) 
    {
        try
        {
            if (emailsToDelete!= null && emailsToDelete.size()>0)
            {
                system.debug('Count of email records to be deleted for batch type - ' +currentBatchType+ ' is - ' +emailsToDelete.size());
                delete emailsToDelete;
            }
        } 
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_EmailMessagesCleanup.ExecuteMethod\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
        } 
    }   
    
    global void finish(Database.BatchableContext BC) 
    {
        system.debug('Inside the finish method of the batch job');
        if (currentBatchType == 'PhoneNumberReport')
        {
            system.debug('Inside the finish method calling the constructor of the batch class');
            Batch_EmailMessagesCleanup devTaskCleanup = new  Batch_EmailMessagesCleanup('SfdcDevEmails');
            Database.executeBatch(devTaskCleanup,batchSize);
        }
        
        else if (currentBatchType == 'SfdcDevEmails')
        {
            system.debug('Inside the finish method calling the constructor of the batch class');
            Batch_EmailMessagesCleanup devTaskCleanup = new  Batch_EmailMessagesCleanup('BirdeyeCustomerSupport');
            Database.executeBatch(devTaskCleanup,batchSize);
        }
        
    }
}