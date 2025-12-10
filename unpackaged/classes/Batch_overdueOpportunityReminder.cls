global class Batch_overdueOpportunityReminder implements Database.Batchable<sObject>,Database.Stateful
{  
    public String query {get;set;}
    Set<Id> ownerIdSet = new Set<Id>();
    Map<Id,List<Opportunity>> opptyOwnerMap = new Map<Id,List<Opportunity>>();
    Map<Id,User> ownerUserMap = new Map<Id,User>();
    
    global Batch_overdueOpportunityReminder ()
    {
        initQueryCreate();        
    }
    
    public void initQueryCreate()
    {   
        query='Select id,Name,CloseDate,OwnerId,Owner.Email,Owner.Name,StageName FROM Opportunity where';
        query= batchProcessUtil.initQuery(query,'OverdueOpty','Query');
        system.debug('query inside initQueryCreate Final->'+query ); 
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Opportunity> oppList) 
    {
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        try 
        {
            for (Opportunity opp : oppList)
            {
                //populate the owner id set 
                ownerIdSet.add(opp.OwnerId);
                
                //check if the opportunity is not already present in the list for this owner id, then add it to the map
                if (opptyOwnerMap.containsKey(opp.OwnerId))
                {
                    opptyOwnerMap.get(opp.OwnerId).add(opp);
                }
                else
                {
                    opptyOwnerMap.put(opp.OwnerId, new List<Opportunity> { opp });
                }
            }
            
            if (!opptyOwnerMap.keySet().isEmpty())
            {
                ownerUserMap = new Map<Id,User>([Select id,FirstName,LastName,Name,Email,IsActive,Manager.Id,Manager.Email,Manager.isActive,Profile.Name from User where id =: opptyOwnerMap.keySet()]);
            }
            
            for (Id ownerId : opptyOwnerMap.keySet())
            {
                //system.debug('Owner Id is - ' +ownerId);
                //system.debug('Opportunity list for this owner is - ' +opptyOwnerMap.get(ownerId));
                
                Messaging.SingleEmailMessage semail = new Messaging.SingleEmailMessage();
                OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'admin@birdeye.com'];
                if ( owea.size() > 0 ) {
                    semail.setOrgWideEmailAddressId(owea.get(0).Id);
                }
                
                if (ownerUserMap.get(ownerId).Name != 'Marketing User' && ownerUserMap.get(ownerId).Name != 'Integration User' && ownerUserMap.get(ownerId).Name != 'BirdEye ReadOnly' && ownerUserMap.get(ownerId).Name != 'Business App' && ownerUserMap.get(ownerId).Profile.Name != 'System Administrator')
                {
                    
                    if (ownerUserMap.get(ownerId).isActive == false)
                    {
                        String[] sendingTo = new String[]{ownerUserMap.get(ownerId).Manager.Email};
                        semail.setToAddresses(sendingTo);
                    }
                    
                    else if (ownerUserMap.get(ownerId).isActive == true && ownerUserMap.get(ownerId).Email == '')
                    {
                        String[] sendingTo = new String[]{ownerUserMap.get(ownerId).Manager.Email};
                        semail.setToAddresses(sendingTo);
                    }
                    
                    else if (ownerUserMap.get(ownerId).isActive == true && ownerUserMap.get(ownerId).Email != '')
                    {
                        String[] sendingTo = new String[]{ownerUserMap.get(ownerId).Email};
                        semail.setToAddresses(sendingTo);   
                    }
                    
                    if (ownerUserMap.get(ownerId).ManagerId != null && ownerUserMap.get(ownerId).Manager.isActive == true && ownerUserMap.get(ownerId).Manager.Email != null && !ownerUserMap.get(ownerId).Manager.Email.contains('invalid'))
                    {
                        String[] sendingCCTo = new String[]{ownerUserMap.get(ownerId).Manager.Email};
                        semail.setCcAddresses(sendingCCTo); 
                    }
                    
                    semail.setSubject('Your Open Opportunities with backdated Close Date');
                    String opptyOwner = ownerUserMap.get(ownerId).FirstName;
                    String opptyOwnerFullName = ownerUserMap.get(ownerId).Name;
                    String htmlBody = '';
                    htmlBody += '<table width="100%" border="0" cellspacing="0" cellpadding="8" align="center" bgcolor="#F7F7F7">'+
                        +'<tr>'+
                        +'<td style="font-size: 14px; font-weight: normal; font-family:Calibri;line-height: 18px; color: #333;"><br />'+
                        +'<br />'+
                        +'Hi '+opptyOwner+',</td>'+
                        +'</tr>'+
                        +'<tr>'+
                        +'<td style="font-size: 14px; font-weight: normal; font-family:Calibri; line-height: 18px; color: #333;">The following opportunities are overdue. Kindly update the close date or mark as closed/dead as applicable. </td>'+
                        +'</tr>'+
                        +'</table>';
                    
                    htmlBody +=  '<table border="1" style="border-collapse: collapse"><tr><th>Name</th><th>Stage</th><th>CloseDate</th></tr>';
                    
                    for (Opportunity opp : opptyOwnerMap.get(ownerId))
                    {
                        String Name = opp.Name;
                        String CloseDate = opp.CloseDate.format();                    
                        datetime dt = opp.CloseDate;
                        string ClosedDate = dt.format('M/d/yyyy');
                        string StageName = opp.StageName;  
                        //Master_Config__c mConfig=Master_Config__c.getInstance('OpportunitiesOverduesUrl');
                        //String opportunityRecordUrl  = String.ValueOf(mConfig.fieldvalue__c);
                        string View = URL.getSalesforceBaseUrl().toExternalForm()+'/'+ opp.id;
                        //htmlBody += '<tr><td><a href=\"'+opportunityRecordUrl+''+opp.Id+'\">' + Name + '</a></td><td>' + StageName + '</td><td>' + CloseDate + '</td></tr>';
                        htmlBody += '<tr><td><a href=\"'+View+'\">' + Name + '</a></td><td>' + StageName + '</td><td>' + CloseDate + '</td></tr>';                    
                    }
                    
                    htmlBody += '</table><br><br>Thanks,<br>BizApps Team';
                    semail.sethtmlBody(htmlBody);
                    mails.add(semail);
                }
            }
            
            if (mails.size()>0)
            {
                Messaging.sendEmail(mails);
            }
        }
        
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_overdueOpportunityReminder.execute Method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().publish(ex, 'Batch_overdueOpportunityReminder.execute');
        }   
    }   
    
    global void finish(Database.BatchableContext BC) {
        system.debug('The process has been completed and the email has been sent to the corresponding Opportunity owners.');
    }
    
}