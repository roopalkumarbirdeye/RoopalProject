global class Batch_DebookRisksEmail implements Database.Batchable<sObject>, Database.Stateful  {
    public string query;
    public string sendNotificationTo;
    MAP<STRING,LIST<OPPORTUNITY>> mapEntityVsOpp = new  MAP<STRING,LIST<OPPORTUNITY>>();
    MAP<STRING,LIST<OPPORTUNITY>> mapRepVsOpp = new  MAP<STRING,LIST<OPPORTUNITY>>();
    MAP<STRING,LIST<OPPORTUNITY>> mapSegmentEntityOpp = new  MAP<STRING,LIST<OPPORTUNITY>>();
    public static MAP<STRING,Decimal> mapISOCodeConvRate;
    public static Id oweaId = [select Id from OrgWideEmailAddress where Address = 'admin@birdeye.com' limit 1].Id;


    global Batch_DebookRisksEmail(String orderby, String notifyTo){
        try{
            this.sendNotificationTo = notifyTo;
            this.query = strQuery(notifyTo);          
            /*query=' SELECT ID,Doc_Call_Type__c,CloseDate,Billing_Frequency__c,Opportunity_Sales_Segment__c,Owner.Name, Owner.Email,Owner.Manager.Name,Owner.Manager.Email,AccountId,Account.Name,Account.CurrencyIsoCode, Account.Birdeye_Entity__c, Account.Onboard_Status__c, Account.Health_Score__c,Account.Original_Contract_Start_Date__c, Account.Total_Past_Due__c, Account.ACV__c, Account.Integration_Status__c, Account.Number_of_Children__c ,Account.Quantity__c, Account.Active_locations_in_Dashboard__c FROM OPPORTUNITY '; 
            query += ' WHERE TYPE=\'New Business\' AND Subscription_Plan__c NOT IN (\'Pilot\',\'Reseller Pilot\') AND isWon=true AND CloseDate=LAST_N_DAYS:180 AND (ACCOUNT.Total_Past_Due__c>0 OR ACCOUNT.Integration_Status__c NOT IN (\'Working\',\'Not Working\') OR Account.Onboard_Status__c=\'Reassigned to Sales\' )';
            query += ' '+orderby;*/
        
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail\n',e.getmessage()+'\n'+e.getStackTraceString());
 
        }
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){

        return Database.getQueryLocator(query);

    }
    
    global void execute(Database.BatchableContext BC, List<Opportunity> scope){
        
        try{
            SET<Id> accIds = new SET<Id>();
            MAP<Id,Decimal> mapAmountTrans = new  MAP<Id,Decimal>();
            for(Opportunity op : scope){
                if(op.ACCOUNTID!=null){
                    accIds.add(op.ACCOUNTID);
                }       
            }
            
            if(accIds.size()>0){
                for(AggregateResult agr : [SELECT recurly_v2__Account__c, SUM(recurly_v2__Amount__c) sumAmt from recurly_v2__Recurly_Transaction__c where recurly_v2__Status__c ='Success' and recurly_v2__Account__c=:accIds  Group by recurly_v2__Account__c]){
                    mapAmountTrans.put((Id)agr.get('recurly_v2__Account__c'),(Decimal)agr.get('sumAmt'));
                }
            }
            
            for(Opportunity op : scope){
                String reasonType = '';
                Decimal tranAmount = (mapAmountTrans.containsKey(op.AccountId)) ? mapAmountTrans.get(op.AccountId) : 0;
                if(op.Opportunity_Sales_Segment__c == 'Small Business'){
                        if(isReassigntoSales(op,op.Opportunity_Sales_Segment__c)){
                            reasonType='<br>Reassigned to Sales OB<br>AND';
                        }
                        
                        if(isPassedDue(op,op.Opportunity_Sales_Segment__c,tranAmount)){
                            reasonType +='<br>Past Due<br>AND';
                        }
                        
                        if(isNotIntegratedAU(op)){
                            reasonType += '<br>Not Integrated AU Deal<br>AND';
                        }
                
                
                }else if (op.Opportunity_Sales_Segment__c == 'Mid Market' || op.Opportunity_Sales_Segment__c == 'Commercial' || op.Opportunity_Sales_Segment__c == 'Enterprise' ){
                    if(isReassigntoSales(op,op.Opportunity_Sales_Segment__c)){
                        reasonType='<br>Reassigned to Sales OB<br>AND';
                    }
                    
                    if(isPassedDue(op,op.Opportunity_Sales_Segment__c,tranAmount)){
                        reasonType +='<br>Past Due<br>AND';
                    }
                    
                    if(isNotIntegratedAU(op)){
                        reasonType += '<br>Not Integrated AU Deal<br>AND';
                    }
                
                
                }else if(op.Opportunity_Sales_Segment__c == 'Channel'){
                    if(isReassigntoSales(op,op.Opportunity_Sales_Segment__c)){
                        reasonType='<br>Reassigned to Sales OB<br>AND';
                    }
                    
                    if(isPassedDue(op,op.Opportunity_Sales_Segment__c,tranAmount)){
                        reasonType +='<br>Past Due<br>AND';
                    }
                    
                    if(isMinimalLicense(op)){
                        reasonType += '<br>Minimal Licenses not added<br>AND';
                    }
                }
                
                if(reasonType!=''){
                    reasonType = reasonType.substring(4,reasonType.length()-7);
                    op.Doc_Call_Type__c = reasonType;
                    String key = op.Opportunity_Sales_Segment__c+'-'+op.Account.Birdeye_Entity__c;
                    if(sendNotificationTo=='ManagerNotify'){
                        if(mapSegmentEntityOpp.containsKey(key)){
                            mapSegmentEntityOpp.get(key).add(op);
                        }else{
                            mapSegmentEntityOpp.put(key, new List<Opportunity>{op});
                        }
                    }
                    if(sendNotificationTo=='RepNotify'){
                        if(mapRepVsOpp.containsKey(op.Owner.Email)){
                            mapRepVsOpp.get(op.Owner.Email).add(op);
                        }else{
                            mapRepVsOpp.put(op.Owner.Email, new List<Opportunity>{op});
                        }
                    }
                    //SalesLeader
                    if(sendNotificationTo=='SalesLeader'){
                        if(mapEntityVsOpp.containsKey(op.Account.Birdeye_Entity__c)){
                            mapEntityVsOpp.get(op.Account.Birdeye_Entity__c).add(op);
                        }else{
                            mapEntityVsOpp.put(op.Account.Birdeye_Entity__c, new List<Opportunity>{op});
                        }
                    }
                    

                }
    
            }
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.execute'); 
 
        }
    
    }
    
    
    // Reassigned to Sales
    public static boolean isReassigntoSales(Opportunity opp, String segment){
        Boolean reassigntoSales = false;
        try{
            Integer totalDays =  (Date.valueOf(opp.CloseDate)).daysBetween(Date.valueOf(system.today()));
            
            if(opp.Account.Onboard_Status__c=='Reassigned to Sales'){
                if(segment=='Small Business' && totalDays <= 120){
                    reassigntoSales = true;     
                }else if((segment== 'Mid Market' || segment == 'Commercial' || segment== 'Enterprise' || segment== 'Channel') && totalDays <= 180){
                    reassigntoSales = true;
                }
            }
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.isReassigntoSales\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.isReassigntoSales'); 
 
        }
        return reassigntoSales;

    }
    
    // Not Integrated AU Deal
    public static boolean isNotIntegratedAU(Opportunity opp){
    
        Boolean isIntegrated = false;
        try{            
            if(!(opp.Account.Integration_Status__c=='Working' || opp.Account.Integration_Status__c=='Not Working')){
                Integer totalDays =  (Date.valueOf(opp.CloseDate)).daysBetween(Date.valueOf(system.today()));
                if(totalDays >= 10 && totalDays <= 90 && opp.Account.Birdeye_Entity__c=='Birdeye AU'){
                    isIntegrated = true;        
                }
            }
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.isNotIntegratedAU\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.isNotIntegratedAU'); 
 
        }
        return isIntegrated;

    }
    
        
    // Past Due 
    public static boolean isPassedDue(Opportunity opp, String segment,Decimal totalPaid){
    
        Boolean passedDue = false;
        try{
            Integer totalDays =  (Date.valueOf(opp.CloseDate)).daysBetween(Date.valueOf(system.today()));
            if(opp.Account.Total_Past_Due__c!=null && opp.Account.Total_Past_Due__c>0 && totalDays <= 180){
                if(segment== 'Channel'){
                    passedDue = true;       
                }else if(segment=='Small Business' && opp.Account.Birdeye_Entity__c!=null && opp.Account.Birdeye_Entity__c=='Birdeye US' && totalPaid < (opp.Account.ACV__c/4)){
                    passedDue = true;
                    
                }else if(segment=='Small Business' && opp.Account.Birdeye_Entity__c!=null && (opp.Account.Birdeye_Entity__c=='Birdeye AU' || opp.Account.Birdeye_Entity__c=='Birdeye UK') && totalPaid < (opp.Account.ACV__c/2)){
                    passedDue = true;
                    
                }else if((segment== 'Mid Market' || segment == 'Commercial' || segment== 'Enterprise') && totalPaid < (opp.Account.ACV__c/2)){
                    passedDue = true;
                }
            }
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.isPassedDue\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.isPassedDue'); 
 
        }
        return passedDue;

    }
    
    
    // Minimal Licenses not added
    public static boolean isMinimalLicense(Opportunity opp){
        Boolean isMinimal = false;
        try{
            Integer totalDays =  (Date.valueOf(opp.CloseDate)).daysBetween(Date.valueOf(system.today()));            
            if(totalDays >= 10 && totalDays <= 90 && opp.Account.Active_locations_in_Dashboard__c!=null && opp.Account.Quantity__c!=null && opp.Account.Quantity__c>0 && (opp.Account.Active_locations_in_Dashboard__c/opp.Account.Quantity__c) < 0.7){
                isMinimal = true;       
            }
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.isMinimalLicense\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.isMinimalLicense'); 
        }
        
        return isMinimal;
    }
    
    public static void RepsEmails(Map<String,List<Opportunity>> mapListOpps){
        try{
            Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='NextStepsForAccREPEmailTemp' LIMIT 1];
            
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            for(String key : mapListOpps.keySet()){
                if(mapListOpps.containsKey(key)){
                    LIST<Opportunity> opp = mapListOpps.get(key);
                    if(opp!=null && opp.size()>0){              
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        mail.setToAddresses(new String[] {key});
                        mail.setOrgWideEmailAddressId(oweaId);                        
                        if(String.isNotBlank(opp[0].Owner.Manager.Email)){
                            mail.setCcAddresses(new String[] {opp[0].Owner.Manager.Email});
                        }
                        mail.setSubject('ALERT:Debook Risks New Business Deal (s) - '+opp[0].Owner.Name);
                        String messageBody = '<html><body>';
                        messageBody+='Hi '+opp[0].Owner.Name+',<br/><br/>';
                        messageBody+='Here are the deals that are at risk of debook with one or multiple reasons: <br/><br/>';
                        messageBody+= getTableBody(opp, false, false) +'<br/><br/>';
                        messageBody+='These new deals have not made required progress with reasons listed above. If this is not resolved, there are high chances of customers canceling their account with BirdEye or account getting debooked with or without cancellation.<br/><br/><b>Next steps for account/sales rep:</b><br/><br/>';
                        messageBody+= String.valueOf(mcs.Json_Data__c);
                        messageBody+='<br/><br/>Regards,<br/>';
                        messageBody+='Birdeye';
                        messageBody += '</html></body>';
                        mail.setHtmlBody(messageBody); 
                        allmsg.add(mail);
                    }
                }
            }
            Messaging.sendEmail(allmsg);
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.RepsEmails\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.RepsEmails'); 
        }
    }
    
    public static void SegmentEntityEmails(Map<String,List<Opportunity>> mapListOpps){
        try{
            
            Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='RisksEmailForSegmentEntity' LIMIT 1];
            MAP<STRING,LIST<EmailWrap>> mapWrap = new MAP<STRING,LIST<EmailWrap>>();
            LIST<EmailWrap> lsitEmailWrap = (LIST<EmailWrap>) System.JSON.deserialize(mcs.Json_Data__c, LIST<EmailWrap>.class);
            
            for(EmailWrap eWrap : lsitEmailWrap){
                if(mapWrap.containsKey(eWrap.keyLabel)){
                    mapWrap.get(eWrap.keyLabel).add(eWrap);
                }else{
                    mapWrap.put(eWrap.keyLabel, new LIST<EmailWrap> {eWrap});
                }
            }
            
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            for(String key : mapListOpps.keySet()){
                String recipentName = '';
                String[] emails = new String[]{};
                if(mapListOpps.containsKey(key)){
                    LIST<Opportunity> opp = mapListOpps.get(key);
                    if(opp!=null && opp.size()>0){
                        if(mapWrap.containsKey(key)){
                            
                            for(EmailWrap eWrap2 : mapWrap.get(key)){
                                emails.add(eWrap2.email);
                                if(recipentName!=''){
                                    recipentName += '/'; 
                                }
                                recipentName += eWrap2.name;
                            }
                        }
                        
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        if(emails.size()>0){
                            mail.setToAddresses(emails);
                            mail.setCcAddresses(new String[]{mcs.Value__c});
                        }else{
                            mail.setToAddresses(new String[]{mcs.Value__c});
                        }
                        mail.setOrgWideEmailAddressId(oweaId);                  
                        mail.setSubject('ALERT:Debook Risks New Business Deal (s) - '+key);
                        String messageBody = '<html><body>';
                        messageBody+='Hi '+recipentName+', <br/><br/>';
                        messageBody+='Here are the deals that are at risk of debook with one or multiple reasons:  <br/><br/>';
                        messageBody+= getTableBody(opp,false,true) +'<br/><br/>';
                        messageBody+='These new deals have not made required progress with reasons listed above. If this is not resolved, there are high chances of customers canceling their account with BirdEye or account getting debooked with or without cancellation.<br/><br/><b>Next steps for account/sales rep:</b> <br/><br/>';
                        messageBody+='Please work with your AE and resolve the issues. Feel free to reach out to segment onboarding leaders if you need assistance.<br/><br/>';
                        messageBody+='Regards,<br/>';
                        messageBody+='Birdeye';
                        messageBody += '</html></body>';
                        mail.setHtmlBody(messageBody); 
                        allmsg.add(mail);
                    }
                }
            }
            Messaging.sendEmail(allmsg);
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.SegmentEntityEmails\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.SegmentEntityEmails'); 
        }
    }
    
    public static void SalesLeaderEntityEmails(Map<String,List<Opportunity>> mapListOpps){
        try{
            Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='RisksEmailSalesLeader' LIMIT 1];
    
            LIST<EmailWrap> lsitEmailWrap = (LIST<EmailWrap>) System.JSON.deserialize(mcs.Json_Data__c, LIST<EmailWrap>.class);
            String[] emails = new String[]{};
            for(EmailWrap eWrap : lsitEmailWrap){
                emails.add(eWrap.email);
            }        
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(emails);
            mail.setOrgWideEmailAddressId(oweaId);
            mail.setSubject('ALERT: Global Debook Risks New Business Deal (s)');
            String messageBody = '<html><body>';
            messageBody+='Hi '+mcs.Value__c+',<br/><br/>';
            messageBody+='Here are the deals that are at risk of debook with one or multiple reasons: <br/><br/>';
            if(mapListOpps.containsKey('Birdeye US')){
                messageBody+='Entity= United States <br/><br/>';
                messageBody+= getTableBody(mapListOpps.get('Birdeye US'),true,true) +'<br/><br/>';
            }
            if(mapListOpps.containsKey('Birdeye AU')){
                messageBody+='Entity= Australia <br/><br/>';
                messageBody+= getTableBody(mapListOpps.get('Birdeye AU'),true,true) +'<br/><br/>';
            }
            
            if(mapListOpps.containsKey('Birdeye UK')){
                messageBody+='Entity= UK <br/><br/>';
                messageBody+= getTableBody(mapListOpps.get('Birdeye UK'),true,true) +'<br/><br/>';
            }
            
            messageBody+='These new deals have not made required progress with reasons listed above. If this is not resolved, there are high chances of customers canceling their account with BirdEye or account getting debooked with or without cancellation. <br/><br/><b>Next steps for account/sales rep:</b> <br/><br/>Please work with your managers and resolve the issues. Feel free to reach out to Vandana if you need assistance. <br/><br/>';
            messageBody+='Regards,<br/><br/>';
            messageBody+='Birdeye';
            messageBody += '</html></body>';
    
            mail.setHtmlBody(messageBody); 
    
            allmsg.add(mail);
            Messaging.sendEmail(allmsg);
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.SalesLeaderEntityEmails\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.SalesLeaderEntityEmails'); 
        }
        
    }
    
    public static string getTableBody(LIST<Opportunity> listOpp , boolean showManager,boolean showOwner){

        String htmlBody = '';
    
        try{
                
        
            htmlBody = '<table border="1" style="border-collapse: collapse">';
            
            htmlBody += '<tr>';
            htmlBody += '<th>Account</th>';
            htmlBody += '<th>Condition (s)</th>';
            if(showOwner==true){
                htmlBody += '<th>Opportunity Owner</th>';
            }
			htmlBody += '<th>Opportunity Owner Manager</th>';
            htmlBody += '<th>Sales Segment</th>';
            htmlBody += '<th>Past Due (USD)</th>';
            htmlBody += '<th>ACV (USD)</th>';
            htmlBody += '<th>Original Contract Start Date (mm/dd/yyyy)</th>';
            htmlBody += '<th>Onboard Status</th>';
            htmlBody += '<th>Adoption Score</th>';
            htmlBody += '</tr>';
        
            for(Opportunity op : listOpp){
                Decimal conversionRate = 1;
                if(op.Account.CurrencyIsoCode != 'USD' && mapISOCodeConvRate.containsKey(op.Account.CurrencyIsoCode)){
                    conversionRate = mapISOCodeConvRate.get(op.Account.CurrencyIsoCode);
                }
                htmlBody += '<tr>';
                htmlBody += '<td><a href="'+URL.getOrgDomainURL().toExternalForm()+'/'+op.Accountid+'">' + getStrValue(op.Account.Name) + '</a></td>';
                htmlBody += '<td>' + getStrValue(op.Doc_Call_Type__c) + '</td>';
                if(showOwner==true){
                    htmlBody += '<td>' + getStrValue(op.Owner.Name) + '</td>';
                }
                htmlBody += '<td>' + getStrValue(op.Owner.Manager.Name) + '</td>';

                
                op.ACCOUNT.Total_Past_Due__c = (op.ACCOUNT.Total_Past_Due__c==null) ? 0.00 : op.ACCOUNT.Total_Past_Due__c;
    
                htmlBody += '<td>' + getStrValue(op.Opportunity_Sales_Segment__c) + '</td>';
                htmlBody += '<td>' + (op.ACCOUNT.Total_Past_Due__c/conversionRate).setScale(0, RoundingMode.HALF_UP) + '</td>';
                htmlBody += '<td>' + (op.ACCOUNT.ACV__c/conversionRate).setScale(0, RoundingMode.HALF_UP) + '</td>';
                htmlBody += '<td>' + getStrDate(op.ACCOUNT.Original_Contract_Start_Date__c) + '</td>';
                htmlBody += '<td>' + getStrValue(op.ACCOUNT.Onboard_Status__c) + '</td>';
                htmlBody += '<td>' + getStrValue(op.ACCOUNT.Health_Score__c) + '</td>';
                
                htmlBody += '</tr>';
        
            }
       
            htmlBody += '</table>';
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.getTableBody\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.getTableBody'); 
        }
        return htmlBody;
    
    }
    
    
    public static string getStrDate(Date dateValue){
        String strData = '';
        if(dateValue!=null){
            Integer d = dateValue.day();
            Integer mo = dateValue.month();
            Integer yr = dateValue.year();
            strData= ''+mo+'/'+d+'/'+yr;
        }
        
        return strData;
    }
    
    public static string getStrValue(String strValue){
        
        String strData = (String.isBlank(strValue)) ? '' : strValue;
        return strData;
    }

    global void finish(Database.BatchableContext BC){
        try{
            
            mapISOCodeConvRate = new MAP<STRING,Decimal>();
            for(DatedConversionRate conv : [Select Id, IsoCode, StartDate, NextStartDate, ConversionRate from DatedConversionRate where NextStartDate >:date.today()]){
               mapISOCodeConvRate.put(conv.IsoCode,conv.ConversionRate); 
            }
            if(mapEntityVsOpp!=null && mapEntityVsOpp.values().size()>0){
                SalesLeaderEntityEmails(mapEntityVsOpp);
            }
            if(mapSegmentEntityOpp!=null && mapSegmentEntityOpp.values().size()>0){
                SegmentEntityEmails(mapSegmentEntityOpp);
            }
            if(mapRepVsOpp!=null && mapRepVsOpp.values().size()>0){
                RepsEmails(mapRepVsOpp);
            }
            
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail.finish\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_DebookRisksEmail.finish'); 
        }
        
    }
    
    public static string strQuery(String notifyTo){
        String queryVal='';
        try{
    
            Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='DebookRiskEmailQuery' LIMIT 1];
            QueryWrap objQueryWrap= (QueryWrap) System.JSON.deserialize(mcs.Json_Data__c, QueryWrap.class);
            
            queryVal= objQueryWrap.selectQuery+' '+objQueryWrap.whereQuery;
            if(notifyTo=='RepNotify'){
                queryVal+= ' '+objQueryWrap.orderbyRepEmail;
            }else if(notifyTo=='SalesLeader'){
                queryVal+= ' '+objQueryWrap.orderBySalesLeader;
            
            }else if(notifyTo=='ManagerNotify'){
                queryVal+= ' '+objQueryWrap.orderByManager;
            
            }
            system.debug('---->'+queryVal);
    
        
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Batch_DebookRisksEmail\n',e.getmessage()+'\n'+e.getStackTraceString());
 
        }
        return queryVal;
    }
    
    public class EmailWrap{
        public String keyLabel{set;get;}
        public String name{set;get;}
        public String email{set;get;}
        
    }
    
    public class QueryWrap{
        public String selectQuery{set;get;}
        public String whereQuery{set;get;}
        public String orderbyRepEmail{set;get;}
        public String orderBySalesLeader{set;get;}
        public String orderByManager{set;get;}
        
    }
}