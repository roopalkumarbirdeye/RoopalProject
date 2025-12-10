public without sharing class OpportunityContacts {

    @auraEnabled
    public static String getOppContactRole(String oppId, String stageName){
        LIST<OpportunityContactWrap> listOpportunityContactWrap = new LIST<OpportunityContactWrap>();
        LIST<String> stringPickListCallType = new LIST<String>(getPickListValuesIntoList());
        Map<Id, OpportunityContactRole> conIdOCRMap = new Map<Id, OpportunityContactRole>();
        for(OpportunityContactRole contactrole : [SELECT Id, OpportunityId, ContactId, Contact.Name, Contact.Title, Contact.Email, Contact.Department__c, Contact.Seniority_level__c, Role, Seniority_level__c,Department__c, IsPrimary, Call_Types__c,Title__c,Opportunity.Account_Name__c,Meeting_Held_On__c,Opportunity.Meeting_Set__c,Opportunity.Demo_Scheduled_For__c, Opportunity.Account_Segment__c,Opportunity.Party__c,Opportunity.Type, Opportunity.Opportunity_Sales_Segment__c, Opportunity.Solution_Engineer__c, Opportunity.Solution_Engineer__r.Name FROM OpportunityContactRole WHERE OpportunityId=:oppId Order by LastModifiedDate]){
            //if(!conIdOCRMap.containsKey(contactrole.ContactId) && (((contactrole.Call_Types__c == 'Discovery' && stageName=='Qualify') ||(contactrole.Call_Types__c == 'Demo' && stageName=='Discovery')) || contactrole.Call_Types__c == null)){
            if(!conIdOCRMap.containsKey(contactrole.ContactId)){//&& (((contactrole.Call_Types__c == 'Discovery' || contactrole.Call_Types__c == 'Demo') && (stageName=='Qualify'|| stageName=='Discovery')) || contactrole.Call_Types__c == null)
                conIdOCRMap.put(contactrole.ContactId, contactrole);
                LIST<PicklistWrap> listPickListWrap = new LIST<PicklistWrap>();
                for(String s : stringPickListCallType){
                    listPickListWrap.add(new PicklistWrap(s,'No'));
                }
                if(!String.isBlank(contactrole.ContactId)){                
                    if(String.isBlank(contactrole.Title__c)){
                        contactrole.Title__c = contactrole.Contact.Title;
                    }
                    if(String.isBlank(contactrole.Seniority_level__c)){
                        contactrole.Seniority_level__c = contactrole.Contact.Seniority_level__c;
                    }
                    if(String.isBlank(contactrole.Department__c)){
                        contactrole.Department__c = contactrole.Contact.Department__c;
                    }
                }
                /*if(contactrole.Meeting_Held_On__c <> null){
                    contactrole.Id = null;
                }*/
                String accountName = String.isBlank(contactrole.Opportunity.Account_Name__c)?'Birdeye':contactrole.Opportunity.Account_Name__c;
                
                
                OpportunityContactWrap OppContactWrap = new OpportunityContactWrap(contactrole,listPickListWrap,accountName);
                if(contactrole.Call_Types__c!=null && contactrole.Call_Types__c!=''){
                    
                    for(String s: contactrole.Call_Types__c.split(';')){
                        for(PicklistWrap pWrap : OppContactWrap.pickListWrap){
                            if(pWrap.picklistName == s){
                                pWrap.picklistValue='Yes';
                                break;
                            }
                        }
                        
                    }
                }               
                listOpportunityContactWrap.add(OppContactWrap);
            }
        }
        system.debug('@@@>>>'+JSON.serialize(listOpportunityContactWrap));
        return JSON.serialize(listOpportunityContactWrap); 
    }
    
    @auraEnabled
    public static opportunity getOppDetail(String oppId){
        opportunity opp = [SELECT Account_Segment__c,Opportunity_Sales_Segment__c,Party__c,Type,StageName,Non_Meeting_JSON_Contact__c,Solution_Engineer__c, Solution_Engineer__r.Name FROM Opportunity Where Id =: oppId];
        return opp;
    }
    
    @auraEnabled
    public static String getAccName(String oppId){        
        return [SELECT Account_Name__c FROM Opportunity Where Id =: oppId]?.Account_Name__c;
    }
    
    
    @auraEnabled
    public static String accountContacts(String oppId){
        LIST<ContactWrap> listContactWrap = new LIST<ContactWrap>();
        LIST<Contact> listContact = new LIST<Contact>();
        SET<ID> conIds = new SET<ID>();        
        LIST<Opportunity> listOpp = new LIST<Opportunity>([SELECT Id, AccountId,Account.ParentId,stageName FROM Opportunity WHERE Id=:oppId]);
        if(listOpp.size()>0 && listOpp[0].AccountId!=null){
            for(OpportunityContactRole contactrole : [SELECT Id, OpportunityId,ContactId FROM OpportunityContactRole WHERE OpportunityId=:oppId]){
                conIds.add(contactrole.ContactId);
            }
            SET<Id> accIds = new SET<Id>();
            LIST<Account> childAcc = new LIST<Account>();
            if(listOpp[0].Account.ParentId!=null){
                accIds.add(listOpp[0].Account.ParentId);
                childAcc = new LIST<Account>([SELECT Id FROM Account WHERE ParentId=:listOpp[0].Account.ParentId]);
                for(Account acc: childAcc){
                    accIds.add(acc.Id);
                }
            }else{
                accIds.add(listOpp[0].AccountId);
                childAcc = new LIST<Account>([SELECT Id FROM Account WHERE ParentId=:listOpp[0].AccountId]);
                for(Account acc: childAcc){
                    accIds.add(acc.Id);
                }
            }
            listContact = new LIST<Contact>([SELECT Id, Name, FirstName, LastName, Title, Email, Department__c,Seniority_level__c FROM Contact WHERE AccountId=:accIds AND Id !=:conIds]);
            for(Contact con : listContact){
                listContactWrap.add(new ContactWrap(con, false,listOpp[0].Id));
            }
        }
        return json.serialize(listContactWrap);
    }
    @auraEnabled
    public static void deleteOppContactRole(String oppRoleId, String oppId, String callType){
        /*OpportunityContactRole oppConRole = new OpportunityContactRole(id=oppRoleId);
        delete oppConRole;
        LIST<OpportunityContactRole> listOpportunityContactRole = new LIST<OpportunityContactRole>([SELECT Id, OpportunityId,ContactId FROM OpportunityContactRole WHERE OpportunityId=:oppId AND Call_Types__c =:callType]);
        if(listOpportunityContactRole.size()==0){
            Opportunity opp = new Opportunity();
            opp.Id = oppId;
            if(callType=='Demo;'){
                opp.Demo_Held__c = false;
            }
            if(callType=='Discovery;'){
                opp.Meeting_Held__c = false;
            }
            
            update opp;
        }*/
    }

    @auraEnabled
    public static String addContactsRole(String listContactWrapStr, String callType, Boolean validDepartmentSeniority){
        LIST<ContactWrap> listContactWrap =  (LIST<ContactWrap>) JSON.deserialize(listContactWrapStr,LIST<ContactWrap>.class);
        LIST<OpportunityContactRole> listOppConRole = new LIST<OpportunityContactRole>();
        for(ContactWrap conWrap: listContactWrap){
            if(conWrap.isChecked){
                OpportunityContactRole oppConRole = new OpportunityContactRole();
                oppConRole.OpportunityId = conWrap.oppId;
                oppConRole.Title__c = conWrap.objContact.Title;
                oppConRole.ContactId = conWrap.objContact.Id;
                //oppConRole.Call_Types__c = callType;
                oppConRole.Call_Types__c = '';
                oppConRole.Department__c = conWrap.objContact.Department__c;
                oppConRole.Seniority_Level__c = conWrap.objContact.Seniority_Level__c;                
                listOppConRole.add(oppConRole);
            }
        }
        if(listOppConRole.size()>0){
            insert listOppConRole;
            //updateOpportunity(listOppConRole[0].OpportunityId,callType);
        }
        return json.serialize(listOppConRole);
    }
    
    
    @auraEnabled
    public static String createEventonContactRole(String wrapObj, String callType,String notattendedStr, String SolutionEngineerId){
        LIST<OpportunityContactWrap> listOpportunityContactWrap =  (LIST<OpportunityContactWrap>) JSON.deserialize(wrapObj,LIST<OpportunityContactWrap>.class);
        LIST<OpportunityContactWrap> notattendedObj =  (LIST<OpportunityContactWrap>) JSON.deserialize(notattendedStr,LIST<OpportunityContactWrap>.class);

        //boolean makeDisoHeld = false; 
        //boolean makeDemoHeld = false;
        String message = 'success';
        String opportunityId = '';
        String whoAttendedDiscovery = '';
        String whoAttendedDemo = '';
        String NotAttendedDemo = '';
        Date MeetingHeldOn;
        Boolean decisionMaker = false;
        Savepoint sp = Database.setSavepoint();
        try{
            
            String eventType = String.isNotBlank(callType) ? (callType.containsIgnoreCase('Discovery') ? 'Discovery Call' : 'Demo Call') : '';
            Datetime nowTime = Datetime.now();
            Date DateStr = nowTime.date();
            Time timeStr = nowTime.time();

            List<OpportunityContactRole> oppConRoleList = new List<OpportunityContactRole>();
            Set<Id> AttendeesIds =new Set<Id>();
            Set<Id> contactIds =new Set<Id>();
            SET<STRING> setOfDemoAttended = new SET<STRING>();
            for(OpportunityContactWrap oppConWrap: listOpportunityContactWrap){
                OpportunityContactRole oppConRole = oppConWrap.oppContactRole;
                string value = (oppConRole.Call_Types__c <> null) ? oppConRole.Call_Types__c : '';
                if(callType.contains('Discovery') && (string.isBlank(oppConRole.Call_Types__c) || !oppConRole.Call_Types__c.contains('Discovery'))){
                    oppConRole.Call_Types__c = 'Discovery;'+ value;
                    
                }
                if(callType.contains('Demo') && (string.isBlank(oppConRole.Call_Types__c) || !oppConRole.Call_Types__c.contains('Demo'))){
                    oppConRole.Call_Types__c = 'Demo;'+value;
                    setOfDemoAttended.add('[Name:'+oppConRole.Contact.Name+'],[Title:'+oppConRole.Title__c+'],[Role:'+oppConRole.Role+']');
                    if(oppConRole.Role.contains('Decision maker') || oppConRole.Role.contains('Economic buyer')){
                        decisionMaker=true;
                    }
                }
                whoAttendedDiscovery += '[Name:'+oppConRole.Contact.Name+'],[Title:'+oppConRole.Title__c+'],[Role:'+oppConRole.Role+']\n';
                MeetingHeldOn =  oppConRole.Meeting_Held_On__c; 
                opportunityId = oppConRole.OpportunityId;
                AttendeesIds.add(oppConRole.ContactId);
                if(oppConRole.Role!='Other'){
                    contactIds.add(oppConRole.ContactId);
                }
                
                oppConRoleList.add(oppConRole);
            }
            if(callType.contains('Demo')){
                for(OpportunityContactWrap oppConWrap: notattendedObj){
                    OpportunityContactRole oppConRole2 = oppConWrap.oppContactRole;
                    if(oppConRole2.Role.contains('Decision maker') || oppConRole2.Role.contains('Economic buyer')){
                       NotAttendedDemo += '[Name:'+oppConRole2.Contact.Name+'],[Title:'+oppConRole2.Title__c+'],[Role:'+oppConRole2.Role+']\n';
                    }
                    //MeetingHeldOn =  oppConRole2.Meeting_Held_On__c; 
                    //opportunityId = oppConRole2.OpportunityId;
                    oppConRoleList.add(oppConRole2);
                }
            }

            Opportunity opp = [SELECT Id, OwnerId,type,Non_Demo_Contacts__c,No_of_Valid_User_Demod__c ,Decision_Maker__c,Opportunity_Sales_Segment__c,StageName,Demo_Call_Count__c,Who_Attended_the_Discovery__c, Who_Attended_the_Demo__c, Solution_Engineer__c,SAL__c,SQL__c, Discovery_Date_Time__c, Qualify_Date_Time__c, Account.Name,Demo_Held__c,Meeting_Held__c,Account_Segment__c,Intent_Timing__c,Discovery_Held_Date_Time__c FROM Opportunity WHERE Id=: opportunityId];
            
            Event objEvent = new Event();
            objEvent.Type = eventType; 
            objEvent.Subject = eventType+'-'+opp.Account.Name;
            objEvent.StartDateTime = DateTime.newInstance(MeetingHeldOn, timeStr);
            objEvent.EndDateTime = objEvent.StartDateTime.addMinutes( 60 );                
            objEvent.DurationInMinutes = 60;
            objEvent.OwnerId = opp.OwnerId;
            objEvent.WhatId = opp.Id;
            insert objEvent;
            if(opp.Solution_Engineer__c <> null){
                AttendeesIds.add(opp.Solution_Engineer__c); 
            }            
            List<EventRelation> evrList = new List<EventRelation>();
            for(Id attendeeId : AttendeesIds){
                EventRelation evR = new EventRelation();
                evR.EventId =objEvent.Id;
                evR.RelationId = attendeeId;
                //evR.Status = 'Accepted';
                evrList.add(evR);
            }

            if(opportunityId!=''){
                //Opportunity updateOpp = new Opportunity();
                //updateOpp.Id = opportunityId;
                Boolean isUpdate = false;
                
                
                if (callType.contains('Demo'))
                {
                    
                    
                    for(OpportunityContactRole contactrole : [SELECT Id, OpportunityId,ContactId,Call_Types__c,Contact.Name,Title__c,Role FROM OpportunityContactRole WHERE OpportunityId=:opportunityId AND Call_Types__c includes ('Demo')]){
                        if(contactrole.Role!='Other'){
                            contactIds.add(contactrole.ContactId);
                        }
                        if(contactrole.Role.contains('Decision maker') || contactrole.Role.contains('Economic buyer')){
                            decisionMaker=true;
                        }
                        setOfDemoAttended.add('[Name:'+contactrole.Contact.Name+'],[Title:'+contactrole.Title__c+'],[Role:'+contactrole.Role+']');
                        
                    }
                    for(String demoAttended : setOfDemoAttended){
                        whoAttendedDemo+= demoAttended+'\n';
                    }
                    opp.Who_Attended_the_Demo__c = whoAttendedDemo;
                    opp.Non_Demo_Contacts__c = (opp.Non_Demo_Contacts__c==null) ? '' : opp.Non_Demo_Contacts__c;
                    opp.Non_Demo_Contacts__c+=NotAttendedDemo;
                    opp.No_of_Valid_User_Demod__c = contactIds.size();
                    if(SolutionEngineerId != null && SolutionEngineerId != '') opp.Solution_Engineer__c = SolutionEngineerId;
                    
                    if(opp.Type=='New Business'){
                        opp.Demo_Call_Count__c = 'Demo Done';
                        isUpdate=true;
                        if(opp.Opportunity_Sales_Segment__c!='Small Business'){
                            if(contactIds.size()>0){
                                if(opp.Demo_Held__c == false){
                                    opp.Discovery_Date_Time__c = datetime.now();
                                }
                                opp.Demo_Call_Count__c = '';
                                opp.Demo_Held__c = true;
                                opp.SQL__c=true;
                                opp.StageName ='Align';
                                opp.Decision_Maker__c= decisionMaker;

                            }
                        }else{
                                
                                opp.StageName ='Align';
                                opp.Decision_Maker__c= true;
                                if(opp.Demo_Held__c == false){
                                    opp.Discovery_Date_Time__c = datetime.now();
                                }
                                
                                opp.SQL__c=true;
                                opp.Demo_Held__c = true;
                                opp.Demo_Call_Count__c = '';
                        }
                        
                    }else{
                        opp.Demo_Held__c = true;                      
                        opp.Demo_Call_Count__c = 'Demo Done';
                        if(opp.Type=='Existing Business' && (opp.Opportunity_Sales_Segment__c == 'Mid Market' || opp.Opportunity_Sales_Segment__c == 'Enterprise' || opp.Opportunity_Sales_Segment__c == 'Commercial' || opp.Opportunity_Sales_Segment__c == 'Channel')){
                            opp.StageName ='Align';
                        }
                        isUpdate=true;
                        
                    }
                }
                
                if (callType.contains('Discovery') && opp.Meeting_Held__c == false){
                    // BIRD-87419
                    if(opp.Type=='New Business' && (opp.Opportunity_Sales_Segment__c =='Small Business' || opp.Opportunity_Sales_Segment__c =='Mid Market')){
                        opp.SAL__c = true;
                        opp.Qualify_Date_Time__c = datetime.now();
                    }
                    if(opp.Type=='New Business' || (opp.Type=='Existing Business' && (opp.Opportunity_Sales_Segment__c == 'Mid Market' || opp.Opportunity_Sales_Segment__c == 'Enterprise' || opp.Opportunity_Sales_Segment__c == 'Commercial' || opp.Opportunity_Sales_Segment__c == 'Channel'))){
                        opp.StageName ='Discovery';
                    }
                    if(opp.Type=='Existing Business' || opp.Type=='Renewal'){
                        opp.SAL__c = true;
                        opp.Qualify_Date_Time__c = datetime.now();
                    }
                    
                    opp.Meeting_Held__c = true;
                    opp.Discovery_Held_Date_Time__c = datetime.now();
                    opp.Who_Attended_the_Discovery__c = whoAttendedDiscovery;
                    isUpdate=true;
                }
                if (isUpdate)
                {
                    update opp;
                }
                if(!oppConRoleList.isEmpty()){
                    update oppConRoleList;
                }
                if(!evrList.isEmpty()){
                    insert evrList;
                }
            }
        }catch (DmlException ex) {
            message =ex.getDmlMessage(0);
            Log.get().publish(ex, 'OpportunityContacts.createEventonContactRole');
            Database.rollback(sp);
            //throw new AurahandledException('Error Details : ' + ex.getDmlMessage(0));
        }catch(Exception ex){
            message =ex.getMessage();
            Log.get().publish(ex, 'OpportunityContacts.createEventonContactRole');
            Database.rollback(sp);
            system.debug('Save Event On demo/Discovery Calls ::: '+ex.getStackTraceString());
            system.debug('Save Event On demo/Discovery Calls ::: '+ex.getMessage());
        }
        
        return message;
    }
    
    
   
    @auraEnabled
    public static String createContractRole(String wrapContactObj, String wrapContactRoleObj, String meetingType,Boolean validDepartmentSeniority){
        String success = '';
        try{
            Contact conObj =  (Contact)JSON.deserialize(wrapContactObj,Contact.class);
            OpportunityContactRole oppConRole = new OpportunityContactRole();
            oppConRole =  (OpportunityContactRole)JSON.deserialize(wrapContactRoleObj,OpportunityContactRole.class);
            if(conObj!=null && conObj.Opportunity__c!=null){
                List<Opportunity> oppList = new List<Opportunity>([SELECT AccountId,Meeting_Held__c,Demo_Held__c,Qualify_Date_Time__c,Discovery_Held_Date_Time__c FROM Opportunity WHERE Id=:conObj.Opportunity__c]);
                system.debug('--->>'+conObj);
                conObj.AccountId = oppList[0].AccountId;
                insert conObj;
                oppConRole.OpportunityId = conObj.Opportunity__c;
                oppConRole.ContactId = conObj.Id;
                oppConRole.Title__c = conObj.Title;
                oppConRole.Department__c = conObj.Department__c;
                oppConRole.Seniority_Level__c = conObj.Seniority_Level__c; 
                //oppConRole.Call_Types__c = meetingType; 
                oppConRole.Call_Types__c = '';               
                insert oppConRole;
                if(meetingType=='Demo;' && oppList[0].Demo_Held__c==false){                   
                    //oppList[0].Demo_Held__c = true;
                }                
                if(meetingType=='Discovery;' && oppList[0].Meeting_Held__c==false){
                    //oppList[0].Meeting_Held__c = true; 
                    //oppList[0].Qualify_Date_Time__c = datetime.now();
                    //oppList[0].Discovery_Held_Date_Time__c = datetime.now();
                }
                //update oppList;                
                success = 'success';
                
            }
        }catch (Exception ex){
            system.debug(ex.getStackTraceString() + ex.getMessage());
            success = ex.getMessage();
        }
        return success;
    }
    
    @AuraEnabled
    public static void updateOpportunity(String opportunityId, String callType){
        List<Opportunity> oppList = new List<Opportunity>([SELECT AccountId,Meeting_Held__c,Demo_Held__c,Qualify_Date_Time__c,Opportunity_Sales_Segment__c FROM Opportunity WHERE Id=:opportunityId]);
        if(callType=='Demo;' && oppList[0].Demo_Held__c==false){                   
            oppList[0].Demo_Held__c = true;
        }
        // BIRD-87419
        if(callType=='Discovery;' && oppList[0].Meeting_Held__c==false){
            oppList[0].Meeting_Held__c = true;
            if(oppList[0].Opportunity_Sales_Segment__c =='Small Business' || oppList[0].Opportunity_Sales_Segment__c =='Channel'){
                oppList[0].Qualify_Date_Time__c = datetime.now();
            }
        }
        update oppList;  
    }
    
    @AuraEnabled
    public static LIST<String> getPicklistValues (String objAPIName, String fieldAPIName)
    {   
        LIST<String> pickListOption= new LIST<String>();
        
        Map<String, String> mapPickListValues = new Map<String, String>();
        Schema.SObjectType objSobjectType = Schema.getGlobalDescribe().get(objAPIName);
        Schema.DescribeSObjectResult objDescribeSobject = objSobjectType.getDescribe();
        Map<String, Schema.SObjectField> mapFields = objDescribeSobject.fields.getMap();
        List<Schema.PicklistEntry> lstPickListValues = mapFields.get(fieldAPIName).getDescribe().getPickListValues();
        for (Schema.PicklistEntry objPickList : lstPickListValues) {
            pickListOption.add(objPickList.getValue());
        }
        return pickListOption;
    }
    
    @auraEnabled
    public static List<String> getPickListValuesIntoList(){
       List<String> pickListValuesList= new List<String>();
        Schema.DescribeFieldResult fieldResult = OpportunityContactRole.Call_Types__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValuesList.add(pickListVal.getValue());
        }     
        return pickListValuesList;
    }
    
    @auraEnabled
    public static String getRolePickListValues(){
        MAP<String,List<String>> mapPicklistValues= new MAP<STRING,List<String>>();
        mapPicklistValues.put('Role',getPicklistValues('OpportunityContactRole','Role'));
        mapPicklistValues.put('Department__c',getPicklistValues('OpportunityContactRole','Department__c')); 
        mapPicklistValues.put('Call_Types__c',getPicklistValues('OpportunityContactRole','Call_Types__c')); 
        mapPicklistValues.put('Seniority_level__c',getPicklistValues('OpportunityContactRole','Seniority_level__c'));
        
        return json.serialize(mapPicklistValues);
    }
    
    @AuraEnabled
    public static Opportunity AddNonMeetingCont(String objOpportunity){
        Opportunity oppObj;
        try{
            oppObj =  (Opportunity) JSON.deserialize(objOpportunity,Opportunity.class);
            update oppObj;
        }catch (Exception ex){
            system.debug(ex.getStackTraceString() + ex.getMessage());
        }
        return oppObj;
    }
    
    public class OpportunityContactWrap{
        
        @auraEnabled
        public OpportunityContactRole oppContactRole{get; set;}
        @auraEnabled
        public String accName {get; set;}
        @auraEnabled
        public LIST<PicklistWrap> pickListWrap {get; set;}
        @auraEnabled
        public boolean isContactSelected {get; set;}
        public OpportunityContactWrap(OpportunityContactRole roleObj, LIST<PicklistWrap> pickListWrap,String accName){
            this.oppContactRole = roleObj;
            this.pickListWrap = pickListWrap;
            this.accName = accName;
            this.isContactSelected = false;
            
        }
        
        
    }
    
    @AuraEnabled(cacheable=true)
    public static List<User> getUsers(String searchKey) {
        if(searchKey != null && searchKey != ''){
            String query = 'SELECT Id, Name FROM User WHERE Name LIKE :searchKey LIMIT 5';
            return Database.query(query);
        }
        return null;
    }
    
    public class ContactWrap{
        
        @auraEnabled
        public Contact objContact{get; set;}
        @auraEnabled
        public Boolean isChecked{get; set;}
        @auraEnabled
        public String oppId {get; set;}
        public ContactWrap(Contact objContact, Boolean isChecked, String oppId){
            this.objContact = objContact;
            this.isChecked = isChecked;
            this.oppId = oppId;
            
        }
    }
    
    public class PicklistWrap{
        @auraEnabled
        public String picklistName{get; set;}
        @auraEnabled
        public String picklistValue{get; set;}
        
        public picklistWrap(String name, String value){
            picklistName = name;
            picklistValue = value;
        }
    }
    
}