public class OpportunityContactRoleHandler {
    Public static boolean isBusinessContactUpdated=false;
    public static id currentUserRole = UserInfo.getUserRoleId();
    public static string currentUserRoleName = [SELECT Id, Name FROM UserRole WHERE Id = :currentUserRole LIMIT 1].Name;
    public static void updateBusinessContact(List<OpportunityContactRole> newList,Map<id,OpportunityContactRole> oldMap){
        try{
            if(!isBusinessContactUpdated){
                Map<Id,id> mapOpptyToContact=new Map<Id,id>();
                Map<Id,Id> mapContactAndContactRole=new Map<Id,Id>();
                
                for(OpportunityContactRole oppConRole:newList){
                    if(oppConRole.opportunityId!=null && oppConRole.contactId!=null){
                        system.debug('oppConRole--->'+oppConRole); 
                        mapOpptyToContact.put(oppConRole.opportunityId,oppConRole.contactId);
                        mapContactAndContactRole.put(oppConRole.contactId,oppConRole.Id);
                    }
                }
                if(!mapOpptyToContact.isempty()){
                    isBusinessContactUpdated=true;
                    BusinessContactOnOpportunity(mapOpptyToContact,mapContactAndContactRole);
                }
                
            }
        }Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_OpportunityContactRole.OpportunityContactRoleHandler\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OpportunityContactRoleHandler.updateBusinessContact');
        } 
    }
    
    @future
    private static void BusinessContactOnOpportunity(map<Id,Id> mapOptyTocontact,map<Id,Id> mapContactAndContactRole){
        try{
            List<Opportunity> lstOpptyToUpdate=new List<Opportunity>();
            List<OpportunityContactRole> listOpportunityContactRole =new List<OpportunityContactRole>();
            
            if(!mapOptyTocontact.keyset().isempty()){
                
                MAP<ID,CONTACT> mapContact= new MAP<ID,CONTACT>([SELECT Id,Name, Title, Department__c, Seniority_level__c FROM CONTACT WHERE Id=:mapContactAndContactRole.keyset()]);
                for(Opportunity opp: [ SELECT Id,Business_Contact__c FROM Opportunity WHERE id IN :mapOptyTocontact.keyset() AND Business_Contact__c=null AND isWon=false ] )
                {
                    system.debug(mapOptyTocontact.get(opp.id));
                    opp.Business_Contact__c=mapOptyTocontact.get(opp.id);
                    lstOpptyToUpdate.add(opp);
                    
                    if(!mapContact.keyset().isempty() && mapContact.containsKey(mapOptyTocontact.get(opp.id))){
                        Contact con = mapContact.get(mapOptyTocontact.get(opp.id));
                        if(con!=null){
                            listOpportunityContactRole.add( 
                            new OpportunityContactRole( Id= mapContactAndContactRole.get(mapOptyTocontact.get(opp.id)),
                                                       Department__c =con.Department__c, Title__c=con.Title,
                                                       Seniority_level__c = con.Seniority_level__c));
                        }
                        
                    }
                }
            }
            
            if(!lstOpptyToUpdate.isempty()){
                //isBusinessContactUpdated=true;
                update lstOpptyToUpdate;
            }
            if(!listOpportunityContactRole.isempty()){
                update listOpportunityContactRole;
            }
        }Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_OpportunityContactRole-->OpportunityContactRoleHandler.BusinessContactOnOpportunity\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'OpportunityContactRoleHandler.BusinessContactOnOpportunity'); 
        } 
    }
    
    public static void populateContactDataOnContactRole(List<OpportunityContactRole> newList){
        try{
            SET<ID> contactIds = new SET<ID>();
            for(OpportunityContactRole  oppConRole : newList){
                if(oppConRole.contactId!=null && String.isBlank(oppConRole.Call_Types__c)){
                    contactIds.add(oppConRole.contactId);
                }
            }
            if(contactIds.size()>0){
                MAP<Id,Contact> mapContact = new MAP<Id,Contact>([SELECT Id, Name, Title, Department__c, Seniority_level__c FROM CONTACT WHERE Id=:contactIds]);
                for(OpportunityContactRole  oppConRole : newList){
                    if(oppConRole.contactId!=null && String.isBlank(oppConRole.Call_Types__c)){
                        oppConRole.Department__c = (mapContact.containsKey(oppConRole.contactId) && String.isBlank(oppConRole.Department__c)) ? mapContact.get(oppConRole.contactId).Department__c : oppConRole.Department__c ;
                        oppConRole.Title__c= (mapContact.containsKey(oppConRole.contactId) && String.isBlank(oppConRole.Title__c)) ? mapContact.get(oppConRole.contactId).Title : oppConRole.Title__c ;
                        oppConRole.Seniority_level__c = (mapContact.containsKey(oppConRole.contactId) && String.isBlank(oppConRole.Seniority_level__c)) ? mapContact.get(oppConRole.contactId).Seniority_level__c : oppConRole.Seniority_level__c ;
                    }
                }
            }
            
        }Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_OpportunityContactRole.populateContactDataOnContactRole\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OpportunityContactRoleHandler.populateContactDataOnContactRole');
        } 
    }
    
    //Added by Ravi for new method
    public static void updateDecisionMakerOnOpp(List<OpportunityContactRole> newList){
        try{
            //Map<Id,OpportunityContactRole> newMap = new  Map<Id,OpportunityContactRole>(newList);
            //Map<Id, Id> ocrIdOppIdMap = new Map<Id, Id>();
            //,Map<id,OpportunityContactRole> oldMap
            Set<Id> oppIds = new Set<Id>();
            for(OpportunityContactRole ocr : newList){
               // ocrIdOppIdMap.put(ocr.Id, ocr.OpportunityId);
                oppIds.add(ocr.OpportunityId);
            }
            
            Map<Id, Opportunity> oppUpdateMap = new Map<Id, Opportunity>();
            
            /*for(OpportunityContactRole ocr : [SELECT Id, OpportunityId, Role, Opportunity.Decision_Maker__c FROM OpportunityContactRole WHERE OpportunityId In : oppIds AND Call_Types__c includes ('Demo')]){
                Opportunity opp = new Opportunity(Id = ocr.OpportunityId, Decision_Maker__c = false);
                if(ocr.Role!='' && ocr.Role!='Other'){
                    opp.Decision_Maker__c = true;
                    
                }
                oppUpdateMap.put(opp.Id, opp);
            }
            
            if(oppUpdateMap <> null && oppUpdateMap.size() > 0){
                update oppUpdateMap.values();
            }*/
        
        }Catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_OpportunityContactRole.updateDecisionMakerOnOpp\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OpportunityContactRoleHandler.updateDecisionMakerOnOpp');
        }
    }
    
    public static void updateDecisionMakersOnQualifyForm(List<OpportunityContactRole> newList,Map<id,OpportunityContactRole> oldMap){
        try{
            Set<Id> opportunityIds = new Set<Id>();
            String contactName = '';
            Id contactId;
            
            List<Opportunity> oppRecUpdate = new List<Opportunity>();
            List<Opportunity_Insights__c> oppInRecUpdate = new List<Opportunity_Insights__c>();
            
            for (OpportunityContactRole ocr : newList){
                if(ocr.Role != null && (ocr.Role.contains('Decision maker') || ocr.Role.contains('Champion')) && (oldMap == null || (oldMap != null && ocr.Role != oldMap.get(ocr.Id).Role))){
                    opportunityIds.add(ocr.OpportunityId);  
                    contactName = ocr.Contact_Name__c;
                    if(ocr.Role.contains('Champion')) contactId = ocr.ContactId;
                }
            }
            
            if(currentUserRoleName.contains('BDR') || currentUserRoleName.contains('SDR') || currentUserRoleName.contains('Sales') || Test.isRunningTest()){                
                List<Opportunity> recordToUpdate = [Select Id, Name, Contact_Title__c, Contact_Role__c,Opportunity_Sales_Segment__c, (SELECT Id, Decison_Makers__c,Meeting_Set_with_Contact__c FROM Opportunity_Insights__r limit 1) From Opportunity Where Id IN :opportunityIds];
                
                for (Opportunity oiRec : recordToUpdate){
                    if( oiRec.Opportunity_Sales_Segment__c != 'Small Business'){
                        /*If(oiRec.Decison_Maker_s__c != null && !oiRec.Decison_Maker_s__c.contains(contactName)){
                            oiRec.Decison_Maker_s__c = oiRec.Decison_Maker_s__c+';'+contactName;
                        }else{
                            oiRec.Decison_Maker_s__c = contactName;
                        }*/
                        
                        if(contactId != null) oiRec.Champion__c = ContactId;
                        
                        oppRecUpdate.add(oiRec);
                    }else{
                        if(oiRec.Opportunity_Insights__r.size() > 0){
                            Opportunity_Insights__c rec = oiRec.Opportunity_Insights__r.get(0);
                            if(rec.Decison_Makers__c != null){
                                rec.Decison_Makers__c = rec.Decison_Makers__c+';'+contactName;
                            }
                            else{
                                rec.Decison_Makers__c = contactName;
                            }                        
                            
                            if (rec.Meeting_Set_with_Contact__c == null){ rec.Meeting_Set_with_Contact__c = contactId; }
                            oppInRecUpdate.add(rec);
                        }
                    }
                }
                
                if (oppRecUpdate.Size() > 0) {update oppRecUpdate;}
                if (oppInRecUpdate.Size() > 0) {update oppInRecUpdate;}
            }
            
        }Catch(Exception e){
            //batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_OpportunityContactRole.updateDecisionMakersOnQualifyForm\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OpportunityContactRoleHandler.updateDecisionMakersOnQualifyForm');
        }
    }
    
        
    public static void updateContactRecord(List<OpportunityContactRole> newList, Map<id,OpportunityContactRole> oldMap){
        
        try{
            List<Contact> lstConToUpdate=new List<Contact>();
            for(OpportunityContactRole oppConRole:newList){
                if(oppConRole.ContactId !=null && (oldMap == null || (oldMap != null && ( oppConRole.Role != oldMap.get(oppConRole.Id).Role ||  oppConRole.Title__c != oldMap.get(oppConRole.Id).Title__c )))){
                    system.debug('oppConRole--->'+oppConRole);
                    if(oppConRole.Title__c != null || oppConRole.Role != null){
                        Contact con = New Contact(Id = oppConRole.ContactId);
                        if(oppConRole.Title__c != null) con.Title = oppConRole.Title__c;
                        if(oppConRole.Role != null) con.Role__c = oppConRole.Role;
                        lstConToUpdate.add(con);
                    }
                    
                }
            }
            if(lstConToUpdate.size() > 0){
                update lstConToUpdate;
            }
        }catch(Exception e){
            Log.get().add(e, 'OpportunityContactRoleHandler.updateContactRecord');
        }
    }
    
}