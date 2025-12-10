/*
* @Created Date:- 26th June 2018
* @Author : Naresh Kr. Saini
* @Description : This is Batch class is used to create new cases
* @Company : BirdEye
* @Name : Batch_BEConnectorCaseCreation
* Modified By : Om Shankar as part of BIRDEYE-77830
*/
public class Batch_BEConnectorCaseCreation implements Database.Batchable<sObject>,Database.stateful{
    
    String errors;
    //Date checkDt;
    Date dtToday;
    String Query;
    String caseSubquery;
    String businesshourId;
    String marketingUserId;
    List<String> exception_List = new List<String>();
    Set<String> onboardingPendingSet = new Set<String>{'In progress', 'Pending', 'Rescheduled', 'Scheduled', 'Reassigned to Sales'};
     Set<Id> processedParentIds = new Set<Id>(); //new code
                Map<Id, Case> CaseMap =new Map <Id , Case> (); //Parent id , Case
                
    
    public Batch_BEConnectorCaseCreation(){
        errors='Errors';    
        //checkDt=datetime.now().date().adddays(-7); 
        dtToday=datetime.now().dategmt(); 
        businesshourId=[Select id from BusinessHours where name='Support Team'].id;
        List<User> defaultUser = new List<User>();
        defaultUser = [Select Id, Name, Profile.Name from User where name = 'Marketing User' LIMIT 1];
        marketingUserId = defaultUser[0].Id;
    }    
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        String subQury = 'Select id, Status, Comments,Trigger_Detail__c from cases__r where ';
        subQury = BatchProcessUtil.initQuery(subQury, 'BECase', 'SubQuery');
        System.debug(':: subQury :: '+subQury);
        //BIRD-1526 - Create broken case
        String query = 'SELECT Id, Integration_Detail__r.Account__r.Integration_Type__c, Integration_Detail__r.Account__r.Parent.Integration_Type__c, Integration_Detail__r.Account__r.Parent.Onboard_Status__c,Integration_Detail__r.Account__r.Parent.Customer_Segment__c, Integration_Detail__r.Account__r.Parent.Birdeye_Entity__c, Integration_Detail__r.Updated_Integration_Status_30_days__c, Integration_Detail__r.Account__r.Updated_Integration_Status__c,  Integration_Detail__r.Account__r.Integration_Status__c, CreatedDate,Exception_Reason__c ,Integration_Detail__r.Account__r.Name,Integration_Detail__r.Account__r.AccountNumber,Integration_Detail__r.Name, Integration_Detail__r.Account__r.Segment__c,integration_Detail__r.Account__r.parentid,Integration_Detail__r.Override_Case_Creation_In_Days__c,Integration_Detail__r.Instant_Case__c,Exception_Start_Date_Time__c, Integration_Detail__c, Integration_Detail_Status__c, Last_Load_Date_Time__c, Trigger_Key__c, Trigger_Name__c, Trigger_Status__c, Trigger_Type__c,Integration_Detail__r.Case_Creation_Resume_Date__c, Integration_Detail__r.Authorized__c, Integration_Detail__r.Account__c, Integration_Detail__r.Status__c,Integration_Detail__r.CRM__r.Name, Integration_Detail__r.Integration_Type__c,Integration_Detail__r.Account__r.Customer_Segment__c, Integration_Detail__r.Account__r.Onboard_Status__c, Integration_Detail__r.Account__r.Onboard_Rep__c, Integration_Detail__r.Account__r.CC_Rep__c,Integration_Detail__r.Account__r.Birdeye_Entity__c,Integration_Detail__r.Account__r.Onboard_Rep__r.IsActive,Integration_Detail__r.Account__r.CC_Rep__r.IsActive, Integration_Detail__r.Account__r.Parent.Onboard_Rep__c, Integration_Detail__r.Account__r.Parent.Onboard_Rep__r.IsActive, Integration_Detail__r.Account__r.Parent.CC_Rep__c, Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive, Integration_Detail__r.Account__r.Parent.Integration_Status__c, (' + subQury + ') FROM Trigger_Detail__c WHERE ';
        query = BatchProcessUtil.initQuery(query, 'BECaseOuter', 'SubQuery');
        System.debug(':: query :: '+query);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Trigger_Detail__c> listTrigDetail){
        
        Set<Id> setAccid=new Set<Id>();
        List<Trigger_Detail__c> UpdateDetailList=new List<Trigger_Detail__c>();
        Map<Id,String> MapOfAccountDescription =new Map<Id,String>();
        Map <id, Case> MapCaseupdate = New Map<Id, Case>();
        List<Account> accountsToUpdate = new List<Account>();
        Set<String> accountIdsToUpdate = new Set<String>();
        //Date compareDt;
        Integer noOfDaysToCreateCase=0;
        try{
       //     System.debug(':: listTrigDetail :: '+listTrigDetail);
       //     System.debug(':: listTrigDetail size :: '+listTrigDetail.size());
            
            //BIRD-96595
            List<String> sgStopCreationStartDate = String.valueOf(System.Label.SGCaseCreationStopStartDate).split(';');
        	Date stopDateBegin = Date.newInstance(Integer.valueOf(sgStopCreationStartDate[0]),Integer.valueOf(sgStopCreationStartDate[1]), Integer.valueOf(sgStopCreationStartDate[2]));
            List<String> sgStopCreationStopDate = String.valueOf(System.Label.SGCaseCreationStopEndDate).split(';');
        	Date stopDateEnd = Date.newInstance(Integer.valueOf(sgStopCreationStopDate[0]),Integer.valueOf(sgStopCreationStopDate[1]), Integer.valueOf(sgStopCreationStopDate[2]));
            
            if(listTrigDetail != null && listTrigDetail.size()>0){
                List<Case> listCases = new List<Case>();
                List<Case> listNewCases = new List<Case>();
                List<Trigger_Detail__c> trgDetailList=new List<Trigger_Detail__c>();
               
                Set<id> parentidrecord  = New Set<id>();
                Map <id, List<Case>> MapAccountCase = New Map <id, List<Case>>();
                for(Trigger_Detail__c objTrig : listTrigDetail){
                    //BIRD-96595
                    if(System.Label.SGExceptionReason != null && objTrig.Exception_Reason__c == System.Label.SGExceptionReason && stopDateBegin <= dtToday && stopDateEnd >= dtToday){
                        continue;
                    }
                    if(objTrig.Integration_Detail__r.Account__r.parentid  !=null){
                        parentidrecord.add(objTrig.Integration_Detail__r.Account__r.parentid);
                    }
                }
                if (parentidrecord !=null && parentidrecord.size()>0){
                    List<Case> listCase = [Select id, status ,Description,accountid,Trigger_Detail__c from case where accountid in :parentidrecord and  isclosed = false  and  Origin = 'System generated' ];
                    
                    for (Case c: listCase){
                        if (!MapAccountCase.containsKey(c.AccountId)) {
                            // If not, create a new list and add the case to it
                            MapAccountCase.put(c.AccountId, new List<Case>{c});
                        } else {
                            // If yes, add the case to the existing list
                            MapAccountCase.get(c.AccountId).add(c);
                        }
                        
                    }
                }
                for(Trigger_Detail__c objTrig : listTrigDetail){
              //      System.debug(':: objTrig.Trigger_Type__c :: '+objTrig.Trigger_Type__c);
             //       System.debug(':: objTrig.Integration_Detail__r.Authorized__c :: '+objTrig.Integration_Detail__r.Authorized__c);
                    //BIRD-96595
                    if(System.Label.SGExceptionReason != null && objTrig.Exception_Reason__c == System.Label.SGExceptionReason && stopDateBegin <= dtToday && stopDateEnd >= dtToday){
                        continue;
                    }
                    if(objTrig.Integration_Detail__r.Instant_Case__c){
                        noOfDaysToCreateCase = 0;
                    }
                    else{
                        if(objTrig.Integration_Detail__r.Override_Case_Creation_In_Days__c!=null ){
                            
                            noOfDaysToCreateCase=Integer.valueOf(objTrig.Integration_Detail__r.Override_Case_Creation_In_Days__c);
                            //compareDt=datetime.now().date().adddays(-noOfDaysToCreateCase);
                        }
                        else{
                            //compareDt=datetime.now().date().adddays(-5);
                            noOfDaysToCreateCase=Integer.valueOf(5);
                        }
                    }
                    
                    
                    if(objTrig.Trigger_Type__c == 'Pull' || objTrig.Trigger_Type__c == 'Push' ){                        
                        //Case Creation Logic
              //          System.debug('Parentcase'+objTrig.Integration_Detail__r.Account__r.parentid);
                        if((objTrig.Integration_Detail__r.Authorized__c == 'NA' || objTrig.Integration_Detail__r.Authorized__c == 'Yes') && ( (objTrig.Exception_Start_Date_Time__c != null && nextBusinessDay(objTrig.Exception_Start_Date_Time__c,noOfDaysToCreateCase) <= dtToday)))
                        {
                       System.debug('Case00'+objTrig.Integration_Detail__r.id);
                            if(objTrig.Integration_Detail__r.Account__r.Segment__c=='Channel' && objTrig.Integration_Detail__r.CRM__r.Name=='Zapier'){
                                trgDetailList.add(objTrig);
                            }
                            else{
                                 System.debug('Case02'+objTrig.Integration_Detail__r.id);
                                
                  //              System.debug('Parentcase1'+objTrig.Integration_Detail__r.Account__r.parentid);
                                if(objTrig.cases__r.size() > 0 && (objTrig.Integration_Detail__r.Account__r.parentid ==null))
                                {
                                    
                                    listNewCases = updateOpenCases(objTrig);
                                    if(listNewCases != null && listNewCases.size() >0)
                                        listCases.addAll(listNewCases);
                                    
                                }
                                else
                                {
                     //               System.debug('Create Case');
                                    //BIRD-1526 - Create broken case
                                    if (objTrig.Integration_Detail__r.Account__r.parentid !=null){
                                        
                                        if (!processedParentIds.contains(objTrig.Integration_Detail__r.Account__r.parentid )) {
                                            Case caserec =new Case();
                                             System.debug('Case03'+objTrig.Integration_Detail__r.id);
                                            boolean checkchildaccountduplicate =checklocationidOpenCase(objTrig.Integration_Detail__r.Account__r.parentid, objTrig.Id ,MapAccountCase);
                                            if (checkchildaccountduplicate ){
                                                //BIRD-28983
                                                Boolean createCase = false;
                                                if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Business workflow / False Positives') {
                                                    if(objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c != null && objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c <= dtToday){
                                                        createCase = true;
                                                        if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                            Account acc = new Account();
                                                            acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                            acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                            accountsToUpdate.add(acc);
                                                            accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                        }
                                                        
                                                    }
                                                    
                                                }
                                                else if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Cancellation' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Onboarding' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'POC Unavailable'){ 
                                                    if(objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c != null && objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c <= dtToday){
                                                        createCase = true;
                                                        if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                            Account acc = new Account();
                                                            acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                            acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                            accountsToUpdate.add(acc);
                                                            accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                        }
                                                        
                                                    }
                                                }
                                                else{
                                                    createCase = true;
                                                }
                                                if(createCase == true){
                                                    caserec = createBECaseParentAccount(objTrig);
                                                    CaseMap.put(objTrig.Integration_Detail__r.Account__r.parentid, Caserec);
                                                    
                                                    
                                                    processedParentIds.add(objTrig.Integration_Detail__r.Account__r.parentid ); 

                                                }
                                                 
                                            }
                                        }
                                        else if (processedParentIds.contains(objTrig.Integration_Detail__r.Account__r.parentid)){
                                            if ( CaseMap != null && CaseMap.get(objTrig.Integration_Detail__r.Account__r.parentid) !=null){
                                                Case caserec =new Case();
                                                boolean checkchildaccountduplicate =checklocationidOpenCase(objTrig.Integration_Detail__r.Account__r.parentid, objTrig.Id,MapAccountCase);
                                                if (checkchildaccountduplicate ){
                                                    //BIRD-28983
                                                    Boolean createCase = false;
                                                    if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Business workflow / False Positives') {
                                                        if(objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c != null && objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c <= dtToday){
                                                            createCase = true;
                                                            if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                                Account acc = new Account();
                                                                acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                                acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                                accountsToUpdate.add(acc);
                                                                accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                            }
                                                        }
                                                        
                                                    }
                                                    else if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Cancellation' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Onboarding' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'POC Unavailable'){ 
                                                        if(objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c != null && objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c <= dtToday){
                                                            createCase = true;
                                                            if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                                Account acc = new Account();
                                                                acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                                acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                                accountsToUpdate.add(acc);
                                                                accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                            }
                                                        }
                                                    }
                                                    else{
                                                        createCase = true;
                                                    }

                                                    if(createCase == true){
                                                        caserec=  updateBECaseParentAccount(ObjTrig,CaseMap.get(objTrig.Integration_Detail__r.Account__r.parentid) );
                                                        CaseMap.put(objTrig.Integration_Detail__r.Account__r.parentid, Caserec);

                                                    }
                                                }
                                            }
                                            
                                            
                                        }
                                        
                                        
                                    }
                                    else {
                                        //BIRD-28983
                                        Boolean createCase = false;
                                        if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Business workflow / False Positives') {
                                            if(objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c != null && objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c <= dtToday){
                                                createCase = true;
                                                if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                    Account acc = new Account();
                                                    acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                    acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                    accountsToUpdate.add(acc);
                                                    accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                }
                                                
                                            }
                                            
                                        }
                                        else if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Cancellation' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Onboarding' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'POC Unavailable'){ 
                                            if(objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c != null && objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c <= dtToday){
                                                createCase = true;
                                                if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                    Account acc = new Account();
                                                    acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                    acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                    accountsToUpdate.add(acc);
                                                    accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                }
                                            }
                                        }
                                        else{
                                            createCase = true;
                                        }

                                        if(createCase == true){
                                            listNewCases = createBECase(objTrig);
                                            if(listNewCases != null && listNewCases.size() >0)
                                                listCases.addAll(listNewCases);

                                        }
                                    }
                                }
                            }
                            
                        }
                        else if(objTrig.Integration_Detail__r.Authorized__c == 'No' && 
                                ((objTrig.Last_Load_Date_Time__c != null) || 
                                 objTrig.Last_Load_Date_Time__c == null && nextBusinessDay(objTrig.CreatedDate,noOfDaysToCreateCase) <= dtToday)){
                                     
                                     if(objTrig.Integration_Detail__r.Account__r.Segment__c=='Channel' && objTrig.Integration_Detail__r.CRM__r.Name=='Zapier'){
                                         trgDetailList.add(objTrig);
                                         
                                     } 
                                     
                                     else{
                       //                  System.debug('Parentcase2'+objTrig.Integration_Detail__r.Account__r.parentid);
                                         if(objTrig.cases__r.size() > 0){
                                             listNewCases = updateOpenCases(objTrig);
                                             if(listNewCases != null && listNewCases.size() >0)
                                                 listCases.addAll(listNewCases);
                                         }
                                         else{
                          //                   System.debug('Create Case');
                                             //BIRD-1526 - Create broken case
                                             if (objTrig.Integration_Detail__r.Account__r.parentid !=null){
                                                 if (!processedParentIds.contains(objTrig.Integration_Detail__r.Account__r.parentid )) {
                                                     Case caserec =new Case();
                                                     boolean checkchildaccountduplicate =checklocationidOpenCase(objTrig.Integration_Detail__r.Account__r.parentid, objTrig.Id ,MapAccountCase);
                                                     if (checkchildaccountduplicate ){
                                                        //BIRD-28983
                                                        Boolean createCase = false;
                                                        if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Business workflow / False Positives') {
                                                            if(objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c != null && objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c <= dtToday){
                                                                createCase = true;
                                                                if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                                    Account acc = new Account();
                                                                    acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                                    acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                                    accountsToUpdate.add(acc);
                                                                    accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                                }
                                                            }
                                                            
                                                        }
                                                        else if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Cancellation' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Onboarding' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'POC Unavailable'){ 
                                                            if(objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c != null && objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c <= dtToday){
                                                                createCase = true;
                                                                if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                                    Account acc = new Account();
                                                                    acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                                    acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                                    accountsToUpdate.add(acc);
                                                                    accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                                }
                                                            }
                                                        }
                                                        else{
                                                            createCase = true;
                                                        }

                                                        if(createCase == true){
                                                            caserec = createBECaseParentAccount(objTrig);
                                                            CaseMap.put(objTrig.Integration_Detail__r.Account__r.parentid, Caserec);
                                                         
                                                         
                                                            processedParentIds.add(objTrig.Integration_Detail__r.Account__r.parentid );

                                                        }

                                                           
                                                     }
                                                 }
                                                 else if (processedParentIds.contains(objTrig.Integration_Detail__r.Account__r.parentid)){
                                                     if ( CaseMap != null && CaseMap.get(objTrig.Integration_Detail__r.Account__r.parentid) !=null){
                                                         Case caserec =new Case();
                                                         boolean checkchildaccountduplicate =checklocationidOpenCase(objTrig.Integration_Detail__r.Account__r.parentid, objTrig.Id ,MapAccountCase);
                                                         if (checkchildaccountduplicate ){
                                                            //BIRD-28983
                                                            Boolean createCase = false;
                                                            if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Business workflow / False Positives') {
                                                                if(objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c != null && objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c <= dtToday){
                                                                    createCase = true;
                                                                    if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                                        Account acc = new Account(); acc.Id = objTrig.Integration_Detail__r.Account__c; acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;  accountsToUpdate.add(acc);
                                                                  accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                                    }
                                                                }
                                                                
                                                            }
                                                            else if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Cancellation' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Onboarding' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'POC Unavailable'){ 
                                                                if(objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c != null && objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c <= dtToday){
                                                                    createCase = true;
                                                                    if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                                        Account acc = new Account();     acc.Id = objTrig.Integration_Detail__r.Account__c; acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;   accountsToUpdate.add(acc);     accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                                    }
                                                                }
                                                            }
                                                            else{
                                                                createCase = true;
                                                            }
                                                            
                                                            if(createCase == true){
                                                                caserec=  updateBECaseParentAccount(ObjTrig,CaseMap.get(objTrig.Integration_Detail__r.Account__r.parentid) );
                                                                CaseMap.put(objTrig.Integration_Detail__r.Account__r.parentid, Caserec);

                                                            }
                                                             
                                                         }
                                                     }
                                                     
                                                 }
                                                 
                                                 
                                             }
                                             else {

                                                //BIRD-28983
                                                Boolean createCase = false;
                                                if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Business workflow / False Positives') {
                                                    if(objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c != null && objTrig.Integration_Detail__r.Case_Creation_Resume_Date__c <= dtToday){
                                                        createCase = true;
                                                        if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                            Account acc = new Account();
                                                            acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                            acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                            accountsToUpdate.add(acc);
                                                            accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                        }
                                                    }
                                                    
                                                }
                                                else if(objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Cancellation' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'Ongoing Onboarding' || objTrig.Integration_Detail__r.Account__r.Updated_Integration_Status__c == 'POC Unavailable'){ 
                                                    if(objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c != null && objTrig.Integration_Detail__r.Updated_Integration_Status_30_days__c <= dtToday){
                                                        createCase = true;
                                                        if(!accountIdsToUpdate.contains(objTrig.Integration_Detail__r.Account__c)){
                                                            Account acc = new Account();
                                                            acc.Id = objTrig.Integration_Detail__r.Account__c;
                                                            acc.Updated_Integration_Status__c = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
                                                            accountsToUpdate.add(acc);
                                                            accountIdsToUpdate.add(objTrig.Integration_Detail__r.Account__c);
                                                        }
                                                    } 
                                                }
                                                else{
                                                    createCase = true;
                                                }
                                                
                                                if(createCase == true){
                                                    listNewCases = createBECase(objTrig);
                                                    if(listNewCases != null && listNewCases.size() >0)
                                                     listCases.addAll(listNewCases);

                                                }
                                                 
                                             }
                                             
                                         }                                     }
                                 }                    
                    }
                }
                
                
                //update
                If (CaseMap !=null && CaseMap.size()>0){
                    
                    for ( Case casevalue : CaseMap.values() ){
                        //  if (checkMutipleCase (casevalue.AccountId,casevalue)){
                        listNewCases.add(casevalue);
                        //  }
                        
                    }
                }
                
                if(listNewCases != null && listNewCases.size() >0){
                    listCases.addAll(listNewCases);
                }
                System.debug(':: listCases :: '+listCases);
                
                if(listCases != null && listCases.size() >0){
                    for ( Case  c :listCases ){
                        if(C.Trigger_Detail__c != null) MapCaseupdate.put(C.Trigger_Detail__c, c); 
                    }
                    Database.upsert(MapCaseupdate.values());
                    // Database.upsert(listCases);
                }
                
       //         System.debug('For Loop trgDetailList List of trgDetailList-->'+trgDetailList.size());
                //Date compareDt1;
                Integer noOfDays=0;
                for(Trigger_Detail__c obj:trgDetailList){
                    if(obj.Integration_Detail__r.Override_Case_Creation_In_Days__c!=null ){
                        
                        noOfDays=Integer.valueOf(obj.Integration_Detail__r.Override_Case_Creation_In_Days__c);
                        //compareDt1=datetime.now().date().adddays(-noOfDays);
                    }else{noOfDays=Integer.valueOf(5);
                    }
                    obj.Email_Send_Date__c=Date.today();
                  
                     if(obj.Integration_Detail__r.Authorized__c == 'No'){
                        obj.Issue_Description__c= 'The active integration got unauthorised.';
                    } 
                    
                    else if(obj.Last_Load_Date_Time__c<>null && nextBusinessDay(obj.Last_Load_Date_Time__c,noOfDays) <= dtToday){
                        
                        obj.Issue_Description__c= 'No checkins detected for last '+ string.valueOf(noOfDays) +' days.'+ (obj.Exception_Reason__c != null?('\n Exception Reason: \n' + obj.Exception_Reason__c):'');
                    }
                    
                    else if(obj.Exception_Start_Date_Time__c<>null && nextBusinessDay(obj.Exception_Start_Date_Time__c,noOfDays) <= dtToday){
                        obj.Issue_Description__c= 'An integration failure occurred and is unresolved for last '+string.valueOf(noOfDays)+' days.'+ (obj.Exception_Reason__c != null?('\n Exception Reason: \n' + obj.Exception_Reason__c):'');
                    }
                    
                    UpdateDetailList.add(obj);
                    
                }
                
                if(UpdateDetailList!= null && UpdateDetailList.size() >0){   update UpdateDetailList;
                }

                if(accountsToUpdate.size() > 0){     update accountsToUpdate;
                }
                
            }
            Log.get().publish(); 
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_BEConnectorCaseCreation.execute');
        }
        
    }
    
    public void finish(Database.BatchableContext BC){
        
        // execute any post-processing operations
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_BEConnectorCaseCreation', String.join(exception_List,'\n'));    
        }
    }
    
    private List<Case> createBECase(Trigger_Detail__c objTrig){
  //      System.debug(':: createBECase objTrig :: '+objTrig);
        List<Case> listCaseCreate = new List<Case>();
        Case objCase = new Case();
        //Date compareDt;
        Integer noOfDaysToCreateCase=0;
        try{
            if(objTrig != null){
                if(objTrig.Integration_Detail__r.Override_Case_Creation_In_Days__c!=null ){
                    
                    noOfDaysToCreateCase=Integer.valueOf(objTrig.Integration_Detail__r.Override_Case_Creation_In_Days__c);
                    //compareDt=datetime.now().date().adddays(-noOfDaysToCreateCase);
                }else{
                    //compareDt=datetime.now().date().adddays(-5);
                    noOfDaysToCreateCase=Integer.valueOf(5);
                }
                objCase.Trigger_Detail__c = objTrig.Id;
                objCase.Integration_Detail__c = objTrig.Integration_Detail__c;
                objCase.AccountId = objTrig.Integration_Detail__r.Account__c;
                objCase.Status = 'New';
                objCase.Origin = 'System generated';
                objCase.Type = 'Support';
                objCase.Case_Reason_dependent__c = 'Product';
                objCase.Modules__c = 'Integrations';
                objCase = getCaseOwnerId(objTrig,objCase);
                //BIRDEYE-123110
                /*if(marketingUserId != null){
                    objCase.OwnerId = marketingUserId;
                }*/                
                //objCase.OwnerId = Label.Integration_Failure_Case_Queue;
                  System.debug('createBECase SD0');
                System.debug('createBECase SD0Integration_Type__c'+objTrig.Integration_Detail__r.Integration_Type__c);
                System.debug('createBECase SD0Integration_Status__c'+objTrig.Integration_Detail__r.Account__r.Integration_Status__c);
              
                if((objTrig.Integration_Detail__r.Integration_Type__c == 'BirdEye - SFTP' || objTrig.Integration_Detail__r.Integration_Type__c == 'BirdEye - API') &&  objTrig.Integration_Detail__r.Account__r.Integration_Status__c =='Not Working'){
                      System.debug('createBECase SD');
                        String exceptionReason='';
                String locationId =''; String triggerid ='';    DateTime lastCheckIn;  String lastCheckIn2='';   datetime ExceptionStartDateTime2 ;
                if (objTrig.Integration_Detail__r.Account__r.AccountNumber !=null){   locationId = objTrig.Integration_Detail__r.Account__r.AccountNumber;
                }
                String  locationName  = objTrig.Integration_Detail__r.Account__r.name; 
                if (objTrig.Exception_Reason__c !=null){
                    exceptionReason =objTrig.Exception_Reason__c;
                }
               // Datetime exceptionStartDateTime =objTrig.Exception_Start_Date_Time__c;
                if (objTrig.Id !=null){
                    triggerid =objTrig.Id;
                }
                String  triggerName =objTrig.Trigger_Name__c; String integrationDetailName =objTrig.Integration_Detail__r.name;
                if (objTrig.Last_Load_Date_Time__c !=null){
                    lastCheckIn =objTrig.Last_Load_Date_Time__c; lastCheckIn2 =lastCheckIn.format();
                }
                 if (objTrig.Exception_Start_Date_Time__c !=null){
                 ExceptionStartDateTime2 =objTrig.Exception_Start_Date_Time__c; 
                 }
                      
                   String description =  'Location ID: ' + locationId + '\n' +  'Location Name: ' + locationName + '\n' +  'Exception Reason: ' + exceptionReason + '\n' +     'Trigger ID: ' + triggerid + '\n'+   'Exception Start Date/Time: ' + ExceptionStartDateTime2 + '\n'+'Last check-in: ' + lastCheckIn2 + '\n';
                        objCase.Description = description;
                    }
                else if(objTrig.Integration_Detail__r.Authorized__c == 'No'){
                    objCase.Description = 'The active integration got unauthorised.';
                }                
                else if(objTrig.Last_Load_Date_Time__c<>null && nextBusinessDay(objTrig.Last_Load_Date_Time__c,noOfDaysToCreateCase) <= dtToday){
                    
                    objCase.Description = 'No checkins detected for last '+ string.valueOf(noOfDaysToCreateCase) +' days.'+ (objTrig.Exception_Reason__c != null?('\n Exception Reason: \n' + objTrig.Exception_Reason__c):'');
                }
                else if(objTrig.Exception_Start_Date_Time__c<>null && nextBusinessDay(objTrig.Exception_Start_Date_Time__c,noOfDaysToCreateCase) <= dtToday){
                    
                    objCase.Description = 'An integration failure occurred and is unresolved for last '+ string.valueOf(noOfDaysToCreateCase) +' days.'+ (objTrig.Exception_Reason__c != null?('\n Exception Reason: \n' + objTrig.Exception_Reason__c):'');
                }
                // Change for BIRD-12065
                if((objTrig.Integration_Detail__r.Integration_Type__c == 'BirdEye - SFTP' || objTrig.Integration_Detail__r.Integration_Type__c == 'BirdEye - API') &&  objTrig.Integration_Detail__r.Account__r.Integration_Status__c =='Not Working'){}
                else {
                    if(objTrig.Integration_Detail__r.Instant_Case__c) {
                        objCase.Description = objTrig.Exception_Reason__c;
                    }
                }
				
                if(objCase.Description.length() > 3200){
                    objCase.Description = objCase.Description.left(3197)+'...';
                }
                // Change for BIRD-12065
                
                Map<string,Integration_Failure_Module_Mapping__c> mapTypeModule = Integration_Failure_Module_Mapping__c.getAll();
                
                if(mapTypeModule<>null && mapTypeModule.ContainsKey(objTrig.Integration_Detail__r.Integration_Type__c)){
                    objCase.Sub_module__c = mapTypeModule.get(objTrig.Integration_Detail__r.Integration_Type__c).module__c;   objCase.Subject = 'Issue encountered with '+ mapTypeModule.get(objTrig.Integration_Detail__r.Integration_Type__c).module__c+' based Integration';
                }else{
                    objCase.Sub_module__c = 'Native';
                    objCase.Subject = 'Issue encountered with '+ objTrig.Integration_Detail__r.Integration_Type__c +' based Integration';
                }
                
                //BIRDEYE-123110
                Database.DMLOptions dmo = new Database.DMLOptions();
                dmo.AssignmentRuleHeader.useDefaultRule = true;
                objCase.setOptions(dmo);
                
                if(objCase != null)
                    listCaseCreate.add(objCase);
            }
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());  Log.get().add(ex, 'Batch_BEConnectorCaseCreation.createBECase');
        }
        
        return listCaseCreate;
    }
    
    //  BIRD-1526 - Create broken case
    private Case createBECaseParentAccount(Trigger_Detail__c objTrig){
  //      System.debug(':: createBECaseParentAccount objTrig :: '+objTrig);
        List<Case> listCaseCreate = new List<Case>();
        Case objCase = new Case();
        //Date compareDt;
        Integer noOfDaysToCreateCase=0;
        try{
            if(objTrig != null){
                if(objTrig.Integration_Detail__r.Override_Case_Creation_In_Days__c!=null ){
                    
                    noOfDaysToCreateCase=Integer.valueOf(objTrig.Integration_Detail__r.Override_Case_Creation_In_Days__c);
                    //compareDt=datetime.now().date().adddays(-noOfDaysToCreateCase);
                }else{
                    //compareDt=datetime.now().date().adddays(-5);
                    noOfDaysToCreateCase=Integer.valueOf(5);
                }
                objCase.Trigger_Detail__c = objTrig.Id;
                objCase.Integration_Detail__c = objTrig.Integration_Detail__c;
                objCase.AccountId = objTrig.Integration_Detail__r.Account__r.parentid ;
                objCase.Status = 'New';
                objCase.Origin = 'System generated';
                objCase.Type = 'Support';
                objCase.Case_Reason_dependent__c = 'Product';
                objCase.Modules__c = 'Integrations';
                objCase = getCaseOwnerId(objTrig,objCase);
                //BIRDEYE-123110
                /*if(marketingUserId != null){
                    objCase.OwnerId = marketingUserId;
                }*/
                //objCase.OwnerId = Label.Integration_Failure_Case_Queue;
                String exceptionReason='';
                String locationId ='';
                String triggerid ='';
                DateTime lastCheckIn;
                String lastCheckIn2='';
                if (objTrig.Integration_Detail__r.Account__r.AccountNumber !=null){
                    locationId = objTrig.Integration_Detail__r.Account__r.AccountNumber;
                }
                String  locationName  = objTrig.Integration_Detail__r.Account__r.name; 
                if (objTrig.Exception_Reason__c !=null){
                    exceptionReason =objTrig.Exception_Reason__c;
                }
                Datetime exceptionStartDateTime =ObjTrig.Exception_Start_Date_Time__c;
                if (objTrig.Id !=null){
                    triggerid =Objtrig.Id;
                }
                String  triggerName =Objtrig.Trigger_Name__c;
                String integrationDetailName =objTrig.Integration_Detail__r.name;
                if (ObjTrig.Last_Load_Date_Time__c !=null){
                    lastCheckIn =ObjTrig.Last_Load_Date_Time__c;
                    lastCheckIn2 =lastCheckIn.format();
                }
                String possibleSolution ='';  
                String description =  'Location ID: ' + locationId + '\n' +
                    'Location Name: ' + locationName + '\n' +
                    'Exception Reason: ' + exceptionReason + '\n' +
                    'Trigger Name: ' + triggerName + '\n' +
                    'Trigger ID: ' + triggerid + '\n'+
                    'Last check-in: ' + lastCheckIn2 + '\n' +
                    'Possible Solution: ' + possibleSolution + '\n';
                
                if(description.length() > 3200){
                    objCase.Description = description.left(3197)+'...';
                }else{
                    ObjCase.Description = description;
                }
                
                
                Map<string,Integration_Failure_Module_Mapping__c> mapTypeModule = Integration_Failure_Module_Mapping__c.getAll();
                
                if(mapTypeModule<>null && mapTypeModule.ContainsKey(objTrig.Integration_Detail__r.Integration_Type__c)){
                    objCase.Sub_module__c = mapTypeModule.get(objTrig.Integration_Detail__r.Integration_Type__c).module__c;  objCase.Subject = 'Issue encountered with '+ mapTypeModule.get(objTrig.Integration_Detail__r.Integration_Type__c).module__c+' based Integration';
                }else{
                    objCase.Sub_module__c = 'Native';
                    objCase.Subject = 'Issue encountered with '+ objTrig.Integration_Detail__r.Integration_Type__c +' based Integration';
                }
                
                //BIRDEYE-123110
                Database.DMLOptions dmo = new Database.DMLOptions();
                dmo.AssignmentRuleHeader.useDefaultRule = true;
                objCase.setOptions(dmo);
                
                if(objCase != null)
                    listCaseCreate.add(objCase);
            }
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().add(ex, 'Batch_BEConnectorCaseCreation.createBECaseParentAccount');
        }
        
        return objCase;
    }
    
    // BIRD-1526 - Create broken case
    private Case updateBECaseParentAccount(Trigger_Detail__c objTrig, Case casRec){
        List<Case> listCaseCreate = new List<Case>();
        Case objCase = casRec;
        try{
            String exceptionReason='';
            String locationId ='';
            String  triggerid ='';
            Datetime lastCheckIn ;
            String lastCheckIn2='';
            if (objTrig.Integration_Detail__r.Account__r.AccountNumber !=null){locationId = objTrig.Integration_Detail__r.Account__r.AccountNumber;}
            String  locationName  = objTrig.Integration_Detail__r.Account__r.name; 
            if (objTrig.Exception_Reason__c !=null){   exceptionReason =objTrig.Exception_Reason__c;    }
            Datetime exceptionStartDateTime =ObjTrig.Exception_Start_Date_Time__c;
            if (objTrig.Id !=null){
                
                triggerid =Objtrig.Id;
            }
            String  triggerName =Objtrig.Trigger_Name__c;
            String integrationDetailName =objTrig.Integration_Detail__r.name;
            if (ObjTrig.Last_Load_Date_Time__c !=null){
                lastCheckIn =ObjTrig.Last_Load_Date_Time__c;
                lastCheckIn2 =lastCheckIn.format();
            }
            String possibleSolution ='';  
            String description = ObjCase.Description + '\n'+ 'Location ID: ' + locationId + '\n' +
                'Location Name: ' + locationName + '\n' +
                'Exception Reason: ' + exceptionReason + '\n' +
                'Trigger Name: ' + triggerName + '\n' +
                'Trigger ID: ' + triggerid + '\n'+
                'Last check-in: ' + lastCheckIn2 + '\n' +
                'Possible Solution: ' + possibleSolution + '\n';
            
            
            if(description.length() > 3200){
                objCase.Description = description.left(3197)+'...';
            }else{
                ObjCase.Description = description;
            }
            
            //BIRDEYE-123110
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.AssignmentRuleHeader.useDefaultRule = true;
            objCase.setOptions(dmo);
            
            if(objCase != null){
                listCaseCreate.add(objCase);
            }
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().add(ex, 'Batch_BEConnectorCaseCreation.updateBECaseParentAccount');
        }
        
        return objCase;
    }
    
    private List<Case> updateOpenCases(Trigger_Detail__c objTrig){
        
        List<Case> listCase = new List<Case>();
        try{
            for(Case ca : objTrig.cases__r){
                if(ca.Status == 'Resolved'){
                    ca.Status = 'In Support'; ca.Comments = Label.Integration_Case_Move_Back; listCase.add(ca);
                }
            }
        }catch(Exception e){ Log.get().add(e, 'Batch_BEConnectorCaseCreation.updateOpenCases');}
        
        return listCase;
    }
    
    /*private boolean checkMutipleCase(id acc,Case CaseRec){
boolean checkmutiplecase =true;
system.debug('checkmutiplecase1'+checkmutiplecase);
List<Case> listCase = [Select id, status ,Description,Trigger_Detail__c from case where accountid =:acc and  isclosed = false  and  Origin = 'System generated'];
try{
for(Case ca : listCase){
String Description =ca.Description;
if (Description.contains('Trigger ID:')){
if(CaseRec.Description== ca.Description){
system.debug('checkmutiplecase2'+checkmutiplecase);
checkmutiplecase =false;
Break;
}
}

}
}catch(Exception e){}

return checkmutiplecase;
} */
    private boolean checklocationidOpenCase (id Parentacc,Id Locationidofchild, Map<id, List<Case> > CaseRecparentMap){
        boolean checkmutiplecase =false;
  //      system.debug('checkmutiplecase1'+checkmutiplecase);
        List<id> locationIds = new List<Id>();
 //       system.debug('Locationidofchild2'+Locationidofchild);
        try{
            if (CaseRecparentMap.get(parentacc) !=null){
                for(Case ca : CaseRecparentMap.get(parentacc)){
                    
                    String Description =ca.Description != null ? ca.Description:'';
                    if (Description != null && Description.contains('Trigger ID:')){
                        Pattern mypattern = Pattern.compile('Trigger ID: ([a-zA-Z0-9]+)'); Matcher matcher = mypattern.matcher(description);
                        
                        
                        
                        while (matcher.find()) {
                            String locationId = matcher.group(1); locationIds.add(locationId);
                        }
                        
           //             System.debug('List of Location IDs: ' + locationIds);
                        
                    }
                }
                if(!locationIds.contains(Locationidofchild)){  checkmutiplecase =true;  }
                
                
                
                
            }
            else if (CaseRecparentMap.get(parentacc) ==null) {
                checkmutiplecase =true;
            }
        }catch(Exception e){Log.get().add(e, 'Batch_BEConnectorCaseCreation.checklocationidOpenCase'); }
        
        return checkmutiplecase;
    }
    
    private date nextBusinessDay(DateTime inputtime,Integer inputDays){
        Datetime nextStart = BusinessHours.nextStartDate(businesshourId, inputtime.adddays(inputDays));
        return nextStart.date();
    }
    
    private Case getCaseOwnerId(Trigger_Detail__c objTrig, Case objCase){
        String caseOwnerId;
        String ccRep;
        String onboardRep;
        boolean autoAssignment = true;
        String onBoardStatus = '' ;
        String integrationType = '';
        String customerSegment = '';
        String birdeyeEntity = '';
        String integrationStatus= '';
        
        if(objTrig.integration_Detail__r.Account__r.parentid != null){
            integrationType = objTrig.Integration_Detail__r.Integration_Type__c;
            onBoardStatus = objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Status__c;
            customerSegment = objTrig.Integration_Detail__r.Account__r.Parent.Customer_Segment__c;
            birdeyeEntity = objTrig.Integration_Detail__r.Account__r.Parent.Birdeye_Entity__c;
            integrationStatus = objTrig.Integration_Detail__r.Account__r.Parent.Integration_Status__c;
            ccRep = (objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c : null;
            onboardRep = (objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c : null;
        }
        else if(objTrig.Integration_Detail__r.Account__c != null){
            integrationType = objTrig.Integration_Detail__r.Integration_Type__c;
            onBoardStatus = objTrig.Integration_Detail__r.Account__r.Onboard_Status__c;
            customerSegment = objTrig.Integration_Detail__r.Account__r.Customer_Segment__c;
            birdeyeEntity = objTrig.Integration_Detail__r.Account__r.Birdeye_Entity__c;
            integrationStatus = objTrig.Integration_Detail__r.Account__r.Integration_Status__c;
            ccRep = (objTrig.Integration_Detail__r.Account__r.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.CC_Rep__c) : null;
            onboardRep = (objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c) : null;
        }
        if(ccRep == null) ccRep = (customerSegment == 'Channel') ? system.Label.BEConnector_Channel_CC : (customerSegment == 'Small Business' ? null : system.Label.BEConnector_UpMarkret_CC);
        if(onboardRep == null) onboardRep = (customerSegment == 'Channel') ? system.Label.BEConnector_Channel_Onboard : (customerSegment == 'Small Business' ? system.Label.BEConnector_SB_Onboard : system.Label.BEConnector_UpMarket_Onboard);
        
        if(objTrig.Integration_Detail__r.Account__c != null){
            if(integrationType != 'BirdEye - VA Team' && integrationType != 'Manual Check-in' && onBoardStatus == 'Implemented' && customerSegment == 'Small Business' 
               && (birdeyeEntity == 'Birdeye US' || birdeyeEntity == 'Birdeye UK' || birdeyeEntity == 'Birdeye AU')){
                   autoAssignment = false;
                   if(birdeyeEntity == 'Birdeye US' || birdeyeEntity == 'Birdeye UK'){
                       caseOwnerId = System.Label.Integration_Failure_Case_Queue;
                   }
                   else{
                       caseOwnerId = System.Label.Integrations_Support_AU_UK;
                   }
               }
            else if(customerSegment =='Small Business'){
                if((integrationType == 'BirdEye - SFTP' || integrationType == 'BirdEye - API') &&  integrationStatus =='Not Working'){
                    //caseOwnerId  = (objTrig.Integration_Detail__r.Account__r.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.CC_Rep__c) : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c : null);
                    caseOwnerId = ccRep;
                }
                else if(onBoardStatus != null && onboardingPendingSet.contains(onBoardStatus)){
                    //caseOwnerId = (objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c: ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c : system.Label.BEConnector_SB_Onboard);
                    caseOwnerId = onboardRep;
                }else{
                    if( birdeyeEntity != null){
                        autoAssignment = false;
                        if(birdeyeEntity == 'Birdeye US'){
                            caseOwnerId = system.Label.BEConnector_SB_Queue_US;
                        }else if( birdeyeEntity== 'Birdeye UK'){
                            caseOwnerId = system.Label.BEConnector_SB_Queue_UK;
                        }else{
                            caseOwnerId = system.Label.BEConnector_SB_Queue_AU;
                        }
                    }
                }
            }
                    
            if(customerSegment =='Channel'){
                if((integrationType == 'BirdEye - SFTP' || integrationType == 'BirdEye - API') &&  integrationStatus =='Not Working'){
                    //caseOwnerId  = (objTrig.Integration_Detail__r.Account__r.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.CC_Rep__c) : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c : null);
                    caseOwnerId = ccRep;
                }
                else if(onBoardStatus != null && onboardingPendingSet.contains(onBoardStatus)){
                    //caseOwnerId = (objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c : system.Label.BEConnector_Channel_Onboard);
                    caseOwnerId = onboardRep;
                }else{
                    //caseOwnerId  = (objTrig.Integration_Detail__r.Account__r.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.CC_Rep__c) : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c : system.Label.BEConnector_Channel_CC);
                    caseOwnerId = ccRep;
                }
            }
                    
            if(customerSegment =='Enterprise' || customerSegment =='Mid Market' || customerSegment =='Commercial'){
                if((integrationType == 'BirdEye - SFTP' || integrationType == 'BirdEye – API') &&  integrationStatus =='Not Working'){
                    //caseOwnerId  = (objTrig.Integration_Detail__r.Account__r.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.CC_Rep__c) : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c : null);
                    caseOwnerId = ccRep;
                }
                else if(onBoardStatus != null && onboardingPendingSet.contains(onBoardStatus)){
                    //caseOwnerId = (objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Onboard_Rep__c : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.Onboard_Rep__c : system.Label.BEConnector_UpMarket_Onboard);
                    caseOwnerId = onboardRep;
                }else{
                    //caseOwnerId  = (objTrig.Integration_Detail__r.Account__r.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.CC_Rep__r.IsActive) ? (objTrig.Integration_Detail__r.Account__r.CC_Rep__c) : ((objTrig.Integration_Detail__r.Account__r.ParentId != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c != null && objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__r.IsActive) ? objTrig.Integration_Detail__r.Account__r.Parent.CC_Rep__c : system.Label.BEConnector_UpMarkret_CC);
                    caseOwnerId = ccRep;
                }
            }
        }
        objCase.OwnerId = caseOwnerId != null ? caseOwnerId : marketingUserId;  objCase.Auto_Assignment__c = autoAssignment;
        return objCase;
    }
}