/**
* Batch Process for Link orphan Activities.
*
* @author        : Shahbaz Khan
* @created       : 10 Sept 18
* @description   : Batch Process for Link orphan RC call logs
* @modified      : This batch job was restated against BIRDEYE-96719
**/        
global class ProcessOrphanActivities implements Database.Batchable<sObject>, Database.Stateful {
    
    
    global List<String> exception_List = new List<String>();
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        Date startDate;
        Date endDate;
        startDate = Date.valueOf(Master_Config__c.getinstance('Orphan_Process_Activity_Start_Date').FieldValue__c);
        endDate = Date.valueOf(Master_Config__c.getinstance('Orphan_Process_Activity_End_Date').FieldValue__c);
        String query = ' SELECT Id,whatid,Subject,WhoId,OwnerId,Internal_Call__c FROM Task WHERE ';
        query = BatchProcessUtil.initQuery(query, 'OrphanTask', 'Query');
        system.debug('::: query :: '+query);
        
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<Task> activitiesList){
        
        system.debug('@@@ Process execute activitiesList :: '+activitiesList);
        
        Map<String, Country_Code__c> countries = new Map<String, Country_Code__c>( Country_Code__c.getAll() );           
        System.debug(countries);
        
        // process each batch of records   
        Map<Id,String> phoneNumbers = new Map<Id, String>();
        Set<String> owners = new Set<String>();
        Map<String, String> PhoneNumbersWithCode = new Map<String, String>();
        
        for(Task tsk : activitiesList){        
            
            String phone = tsk.subject.substring(tsk.subject.indexOf('+'), tsk.subject.length());
            System.debug(':: phone :: '+phone);
            String onlyPhoneNumber = phone.replaceall('-','').replaceall(' ','');     
            onlyPhoneNumber= onlyPhoneNumber.replaceall('\\(','').replaceall('\\)',''); 
            System.debug(':: onlyPhoneNumber :: '+onlyPhoneNumber);
            for(Country_Code__c Country : countries.values()){
                if(String.isNotBlank(Country.Country_Code__c) && onlyPhoneNumber.startsWith(Country.Country_Code__c)){
                    onlyPhoneNumber = onlyPhoneNumber.removeStart(Country.Country_Code__c);
                } 
            }
            System.debug(':: onlyPhoneNumber length :: '+onlyPhoneNumber);
            if(onlyPhoneNumber.length()>7)
            {      
                owners.add(tsk.OwnerId);     
                phoneNumbers.put( tsk.Id, onlyPhoneNumber );            
                PhoneNumbersWithCode.put( phone, onlyPhoneNumber ); 
            }
            
        }
        System.debug(':: phoneNumbers :: '+phoneNumbers);
        System.debug(':: PhoneNumbersWithCode :: '+PhoneNumbersWithCode);
        Set<String> avoidContact = new Set<String>();
        Map<String, Id> leadToLink = new Map<String, Id>();
        Set<String> internalNumbs = new Set<String>();
        
        if(phoneNumbers.size()>0)
        {  //[select id,phone_formatted__c,mobilephone_formatted__c from user where isactive=true AND (Phone!=null OR  MobilePhone!=null)  AND (Phone_Formatted__c IN :PhoneNumbersWithCode.values() OR MobilePhone_Formatted__c IN :PhoneNumbersWithCode.values() OR Phone_Formatted__c IN :PhoneNumbersWithCode.keyset() OR MobilePhone_Formatted__c IN :PhoneNumbersWithCode.keyset())])
            
           /* for(User userObj : [select id,phone_formatted__c from user where isactive=true AND (Phone!=null OR  MobilePhone!=null)  AND (Phone_Formatted__c IN :PhoneNumbersWithCode.values() OR Phone_Formatted__c IN :PhoneNumbersWithCode.keyset())])
            {
                System.debug(':: user :: '+userObj);
                
                if(PhoneNumbersWithCode.values().contains(userObj.Phone_Formatted__c))
                {
                    internalNumbs.add(userObj.Phone_Formatted__c);    
                }
                
                if(PhoneNumbersWithCode.values().contains(userObj.MobilePhone_Formatted__c))
                {                    
                    internalNumbs.add(userObj.MobilePhone_Formatted__c);   
                }
                
                if(PhoneNumbersWithCode.containskey(userObj.Phone_Formatted__c))
                {
                    internalNumbs.add(userObj.Phone_Formatted__c); 
                }
                
                if(PhoneNumbersWithCode.containskey(userObj.MobilePhone_Formatted__c))
                {
                    internalNumbs.add(userObj.MobilePhone_Formatted__c);    
                }               
            }  */          
            
            for( Lead ld : [SELECT Id, OwnerId, Phone_Formatted__c, MobilePhone_Formatted__c FROM Lead WHERE OwnerId IN :owners AND isconverted=false AND ( Phone_Formatted__c IN :PhoneNumbersWithCode.values() OR MobilePhone_Formatted__c IN :PhoneNumbersWithCode.values() OR Phone_Formatted__c IN :PhoneNumbersWithCode.keyset() OR MobilePhone_Formatted__c IN :PhoneNumbersWithCode.keyset() ) ORDER BY Createddate DESC ] ){    
                
                System.debug(':: lead :: '+ld);
                String key = '';
                
                System.debug(':: ld.Phone_Formatted__c :: '+ld.Phone_Formatted__c);
                if(PhoneNumbersWithCode.values().contains(ld.Phone_Formatted__c)){
                    key = ld.Phone_Formatted__c;
                    key = key+';'+ld.OwnerId;  
                    System.debug(':: key :: '+key);
                    if( !(leadToLink.containsKey(key) || leadToLink.containsKey(key)) ){
                        leadToLink.put(key,ld.Id);
                    }
                }
                System.debug(leadToLink+':: leadToLink ld.MobilePhone_Formatted__c :: '+ld.MobilePhone_Formatted__c);
                if(PhoneNumbersWithCode.values().contains(ld.MobilePhone_Formatted__c)){
                    key = ld.MobilePhone_Formatted__c;
                    key = key+';'+ld.OwnerId;                
                    if( !(leadToLink.containsKey(key) || leadToLink.containsKey(key)) ){
                        leadToLink.put(key,ld.Id);
                    }
                }
                if(PhoneNumbersWithCode.containskey(ld.Phone_Formatted__c)){
                    avoidContact.add(ld.Phone_Formatted__c);
                    key = PhoneNumbersWithCode.get(ld.Phone_Formatted__c);
                    key = key+';'+ld.OwnerId;                
                    if( !(leadToLink.containsKey(key) || leadToLink.containsKey(key)) ){
                        leadToLink.put(key,ld.Id);
                    }
                }
                if(PhoneNumbersWithCode.containskey(ld.MobilePhone_Formatted__c)){
                    avoidContact.add(ld.MobilePhone_Formatted__c);
                    key = PhoneNumbersWithCode.get(ld.MobilePhone_Formatted__c);
                    key = key+';'+ld.OwnerId;                
                    if( !(leadToLink.containsKey(key) || leadToLink.containsKey(key)) ){
                        leadToLink.put(key,ld.Id);
                    }
                }
                
            }
            
            
            Map<String, Id> contactToLink = new Map<String, Id>();
            for(Contact cnct : [ SELECT Id, Phone_Formatted__c, MobilePhone_Formatted__c FROM Contact WHERE ( Phone_Formatted__c IN :PhoneNumbersWithCode.values() OR MobilePhone_Formatted__c IN :PhoneNumbersWithCode.values() OR Phone_Formatted__c IN :PhoneNumbersWithCode.keyset() OR MobilePhone_Formatted__c IN :PhoneNumbersWithCode.keyset() ) AND (Phone_Formatted__c NOT IN :avoidContact OR MobilePhone_Formatted__c NOT IN :avoidContact) ORDER BY LastActivityDate DESC ] ){
                String phone = '';
                if(PhoneNumbersWithCode.values().contains(cnct.Phone_Formatted__c)){
                    phone = cnct.Phone_Formatted__c;
                    if( ! (contactToLink.containsKey(Phone) || contactToLink.containsKey(Phone)) ){                
                        contactToLink.put(phone, cnct.Id);
                    } 
                }
                
                System.debug('::  cnct.MobilePhone_Formatted__c:: '+cnct.MobilePhone_Formatted__c);
                if(PhoneNumbersWithCode.values().contains(cnct.MobilePhone_Formatted__c)){
                    phone = cnct.MobilePhone_Formatted__c;
                    if( ! (contactToLink.containsKey(Phone) || contactToLink.containsKey(Phone)) ){                
                        contactToLink.put(phone, cnct.Id);
                    } 
                }
                System.debug(':: cnct.Phone_Formatted__c :: '+cnct.Phone_Formatted__c);
                System.debug(':: PhoneNumbersWithCode.containsKey(cnct.Phone_Formatted__c) :: '+PhoneNumbersWithCode.containsKey(cnct.Phone_Formatted__c));
                if(PhoneNumbersWithCode.containsKey(cnct.Phone_Formatted__c)){
                    avoidContact.add(cnct.Phone_Formatted__c);
                    phone = PhoneNumbersWithCode.get(cnct.Phone_Formatted__c );
                    if( ! (contactToLink.containsKey(Phone) || contactToLink.containsKey(Phone)) ){                
                        contactToLink.put(phone, cnct.Id);
                    } 
                }
                if(PhoneNumbersWithCode.containsKey(cnct.MobilePhone_Formatted__c)){
                    avoidContact.add(cnct.MobilePhone_Formatted__c);
                    phone = PhoneNumbersWithCode.get(cnct.MobilePhone_Formatted__c);
                    if( ! (contactToLink.containsKey(Phone) || contactToLink.containsKey(Phone)) ){                
                        contactToLink.put(phone, cnct.Id);
                    } 
                }
                
            }
            
            Map<String, Id> accountToLink = new Map<String, Id>();
            for(Account objAcc : [ SELECT Id, Phone_Formatted__c FROM Account WHERE ( Phone_Formatted__c IN :PhoneNumbersWithCode.values() OR Phone_Formatted__c IN :PhoneNumbersWithCode.keyset())  AND (Phone_Formatted__c NOT IN :avoidContact)  ORDER BY LastActivityDate DESC ] ){
                String phone = '';
                if(PhoneNumbersWithCode.values().contains(objAcc.Phone_Formatted__c)){
                    phone = objAcc.Phone_Formatted__c;
                    if( ! (accountToLink.containsKey(Phone) || accountToLink.containsKey(Phone)) ){                
                        accountToLink.put(phone, objAcc.Id);
                    } 
                }
                if(PhoneNumbersWithCode.containsKey(objAcc.Phone_Formatted__c)){
                    phone = PhoneNumbersWithCode.get(objAcc.Phone_Formatted__c );
                    if( ! (accountToLink.containsKey(Phone) || accountToLink.containsKey(Phone)) ){                
                        accountToLink.put(phone, objAcc.Id);
                    } 
                }
            }
            
            System.debug(':: accountToLink :: '+accountToLink);
            system.debug('===> -'+contactToLink);
            Map<id,Task> mapToUpdate = new Map<id,Task>();
            for(Task tsk : activitiesList){
                String phone = phoneNumbers.get(tsk.Id);
                
                String key = phone+';'+tsk.OwnerId;            
                if(leadToLink.containsKey( key )){
                    tsk.WhoId = leadToLink.get( key );
                }else if(contactToLink.containsKey( phone )){
                    tsk.WhoId = contactToLink.get( phone );
                }else if(accountToLink.containsKey( phone )){
                    tsk.WhatId = accountToLink.get( phone );
                }
                else if(internalNumbs.size()>0 && internalNumbs.contains(phone))
                {
                    tsk.Internal_Call__c=true;
                    tsk.Orphan_Processed__c=true;
                    mapToUpdate.put(tsk.id,tsk);
                }
                if(tsk.WhoId!=null || tsk.WhatId!=null){
                    tsk.Orphan_Processed__c = true;
                    mapToUpdate.put(tsk.id,tsk);
                }
                
            }
            
            
            try {
                
                System.debug(':: mapToUpdate : '+mapToUpdate);
                if(mapToUpdate.size() > 0){
                    Database.SaveResult[] SaveResultList = Database.update(mapToUpdate.values(),false);  
                
                for(integer i =0; i<mapToUpdate.size();i++){
                    String msg='';
                    If(!SaveResultList[i].isSuccess()){
                        msg += mapToUpdate.values().get(i).id + '\n'+'Error: "'; 
                        for(Database.Error err: SaveResultList[i].getErrors()){
                            msg += err.getmessage()+'"\n\n';
                        } 
                     }
                    if(msg!=''){
                        exception_List.add(msg);
                        Log.get().add(msg, 'ProcessOrphanActivities.execute', SaveResultList[i].getId());
                    }
                } 
            }               
                Log.get().publish();
            } 
            
            catch(Exception ex) 
            {
                batchProcessUtil.sendErrorNotificationEmail ('ProcessOrphanActivities.execute\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
                Log.get().publish(ex, 'ProcessOrphanActivities.execute');
            }
        }     
    }   
    
    global void finish(Database.BatchableContext BC) 
    {
        // execute any post-processing operations
        batchProcessUtil.sendErrorNotificationEmail ('ProcessOrphanActivities Batch', String.join(exception_List,'\n'));
    }  
}