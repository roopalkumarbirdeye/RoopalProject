public class BatchProcessUtil {
    /**
        * Util class for batch processes.
        *
        * @author        : 
        * @created       : 13 Sept 18
        * @description   :  
    */
    
    public static boolean sendEmail = true;
    
    public static void sendEmailToRep(Map<String,String> quoteIdToRepName, Map<String,String> quoteIdToRepEmail){
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        for(String quoteId : quoteIdToRepName.keySet()){
            if(quoteIdToRepName.get(quoteId) != null && quoteIdToRepEmail.containsKey(quoteId) && quoteIdToRepEmail.get(quoteId) != null){
                Messaging.SingleEmailMessage semail = new Messaging.SingleEmailMessage();
                List<String> legalTeam = new List<String>();
                legalTeam = System.Label.LegalUsers.split(',');
                String[] sendingTo = new String[]{quoteIdToRepEmail.get(quoteId)};
               	semail.setToAddresses(sendingTo);
                semail.setCcAddresses(legalTeam);
                semail.setSubject('Deal Signed without Signer');
                String htmlBody = '';
                String View = URL.getSalesforceBaseUrl().toExternalForm()+'/'+ quoteId;
                htmlBody += 'Hi '+quoteIdToRepName.get(quoteId)+',<br><br>';
                htmlBody += 'We noticed that a recent agreement you sent via DocuSign was completed without a signer being added.<br><br>';
                htmlBody += 'Quote Link: '+'<a href=\"'+View+'\">' + 'Quote link' + '</a><br><br>';
                htmlBody += 'Action Required:<br>Please review the agreement and resend it with the appropriate signer(s) to ensure the execution process is valid and compliant.<br>';
                htmlBody += 'Steps to Fix:<br> 1.Create a new quote on the Opportunity and send it for signatures.<br> 2.Confirm that a signer is added before sending again.<br><br>';
                htmlBody += 'If you have any questions about adding signers in DocuSign, please refer to '+'<a href=\"'+System.Label.CPQDocLink+'\">' + ' this document' + '</a>.<br><br>';
                htmlBody += 'Thank you for your attention to this.<br><br>Regards,<br>Deal Desk Team';
                semail.sethtmlBody(htmlBody);
                mails.add(semail);
            }
        }
        
        if (!Test.isRunningTest() && mails.size()>0 ){
        	Messaging.SendEmailResult[] results =  Messaging.sendEmail(mails, false);
        }
    }
    
    public static void sendErrorNotificationEmail (String batchName, String errorMsgs) {
        system.debug(batchName +' => '+ errorMsgs);
        //send email if errors occurred
        if( String.isNotBlank (errorMsgs) && BatchProcessUtil.sendEmail == true){
   		
            Messaging.SingleEmailMessage mail;
            system.debug('error email');        
            mail = new Messaging.SingleEmailMessage();
            mail.setplaintextbody(errorMsgs);   
            mail.setsubject('Error Occured in '+ batchName +' - '+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email}); // label.Exception_Notification_Email
                        
             if(!Test.isRunningTest()){
                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false); 
            }
        }
    
    }
    
    //create Dynamic SOQL Filter
        public Static String initQuery(String query,String objectType,String logic){
        
        List<Master_Config__c> lstAFConfig = new List<Master_Config__c>();
        if(Master_Config__c.getAll() != null){
            lstAFConfig = Master_Config__c.getAll().values();   
        }
        else 
        return '';        
        
        String filterLogic = '';
        Map<String, String> dataSet = new Map<String, String>();
        
        for(Master_Config__c  lrc : lstAFConfig){
            if(lrc.Name.startsWithIgnoreCase(objectType) && !lrc.Name.contains('FilterLogic')){            
                String fieldValueSet = '';
                if( String.isNotBlank(lrc.QueryText__c) ){
                    fieldValueSet = ' '+lrc.QueryText__c+' ';
                }else if(lrc.FieldType__c.equalsIgnoreCase('number') || lrc.FieldType__c.equalsIgnoreCase('boolean')){
                    fieldValueSet = ' '+lrc.FieldName__c+' '+ lrc.FieldOperator__c+' '+lrc.FieldValue__c+' ';
                }else {   
                    if(lrc.FieldOperator__c.equalsIgnoreCase('not like')){              
                        fieldValueSet = ' ( NOT '+lrc.FieldName__c+' like \''+lrc.FieldValue__c+'\' ) ';
                    }else {
                        fieldValueSet = ' '+lrc.FieldName__c+' '+ lrc.FieldOperator__c+' \''+lrc.FieldValue__c+'\' ';
                    }
                }
                system.debug(' field value set > '+fieldValueSet );
                dataSet.put(lrc.Name.toLowerCase(), fieldValueSet);    
            } 
            if(lrc.Name.equalsIgnoreCase(objectType+logic+'FilterLogic')){
                filterLogic = lrc.FilterLogic__c.toLowerCase();
            }              
        }
        system.debug('filterLogic '+filterLogic );
        system.debug(' dataSet '+dataSet);
        for(String fieldIndex : dataSet.keySet()){
            filterLogic = filterLogic.replace(fieldIndex, dataSet.get(fieldIndex));    
        }
        
        if(String.isNotBlank(filterLogic)){
            query +=filterLogic;  
        }
        System.debug(' Query -- '+query);
        
        return query;
    }    

}