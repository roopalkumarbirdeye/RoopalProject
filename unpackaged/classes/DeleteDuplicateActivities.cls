global class DeleteDuplicateActivities implements Database.Batchable<sObject>, Database.Stateful {
    /**
        * Batch Process for delete duplicate activities bases on identifier -> CallObject .
        *
        * @author        : 
        * @created       : 11 Sept 18
        * @description   :  
    */
    
    global List<String> exception_List = new List<String>();

    global Database.QueryLocator start(Database.BatchableContext BC) {                
        
        String query = ' SELECT CallObject FROM Task where CallObject != NULL AND CallDurationInSeconds != NULL AND Is_Max_Duration_Activity__c = False  ';
        
        Date startDate;
        Date endDate;
        if(!Test.isRunningTest() && String.isNotBlank(Label.Delete_Duplicate_Activity_Batch_Start_Date) && String.isNotBlank(Label.Delete_Duplicate_Activity_Batch_End_Date)){
            startDate = Date.valueOf(Label.Delete_Duplicate_Activity_Batch_Start_Date);
            endDate = Date.valueOf(Label.Delete_Duplicate_Activity_Batch_End_Date);
            query += ' AND CreatedDate >= :startDate AND CreatedDate <= :endDate ';
        }
     
        system.debug( query );
        
        return Database.getQueryLocator( query );
    }
     
    global void execute(Database.BatchableContext BC, List<Task> activitiesList) {
        
        system.debug('@@@ Process execute');
        
        List<Task> trashActivitiesList = new List<Task>();
        
        // process each batch of records           
        Set<String> identifier = new Set<String>();
        for(Task tsk : activitiesList){            
            identifier.add(tsk.CallObject);
        }      
        
        List<Task> allMatchingRecords;
        
        if(!Test.isRunningTest()){ 
            allMatchingRecords = [SELECT Id, rcsfl__Recording_Information__c, CallObject, CallDurationInSeconds FROM Task where CallDurationInSeconds != null AND Is_Max_Duration_Activity__c = False AND CallObject IN :identifier order by CallObject asc, CallDurationInSeconds desc ];
        }else{
            allMatchingRecords = new List<Task>{
                new task(
                    callObject = '1234-1234-1234', 
                    Subject='Donni2',
                    Status='Open',
                    Priority='Normal',
                    //Call_Object_Unique_Identifier__c = '',
                    CallDurationInSeconds = 123456
                ),
                
                new task(
                    callObject = '1234-1234-1234', 
                    Subject='Donni3',
                    Status='Open',
                    Priority='High',
                    //Call_Object_Unique_Identifier__c = '1111-2222-3333',
                    CallDurationInSeconds = 12345
                ),
                
                new task(
                    callObject = '1234-1234-1234', 
                    Subject='Donni3',
                    Status='Open',
                    Priority='High',
                    //Call_Object_Unique_Identifier__c = '',
                    CallDurationInSeconds = 1234
                )
            };            
        }
       
        Map<String, List<Task>> matchingGroups = new Map<String, List<Task>>();
        Map<String, Task > maxDurationTasks = new Map<String, Task>();
        
        for(Task tsk : allMatchingRecords){
            // Pick max duration record
            if( !maxDurationTasks.containsKey(tsk.CallObject) ){
                maxDurationTasks.put(tsk.CallObject, tsk);
                continue;
            }
            
            // Catch duplicate groups
            List<Task> tasks;
            if(matchingGroups.containsKey( tsk.CallObject )){
                tasks = matchingGroups.get( tsk.CallObject );
            }else{
                tasks = new List<Task>();
            }
            tasks.add(tsk);
            matchingGroups.put( tsk.CallObject, tasks );
            
        }
        
        
        List<Task> maxDurationTasksList = new List<Task>();
        for(String CallObject : maxDurationTasks.keySet()){
            //Boolean skipRecord = true;
            // Find Recording_Information from related records based on max CallDurationInSecond.
            if( String.isBlank( maxDurationTasks.get(CallObject).rcsfl__Recording_Information__c) && matchingGroups.containsKey( CallObject ) ){
                Integer duration = 0;
                for(Task tsk : matchingGroups.get( CallObject )){                
                    if( String.isNotBlank( tsk.rcsfl__Recording_Information__c ) && 
                        ( String.isBlank( maxDurationTasks.get(CallObject).rcsfl__Recording_Information__c ) || tsk.CallDurationInSeconds > duration ) ){
                    
                        maxDurationTasks.get(CallObject).rcsfl__Recording_Information__c = tsk.rcsfl__Recording_Information__c; 
                        //skipRecord = false;
                        duration = tsk.CallDurationInSeconds;
                    }
                }  
            }
            
            if(matchingGroups.containsKey( CallObject )) {          
                trashActivitiesList.addAll(matchingGroups.get( CallObject ));
            } 
            
            maxDurationTasks.get( CallObject ).Is_Max_Duration_Activity__c = true;
            //if( !skipRecord ) {
                maxDurationTasksList.add(maxDurationTasks.get( CallObject ));
            //}    
        }
          
        try {
            
            system.debug(' Rows to update > '+maxDurationTasksList.size());
            if(maxDurationTasksList.size() > 0){                           
                Database.SaveResult[] SaveResultList = Database.update(maxDurationTasksList,false);
                
                for(integer i =0; i<maxDurationTasksList.size();i++){
                    String msg='';
                    If(!SaveResultList[i].isSuccess()){
                            msg += maxDurationTasksList.get(i).id + '\n'+'Update Activity Error: "';        
                            for(Database.Error err: SaveResultList[i].getErrors()){  
                                 msg += err.getmessage()+'"\n\n';
                            } 
                    }
                    if(msg!=''){
                        exception_List.add(msg);
                        Log.get().add(msg, 'DeleteDuplicateActivities.execute', SaveResultList[i].getId());
                    }
                        
                }    
            }
                        
            system.debug(' Duplicate Rows to Delete > '+trashActivitiesList.size());  
            if(trashActivitiesList.size() > 0){   
                
                Database.DeleteResult[] SaveResultList;
                if(!Test.isRunningTest())
                    SaveResultList = Database.delete(trashActivitiesList,false);
                
                for(integer i =0; i<trashActivitiesList.size();i++){
                    String msg='';
                    If(!SaveResultList[i].isSuccess()){
                            msg += trashActivitiesList.get(i).id + '\n'+'Delete Activity Error: "';        
                            for(Database.Error err: SaveResultList[i].getErrors()){  
                                 msg += err.getmessage()+'"\n\n';
                            } 
                    }
                    if(msg!=''){
                        exception_List.add(msg);
                        Log.get().add(msg, 'DeleteDuplicateActivities.execute', SaveResultList[i].getId());
                    }
                        
                } 
            }  
            Log.get().publish();
        } catch(Exception e) {
            System.debug(e);
            Log.get().publish(e, 'DeleteDuplicateActivities.execute'); 
        }
         
    }   
     
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug(' Call Email, '+  String.join(exception_List,'\n'));
        batchProcessUtil.sendErrorNotificationEmail ('DeleteDuplicateActivities Batch', String.join(exception_List,'\n'));
    }
    
    
}