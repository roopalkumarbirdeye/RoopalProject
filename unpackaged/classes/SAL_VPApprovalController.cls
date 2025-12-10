public class SAL_VPApprovalController {

    public Id opportunityId {get;set;}
    public String linkUrl {get;set;}
    public String oppName {get;set;}
    public LIST<SAL_WrapClass> listSAL_WrapClass {get;set;}
    
    @auraEnabled
    public static String getOpportunityData(String oppId){
        String message = 'Success';
        try{
        
            LIST<SAL_WrapClass> listSAL_WrapClass = new LIST<SAL_WrapClass>();
            Opportunity oppObject = new Opportunity();
            for(Opportunity opp : [SELECT Id,Type,Opportunity_Sales_Segment__c, Intent_Timing_Exception_Approved__c,SAL_VP_Approval_Response__c,SQL_VP_Approval_Status__c,Who_Attended_the_Discovery__c, Challenges__c,Benefit_Attempts_to_fix__c,Economic_Impact__c,ROI_Budget__c,Personal_Priority__c,Intent_Timing__c,Decision_Process__c,Decision_Criteria__c,(SELECT Id,Contact_Name__c FROM OpportunityContactRoles WHERE Role='Decision Maker') FROM Opportunity WHERE Id=:oppId]){
                String decisionMaker = '';

              
                if(opp.Intent_Timing_Exception_Approved__c == false && opp.Type=='New Business' &&  opp.Opportunity_Sales_Segment__c!='Small Business'){
                    if((opp.Opportunity_Sales_Segment__c=='Commercial' || opp.Opportunity_Sales_Segment__c=='Enterprise') && opp.Intent_Timing__c=='6+ months'){
                        message = 'The Intent: Timing for this opportunity is more than six months. Opportunities with only up to 6 months timing can be submitted for approval';
                        return message;
                    }
                    
                    if((opp.Opportunity_Sales_Segment__c=='Mid Market' || opp.Opportunity_Sales_Segment__c=='Channel') && (opp.Intent_Timing__c=='6 months' || opp.Intent_Timing__c=='6+ months')){
                        message = 'The Intent: Timing for this opportunity is more than four months. Opportunities with only up to 4 months timing can be submitted for approval';
                        return message;
                    }
                    
                    
                }
                
                if(!String.isBlank(opp.SAL_VP_Approval_Response__c)){
                    listSAL_WrapClass = (LIST<SAL_WrapClass>) JSON.deserialize(opp.SAL_VP_Approval_Response__c, LIST<SAL_WrapClass>.class);
                    for(SAL_WrapClass wrap: listSAL_WrapClass ){
                        if(wrap.fieldLabel=='Contact(s) Who Attended Discovery'){                
                            wrap.fieldValue = opp.Who_Attended_the_Discovery__c;
                        }/*else if(wrap.fieldLabel=='Benefit: Customer Pain - Verification'){
                             wrap.fieldValue = opp.Challenges__c;
                        }*/
                        else if(wrap.fieldLabel=='Benefit: Customer Pain & Attempts to Fix - Verification'){
                            wrap.fieldValue = opp.Benefit_Attempts_to_fix__c;
                        }else if(wrap.fieldLabel=='ROI: Quantified Cost of Pain - Verification'){
                            wrap.fieldValue = opp.Economic_Impact__c;
                        }else if(wrap.fieldLabel=='ROI: Budget - Verification'){
                            wrap.fieldValue = opp.ROI_Budget__c;
                        }else if(wrap.fieldLabel=='Intent: Personal Priority/Critical event - Verification'){
                            wrap.fieldValue = opp.Personal_Priority__c;
                        }else if(wrap.fieldLabel=='Intent: Timing - Verification'){
                            //wrap.fieldValue = opp.Intent_Timing__c;
                        }else if(wrap.fieldLabel=='Decision Process - Verification'){
                            wrap.fieldValue = opp.Decision_Process__c;
                        }else if(wrap.fieldLabel=='Decision Criteria - Verification'){
                            wrap.fieldValue = opp.Decision_Criteria__c;
                        }
                    }
                }else{
                    listSAL_WrapClass.add(new SAL_WrapClass(1, 'Contact(s) Who Attended Discovery' ,opp.Who_Attended_the_Discovery__c ));
                    //listSAL_WrapClass.add(new SAL_WrapClass(2, 'Benefit: Customer Pain - Verification', opp.Challenges__c));
                    listSAL_WrapClass.add(new SAL_WrapClass(2, 'Benefit: Customer Pain & Attempts to Fix - Verification' ,opp.Benefit_Attempts_to_fix__c));
                    listSAL_WrapClass.add(new SAL_WrapClass(3, 'ROI: Quantified Cost of Pain - Verification' ,opp.Economic_Impact__c));
                    listSAL_WrapClass.add(new SAL_WrapClass(4, 'ROI: Budget - Verification' ,opp.ROI_Budget__c));
                    listSAL_WrapClass.add(new SAL_WrapClass(5, 'Intent: Personal Priority/Critical event - Verification' ,opp.Personal_Priority__c));
                    listSAL_WrapClass.add(new SAL_WrapClass(6, 'Decision Process - Verification' ,opp.Decision_Process__c));
                    listSAL_WrapClass.add(new SAL_WrapClass(7, 'Decision Criteria - Verification' ,opp.Decision_Criteria__c));
                    //listSAL_WrapClass.add(new SAL_WrapClass(7, 'Intent: Timing - Verification' ,opp.Intent_Timing__c));
                    
                }
                
                oppObject.Id = opp.Id;
                oppObject.SAL_VP_Approval_Response__c = json.serialize(listSAL_WrapClass);
            }
            update oppObject;
            
        }catch (Exception ex){
            system.debug(ex.getStackTraceString() + ex.getMessage());
            message = ex.getMessage() ;
        }
    
        return message ;
    
    }
    
    @auraEnabled
    public static String sendEmailForSALVPApproval(String oppId){
        String message = 'Success';
        try{
            LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id,Owner.ManagerId,Owner.Manager.Email,Owner.Manager.Name,StageName,SQL_VP_Approval_Status__c, Sales_VP_SAL_Approval_Status__c,Type,Owner.Name,Name,Opportunity_Sales_Segment__c,Account_Name__c,Account.Birdeye_Entity__c,SAL_VP_Approval_Response__c,LastModifiedby.Name,OwnerId,Discovery_Complete_Approval_Submitted__c FROM OPPORTUNITY WHERE ID=:oppId]);
            //Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='SAL_VP_APPROVAL_EMAIL' LIMIT 1];
            //LIST<EmailWrap> lsitEmailWrap = (LIST<EmailWrap>) System.JSON.deserialize(mcs.Json_Data__c, LIST<EmailWrap>.class);
            MAP<STRING,LIST<EmailWrap>> mapWrap = new MAP<STRING,LIST<EmailWrap>>();
            String[] emails = new String[]{};            
            String recipentName = '';
            if(listOPP[0].Owner.ManagerId != null){
                emails.add(listOPP[0].Owner.Manager.Email);
                recipentName =listOPP[0].Owner.Manager.Name;
            }
            
            /*for(EmailWrap eWrap : lsitEmailWrap){
                if(eWrap.keyLabel == listOPP[0].Account.Birdeye_Entity__c+'-'+listOPP[0].Opportunity_Sales_Segment__c){
                   emails.add(eWrap.email);
                   recipentName =eWrap.name;
                }
            }*/
           
            SET<ID> userId = new SET<ID>();
            for(USER usr : [SELECT ID,Name,Email,DelegatedApproverId FROM USER where DelegatedApproverId!=null AND Email=:emails]){
                if(usr.DelegatedApproverId !=null && String.valueOf(usr.DelegatedApproverId).substring(0,3)=='005'){
                    userId.add(usr.DelegatedApproverId);
                }
                
            }
            String[] ccEmails = new String[]{};
            for(USER usr : [SELECT ID,Name,Email,DelegatedApproverId FROM USER where Id=:userId]){
                ccEmails.add(usr.Email);
            }
            String subject = 'SAL Approval for -'+listOPP[0].Type+'-'+listOPP[0].Account_Name__c;
            
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(emails);
            if(ccEmails.size()>0){
                mail.setCcAddresses(ccEmails);
            }
            
            //mail.setOrgWideEmailAddressId(oweaId);
            mail.setSubject(subject);
            String messageBody = '<html><body>';
            messageBody+='Hi '+recipentName+',<br/><br/>';
            if((listOPP[0].Sales_VP_SAL_Approval_Status__c=='Rejected' && listOPP[0].StageName=='Discovery') || (listOPP[0].SQL_VP_Approval_Status__c =='Rejected' && listOPP[0].StageName=='Align')){
                messageBody+='Discovery has been completed on the following opportunity. Please review and approve/reject the Discovery fields and provide comments.<br/><br/>';
            }else{
                messageBody+='Discovery has been completed on the following opportunity. Please review and approve/reject the Discovery fields and provide comments.<br/><br/>';
            }
            messageBody+='Click on the Opportunity <a href="'+URL.getOrgDomainURL().toExternalForm()+'/'+oppId+'">'+listOPP[0].Name+'</a> to review the SAL approval form.<br/><br/>';
            messageBody+= getTableBody(listOPP[0].SAL_VP_Approval_Response__c,listOPP[0]) +'<br/><br/>';            
            messageBody+='Regards,<br/>';
            messageBody+= listOPP[0].Owner.Name;
            messageBody += '</html></body>';
            
            mail.setHtmlBody(messageBody); 
            
            allmsg.add(mail);
            Messaging.sendEmail(allmsg);
            //EmailTemplate et = [select Id, Name from EmailTemplate where DeveloperName = 'SAL_VP_APPROVAL_TEMPLATE' limit 1];
     
            Opportunity oppObject = new Opportunity();
            oppObject.Id = oppId;
            if(listOPP[0].StageName=='Align'){
                oppObject.SQL_VP_Approval_Status__c = 'In Progress';
            }else{
                oppObject.Sales_VP_SAL_Approval_Status__c = 'In Progress';
                if(listOPP[0].Discovery_Complete_Approval_Submitted__c == null) oppObject.Discovery_Complete_Approval_Submitted__c = System.now();
            }
            
            update oppObject;
        }catch (Exception ex){
            system.debug(ex.getStackTraceString() + ex.getMessage());
            message = ex.getMessage() ;
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > SAL_VPApprovalController.sendEmailForSALVPApproval\n',ex.getmessage()+'\n'+ex.getStackTraceString());

        }
    
        return message ;
    
    }
    
    @auraEnabled
    public static String salesVPResponse(String oppId,String response, String status){
        Savepoint sp = Database.setSavepoint();
        String message = 'Success';
        try{
            LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id, Type,StageName, LastmodifiedBy.Name,Sales_VP_SAL_Approval_Status__c,SQL_VP_Approval_Status__c,Discovery_Complete_Approval_Submitted__c  FROM OPPORTUNITY WHERE ID=:oppId]);
            Opportunity oppObject = new Opportunity();
            oppObject.Id = oppId;
            oppObject.SAL_VP_Approval_Response__c= response;
            if(listOPP[0].StageName=='Discovery'){
                oppObject.Sales_VP_SAL_Approval_Status__c = status;
                if(status=='Approved'){
                    oppObject.Sales_VP_Approval_Date__c = date.today();
                }
            }
            
            Boolean isAlignSQLAPPROVED = true;
            
            LIST<SAL_WrapClass> listSAL_WrapClass = (LIST<SAL_WrapClass>) JSON.deserialize(response  ,LIST<SAL_WrapClass>.class);

            for(SAL_WrapClass wrap : listSAL_WrapClass){
            
                if(wrap.fieldLabel=='Contact(s) Who Attended Discovery'){
                
                   
                    oppObject.Decision_Maker_Verified__c = wrap.approveStatus;
                }/*else if(wrap.fieldLabel=='Benefit: Customer Pain - Verification'){
                
                    oppObject.Benefit_Customer_Pain_Notes__c = wrap.remarks;
                    oppObject.Benefit_Customer_Pain_Verified__c = wrap.approveStatus;
                
                }*/else if(wrap.fieldLabel=='Benefit: Customer Pain & Attempts to Fix - Verification'){
                    oppObject.Benefit_Attempts_to_fix_Notes__c = wrap.remarks;
                    oppObject.Benefit_Attempts_to_fix_Verified__c = wrap.approveStatus;
                
                }else if(wrap.fieldLabel=='ROI: Quantified Cost of Pain - Verification'){
                
                    oppObject.RoI_Quantified_Cost_of_Pain_Notes__c = wrap.remarks;
                    oppObject.ROI_Quantified_Cost_of_Pain_Verified__c = wrap.approveStatus;
                    if(wrap.approveStatus!='Approved'){
                        isAlignSQLAPPROVED=false;
                    }
                
                }else if(wrap.fieldLabel=='ROI: Budget - Verification'){
                
                    oppObject.RoI_Budget_Notes__c = wrap.remarks;
                    oppObject.ROI_Budget_Verified__c = wrap.approveStatus;
                    if(wrap.approveStatus!='Approved'){
                        isAlignSQLAPPROVED=false;
                    }
                
                }else if(wrap.fieldLabel=='Intent: Personal Priority/Critical event - Verification'){
                
                  
                    oppObject.Intent_Personal_Priority_Critical_event__c = wrap.approveStatus;
                
                }else if(wrap.fieldLabel=='Intent: Timing - Verification'){
                
                   
                    oppObject.Intent_Timing_Verified__c = wrap.approveStatus;
                
                }else if(wrap.fieldLabel=='Decision Process - Verification'){
                
        
                    oppObject.Decision_Process_Verified__c = wrap.approveStatus;
                }else if(wrap.fieldLabel=='Decision Criteria - Verification'){
           
                    oppObject.Decision_Criteria_Verified__c = wrap.approveStatus;
                }

            }
            
            if(isAlignSQLAPPROVED==true){
                oppObject.SQL_VP_Approval_Status__c='Approved';
            }else{
                if(listOPP[0].StageName=='Align'){
                    oppObject.SQL_VP_Approval_Status__c='Rejected';
                }
                
            }
            update oppObject;
            if(status=='Approved' || status=='In Progress'){
                SendNotificationToRep(oppId);
            }
            if(status=='Rejected'){
                SendNotificationToRep(oppId);
            
            }
        }catch (Exception ex){
            system.debug(ex.getStackTraceString() + ex.getMessage());
            message = ex.getMessage() ;
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > SAL_VPApprovalController.salesVPResponse\n',ex.getmessage()+'\n'+ex.getStackTraceString());

            Database.rollback(sp);
        }   
            
        return message ;
    }
    
    @auraEnabled
    public static String SendNotificationToRep(String oppId){
    
        LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id, Name,Party__c,StageName, Type, LastmodifiedBy.Name,Sales_VP_SAL_Approval_Status__c,SQL_VP_Approval_Status__c,Account_Name__c, SAL_VP_Approval_Response__c, OwnerId,Owner.Email,Owner.Manager.Email,Owner.Name  FROM OPPORTUNITY WHERE ID=:oppId]);
        
        String subject = '';
        if(listOPP[0].Sales_VP_SAL_Approval_Status__c=='Rejected'){
            subject = 'SAL VP Approval for -'+listOPP[0].Type+'-'+listOPP[0].Account_Name__c+' requires more information';
        }else{
            subject = 'SAL VP Approval for -'+listOPP[0].Type+'-'+listOPP[0].Account_Name__c+' is '+listOPP[0].Sales_VP_SAL_Approval_Status__c;
        }
        String[] ccEmails = new String[]{};
        String[] toEmails = new String[]{};
        List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        toEmails.add(listOPP[0].Owner.Email);
        mail.setToAddresses(toEmails);
        if((listOPP[0].Sales_VP_SAL_Approval_Status__c=='Rejected' && listOPP[0].StageName=='Discovery') || (listOPP[0].SQL_VP_Approval_Status__c=='Rejected' && listOPP[0].StageName=='Align')){
            if(listOPP[0].Party__c=='BDR'){
                ccEmails= Label.CC_BDR_USER.split(',');
            }
        
            if(listOPP[0].Owner.Manager.Email!=null){
                ccEmails.add(listOPP[0].Owner.Manager.Email);
            }
            if(ccEmails.size()>0){
                mail.setCcAddresses(ccEmails);
            }
        }
        
        mail.setSubject(subject);
        String messageBody = '<html><body>';
        messageBody+='Hi '+listOPP[0].Owner.Name+',<br/><br/>';
        if((listOPP[0].Sales_VP_SAL_Approval_Status__c=='Rejected' && listOPP[0].StageName=='Discovery') || (listOPP[0].SQL_VP_Approval_Status__c=='Rejected' && listOPP[0].StageName=='Align')){
            messageBody+='The following opportunities have been reviewed by '+listOPP[0].LastmodifiedBy.Name+' and require corrective action to move forward.<br/><br/>';
            messageBody+='Please see the form below for rejected field(s). Please re-discover the information sought in the rejected field(s) and resubmit for Discovery Approval.<br/><br/>';

        }else{
            messageBody+='The following opportunities have been reviewed and approved by '+listOPP[0].LastmodifiedBy.Name+'. Please feel free to conduct the demos and move the opportunity forward.<br/><br/>';

        }
        
        messageBody+='Click on the Opportunity <a href="'+URL.getOrgDomainURL().toExternalForm()+'/'+oppId+'">'+listOPP[0].Name+'</a> to review the SAL approval form.<br/><br/>';
        messageBody+= getTableBody(listOPP[0].SAL_VP_Approval_Response__c,listOPP[0]) +'<br/><br/>';            
        messageBody+= 'Regards,<br/>';
        messageBody+= listOPP[0].LastmodifiedBy.Name;
        messageBody += '</html></body>';
        
        mail.setHtmlBody(messageBody); 
        
        allmsg.add(mail);
        Messaging.sendEmail(allmsg);
        /*LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id,SAL_VP_Approval_Response__c,LastModifiedby.Name,OwnerId FROM OPPORTUNITY WHERE ID=:oppId]);
        EmailTemplate et = [select Id, Name from EmailTemplate where DeveloperName = 'SAL_VP_APPROVAL_STATUS_TEMPLATE' limit 1];
        Messaging.SingleEmailMessage semail = new Messaging.SingleEmailMessage ();
        semail.setSaveAsActivity(false);
        semail.setTargetObjectId(listOPP[0].OwnerId);
        semail.setWhatId(oppId);
        semail.setTemplateId(et.Id);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] {semail});*/
        return '';
    }

    @auraEnabled
    public static String getOppJsonData(String oppId){
       LIST<Opportunity> listOPP= [SELECT Id,StageName,SAL_VP_Approval_Response__c,SQL_VP_Approval_Status__c,Sales_VP_SAL_Approval_Status__c FROM Opportunity WHERE Id=:oppId limit 1];
       listOPP[0].SAL_VP_Approval_Response__c = listOPP[0].SAL_VP_Approval_Response__c.replaceAll(']\\\\n', ']<br>');
       system.debug('====>>>'+listOPP[0].SAL_VP_Approval_Response__c);
       return json.serialize(listOPP);       
    }
    
    @auraEnabled
    public static boolean getValidUserForApproval(String oppId){
            boolean userValid = false;
            LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id,Type,Owner.Name,Owner.Manager.Email,Owner.ManagerId,Name,Opportunity_Sales_Segment__c,Account_Name__c,Account.Birdeye_Entity__c,SAL_VP_Approval_Response__c,Sales_VP_SAL_Approval_Status__c,SQL_VP_Approval_Status__c,StageName,LastModifiedby.Name,OwnerId FROM OPPORTUNITY WHERE ID=:oppId]);
            Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='SAL_VP_APPROVAL_EMAIL' LIMIT 1];
            LIST<EmailWrap> lsitEmailWrap = (LIST<EmailWrap>) System.JSON.deserialize(mcs.Json_Data__c, LIST<EmailWrap>.class);
            String[] emails = new String[]{};
            for(EmailWrap eWrap : lsitEmailWrap){
                if(eWrap.keyLabel == listOPP[0].Account.Birdeye_Entity__c+'-'+listOPP[0].Opportunity_Sales_Segment__c){
                   emails.add(eWrap.email);
                }
            }
                if(listOPP[0].Owner.ManagerId!=null){
                    emails.add(listOPP[0].Owner.Manager.Email);
                }
            
             SET<ID> userId = new SET<ID>();
            for(USER usr : [SELECT ID,Name,Email,DelegatedApproverId FROM USER where DelegatedApproverId!=null AND Email=:emails]){
                if(usr.DelegatedApproverId !=null && String.valueOf(usr.DelegatedApproverId).substring(0,3)=='005'){
                    userId.add(usr.DelegatedApproverId);
                }
                
            }
            for(USER usr : [SELECT ID,Name,Email,DelegatedApproverId FROM USER where Id=:userId]){
                emails.add(usr.Email);
            }
            
            LIST<String> SAL_VP_PROFILE_PERMISSION = Label.SAL_VP_Approval_Profie.split(',') ;
            if(emails.contains(UserInfo.getUserEmail())){
                userValid = true;
            }else if(SAL_VP_PROFILE_PERMISSION.contains(userinfo.getProfileId())){
                userValid = true;
            }
            if(listOPP[0].Sales_VP_SAL_Approval_Status__c=='Approved' && listOPP[0].StageName=='Discovery'){
                userValid = false;
            }
            if(listOPP[0].SQL_VP_Approval_Status__c=='Approved' && listOPP[0].StageName=='Align'){
                userValid = false;
            }
    
       return userValid;
    }
    
    public LIST<SAL_WrapClass> getSalData(){
        linkUrl = System.URL.getSalesforceBaseUrl().toExternalForm()+'/'+opportunityId ;
        listSAL_WrapClass = new LIST<SAL_WrapClass>();
        LIST<Opportunity> listOpp = [SELECT Id,Name,SAL_VP_Approval_Response__c  FROM Opportunity WHERE Id=:opportunityId limit 1];
        if(listOpp.size()>0){
            oppName = listOpp[0].Name;
            listSAL_WrapClass = (LIST<SAL_WrapClass>) JSON.deserialize(listOpp[0].SAL_VP_Approval_Response__c  ,LIST<SAL_WrapClass>.class);
        }
       return listSAL_WrapClass;
    }
    
    public static string getTableBody(String SAL_VP_Approval_Response, Opportunity opp){
        String htmlBody = '';
        
        try{
            LIST<SAL_WrapClass> listSAL_WrapClass  = (LIST<SAL_WrapClass>) JSON.deserialize(SAL_VP_Approval_Response, LIST<SAL_WrapClass>.class);
            htmlBody = '<table border="1" style="border-collapse: collapse">';
            
            htmlBody += '<tr>';
            htmlBody += '<th>Discovery Fields to be Verified</th>';
            htmlBody += '<th>Details Filled out During Discovery</th>';            
            htmlBody += '<th>Reviewer Comments</th>';
            htmlBody += '<th>Approval</th>';
            htmlBody += '</tr>';
        
            for(SAL_WrapClass contVar : listSAL_WrapClass  ){
                if((opp.StageName=='Align' && (contVar.fieldLabel=='ROI: Quantified Cost of Pain - Verification' || contVar.fieldLabel=='ROI: Budget - Verification')) || opp.StageName=='Discovery'){
                    htmlBody += '<tr>';
                    //htmlBody += '<td><a href="'+URL.getOrgDomainURL().toExternalForm()+'/'+op.Accountid+'">' + getStrValue(op.Account.Name) + '</a></td>';
                   
                    htmlBody += '<td>' +contVar.fieldLabel+ '</td>';
                    htmlBody += '<td>' +contVar.fieldValue+ '</td>';
                    htmlBody += '<td>' +contVar.remarks+ '</td>';
                    htmlBody += '<td>' +contVar.approveStatus+ '</td>';
                    
                    htmlBody += '</tr>';
                }
        
            }
            htmlBody += '</table>';
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > SAL_VPApprovalController.getTableBody\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'SAL_VPApprovalController.getTableBody'); 
        }
        return htmlBody;
    
    }

    public class SAL_WrapClass{
        @auraEnabled
        public Integer indexVal {get; set;}
        @auraEnabled
        public String fieldLabel {get; set;}
        //@auraEnabled
        //public String fieldAPI {get; set;}
        @auraEnabled
        public String fieldValue {get; set;}
        @auraEnabled
        public Boolean isApproved {get; set;}
        @auraEnabled
        public String approveStatus {get; set;}
        @auraEnabled
        public String remarks {get; set;}
        
        public SAL_WrapClass(Integer indVal, String labelName, String fieldValue){
            this.indexVal=indVal;
            this.fieldLabel = labelName;
            //this.fieldAPI = ApiName;
            this.fieldValue = fieldValue;
            this.approveStatus = '';
            this.isApproved = false;
            this.remarks = '';
            
        }
    }
    
    public class EmailWrap{
        public String keyLabel{set;get;}
        public String name{set;get;}
        public String email{set;get;}
        
    }

}