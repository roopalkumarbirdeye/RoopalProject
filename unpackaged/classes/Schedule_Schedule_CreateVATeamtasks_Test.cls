/*
Test class for scheduler class- VA team tasks
*/
@isTest
Public Class Schedule_Schedule_CreateVATeamtasks_Test
{

    @testSetup // Added on 1 Nov 2018
    public static void setupData(){
        
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise');
        Account acc1 = new Account(name='test1',accountnumber='21132133',segment__c='Enterprise');
        List<Account> accountList = new List<Account> {acc, acc1};
        insert accountList ;
        //BIRDEYE-92299 -Remove Profile references from Apex classes related to BIRDEYE-91803( Removing  profile.Name = 'VA Team User' and added limit 1)
        List<User> vatUsers = new List<User>([select id, name from user where isactive = true limit 1]);
        List<VA_Team_Task_Configs__c> vtList = new List<VA_Team_Task_Configs__c>{
            new VA_Team_Task_Configs__c(
                Assignee_ID__c = vatUsers.get(0).id,
                Days__c = '2#3#4#5#6',    
                RELATED_TO__C = acc.Id,            
                Frequency__c = 'Weekly',  
                Subject__c = '"Baton Rouge Ear, Nose, and Throat Associates"',  
                Modules__c = 'Campaign',    
                Sub_module__c = 'Campaign - CRM Pulled',   
                Name = 'T01'
            ),
            new VA_Team_Task_Configs__c (
                Assignee_ID__c = vatUsers.get(0).id, 
                Days__c = '1',    
                RELATED_TO__C = acc1.Id,             
                Frequency__c = 'Monthly', 
                Subject__c = 'Original Kabob Factory',  
                Modules__c = 'Campaign',    
                Sub_module__c = 'Campaign - CRM Pulled',   
                Name = 'T203'
            ),
            new VA_Team_Task_Configs__c (
                Assignee_ID__c = vatUsers.get(0).id, 
                Days__c = '1',    
                RELATED_TO__C = acc1.Id,             
                Frequency__c = 'Monthly', 
                Subject__c = 'Original Kabob Factory2',  
                Modules__c = 'Campaign',    
                Sub_module__c = 'Campaign - CRM Pulled',   
                Name = 'T500'
            )          
        };
        insert vtList;

    }
        
    public static testmethod void testmethod1()
    {


        test.starttest();
        
        Schedule_CreateVATeamtasks m = new Schedule_CreateVATeamtasks();
        String sch = '0 1 1 * * ?';
        String jobID = system.schedule('Dashboard Job', sch, m); 
        Batch_CreateVATeamtasks bc = new Batch_CreateVATeamtasks();
        bc.exception_List = new List<String>{'test'};
        database.executebatch(bc,200);
        
        test.stoptest();
    
    }
    
    

}