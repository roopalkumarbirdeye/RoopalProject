@isTest
public class ProcessOrphanActivities_Test {

    @testSetup
    static void setupData(){
        List<Master_Config__c> listMasterConfig = new List<Master_Config__c>();
        
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskA',QueryText__c='CallObject != NULL'));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskB',QueryText__c='WhoId = NULL'));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskC',QueryText__c='WhatId = NULL'));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskD',FieldName__c='Orphan_Processed__c',FieldOperator__c='=',FieldType__c='boolean',FieldValue__c='False'));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskE',FieldName__c='Subject',FieldOperator__c='LIKE',FieldType__c='string',FieldValue__c='%inbound% '));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskF',FieldName__c='Subject',FieldOperator__c='LIKE',FieldType__c='string',FieldValue__c='%outbound%'));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskG',FieldName__c='Subject',FieldOperator__c='LIKE',FieldType__c='string',FieldValue__c='%+%'));
        listMasterConfig.add(new Master_Config__c(Name='OrphanTaskQueryFilterLogic',FilterLogic__c='OrphanTaskA AND OrphanTaskB AND OrphanTaskC AND OrphanTaskD AND (OrphanTaskE OR OrphanTaskF) AND OrphanTaskG'));
        listMasterConfig.add(new Master_Config__c(Name='Orphan_Process_Activity_Start_Date',FieldValue__c='2019-06-01'));
        listMasterConfig.add(new Master_Config__c(Name='Orphan_Process_Activity_End_Date',FieldValue__c='2025-04-24'));
        insert listMasterConfig;
        
        Country_Code__c aus = new Country_Code__c();
        aus.Name = 'Australia';
        aus.Country_code__c = '+61';
        Country_Code__c cc = new Country_Code__c();
        cc.Name = 'United States';
        cc.Country_code__c = '+1';
        
        List<Country_Code__c> ccList = new List<Country_Code__c>();
        ccList.add(cc);
        ccList.add(aus);        
        insert ccList;
    
        List<task> tasks = new List<task>{        
            new task(
                callObject = 'xxxx-xxxx-xxxx1',                
                Subject='Outbound to +16049531130',
                Status='New',
                Priority='Normal',
                CallDurationInSeconds = 12345                
            ),            
            new task(
                callObject = 'xxxx-xxxx-xxxx2', 
                Subject='Inbound from +17124444745',
                Status='New',
                Priority='Normal',
                CallDurationInSeconds = 123456
            )       
        };
        insert tasks;
        
        List<Account_SDR_Assignment__c> customSett=new List<Account_SDR_Assignment__c>();
        customSett.add(new Account_SDR_Assignment__c(Name='isReRoutingEnabled',Value__c='True'));
        customSett.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSett.add(new Account_SDR_Assignment__c(Name='isSubSegAssignment',Value__c='True'));
        customSett.add(new Account_SDR_Assignment__c(Name='isAssignmentEnabled',Value__c='True'));
        customSett.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSett.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSett;
        
        
        Id recTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();

        List<Account> listAcc = new List<Account>{
            new Account(
                Name = 'john',
                Phone = '(712) 444-4745',
                RecordtypeId = recTypeId
            ),
            new Account(
                Name = 'Peter',
                RecordtypeId = recTypeId
            )
        };            
        insert listAcc;
        
        List<Contact> contacts = UtilTestDataCreation.createConRecords(3, listAcc[0]);
        insert contacts;
        contacts[0].phone = '+16049531130';
        update contacts[0];
        /*List<Contact> contacts = new List<Contact>{
            new Contact(
                LastName = 'john',
                Phone = '(712) 444-4745',
                AccountId = listAcc[0].Id
                
            ),
                new Contact(
                    LastName = 'Peter',
                    MobilePhone = '(604) 953-1130',
                    AccountId = listAcc[0].Id
                ),
                new Contact(
                    LastName = 'Peter',
                    AccountId = listAcc[0].Id
                )
        };        
        insert contacts;*/
        
        List<Task> leadTasks = new List<Task>{
            new task(
                callObject = 'xxxx-xxxx-xxxx4', 
                Status='New',
                Priority='Normal',
                Subject='Inbound from +17124444741',
                CallDurationInSeconds = 1234567
            ),
                new task(
                    callObject = 'xxxx-xxxx-xxxx5', 
                    Status='New',
                    Priority='Normal',
                    Subject='Inbound from +17124444742',
                    CallDurationInSeconds = 1234567
                ),
                new task(
                    callObject = 'xxxx-xxxx-xxxx6', 
                    Status='New',
                    Priority='Normal',
                    Subject='Inbound from +17124444743',
                    CallDurationInSeconds = 1234567
                ),
                new task(
                    callObject = 'xxxx-xxxx-xxxx7', 
                    Status='New',
                    Priority='Normal',
                    Subject='Inbound from +17124444744',
                    CallDurationInSeconds = 1234567
                ),
                new task(
                    callObject = 'xxxx-xxxx-xxxx8', 
                    Status='New',
                    Priority='Normal',
                    Subject='Outbound to +919810858255',
                    CallDurationInSeconds = 1234567
                )
                };
                    
                    
                    List<Task> listLeadTasks = new List<Task>{
                        new task(
                            callObject = 'xxxx-xxxx-xxxx4', 
                            Status='New--',
                            Priority='Normal',
                            Subject='Inbound from +17124444741',
                            CallDurationInSeconds = 1234567
                        )};
                            
                            
                            User u = new User(
                                ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
                                LastName = 'last',
                                Email = 'puser000@amamama.com',
                                Username = 'puser000@amamama.com' + System.currentTimeMillis(),
                                CompanyName = 'TEST',
                                phone='+919810858255',
                                Title = 'title',
                                Alias = 'alias',
                                TimeZoneSidKey = 'America/Los_Angeles',
                                EmailEncodingKey = 'UTF-8',
                                LanguageLocaleKey = 'en_US',
                                LocaleSidKey = 'en_US'
                            );
        
        
        Integer month = date.today().addDays(150).month();  
        Lead_Counter__c lc = new Lead_Counter__c(
            Dental_SMB_Group__c = 'test',       
            Dental_SMB_Group_Count__c = 344,
            Legal_SMB_Group__c        = '343',
            Legal_SMB_Group_Count__c  = 234,
            Month__c = month
        );
        
        
        List<Lead> leads = new List<Lead>{
            new Lead(
                LastName = 'John',
                Company = 'test c',
                Status = 'New',
                Segment__c = 'Channel',
                Industry__c = 'Dental',
                LeadSource = 'Web Lead',
                MobilePhone = '(712) 444-4741'
            ),  
                new Lead(
                    LastName = 'Mark',
                    Company = 'test c',
                    Status = 'New',
                    Segment__c = 'Channel',
                    Industry__c = 'Dental',
                    LeadSource = 'Web Lead',
                    Phone = '(712) 444-4742'
                    
                ),
                new Lead(
                    LastName = 'Player',
                    Company = 'test c',
                    Status = 'New',
                    Segment__c = 'Channel',
                    Industry__c = 'Dental',
                    LeadSource = 'Web Lead',
                    MobilePhone = '+17124444743'
                ),
                new Lead(
                    LastName = 'Henry',
                    Company = 'test c',
                    Status = 'New',
                    Segment__c = 'Channel',
                    Industry__c = 'Dental',
                    LeadSource = 'Web Lead',
                    Phone = '+17124444744'
                ),
                new Lead(
                    LastName = 'Henry',
                    Company = 'test c',
                    Status = 'New',
                    Segment__c = 'Channel',
                    Industry__c = 'Dental',
                    LeadSource = 'Web Lead',
                    Phone = ''
                )
                };
                    
                    System.runAs(u){
                        insert lc;
                        insert leadTasks;
                        insert leads;
                        try{
                            insert listLeadTasks;
                        }catch(exception e){
                            
                        }
                    }
        
    }
    
    static testmethod void testCase1(){
                
        ProcessOrphanActivities  M = new ProcessOrphanActivities();
        Database.executeBatch(M);
             
        BatchProcessUtil.sendErrorNotificationEmail('test', 'msg');
        
        Test.StartTest();
        
        ProcessOrphanActivitiesBatchScheduler sh1 = new ProcessOrphanActivitiesBatchScheduler();
        
        String sch = '0 0 23 * * ?'; system.schedule('Test Territory Check', sch, sh1); 
        
        Test.stopTest(); 
 
    }
    
}