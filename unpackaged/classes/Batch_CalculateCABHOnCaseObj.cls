global class Batch_CalculateCABHOnCaseObj implements Database.Batchable<SObject>, Database.Stateful {
    
    Map<String, BusinessHours> mapBusinessHours = new Map<String, BusinessHours>();
    List<String> exception_List = new List<String>();
    String query;
    
    public Batch_CalculateCABHOnCaseObj() {
        for (BusinessHours bh : [SELECT Id, Name FROM BusinessHours WHERE Name IN ('Support Team', 'Support Team Australia')]) {
            mapBusinessHours.put(bh.Name, bh);
        }
        initQuery();
    }
    
    public void initQuery() {
        query = 'SELECT Id, Status, Status_Start_Time__c, Total_Status_Time_in_Business_Hours__c, BusinessHoursId, ' +
            'Account.BillingCountry ' +
            'FROM Case ' +
            'WHERE IsClosed = false AND Status_Start_Time__c != null ' +
            'AND (Status = \'New\' OR Status = \'In Support\')';
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Case> scope) {
        List<Case> casesToUpdate = new List<Case>();
        
        try {
            for (Case c : scope) {
                Id bhid;
                if (c.BusinessHoursId != null) {
                    bhid = c.BusinessHoursId;
                } else {
                    String country = (c.Account != null && c.Account.BillingCountry != null) 
                        ? c.Account.BillingCountry.toLowerCase() : '';
                    
                    if ((country == 'australia' || country == 'aus' || country == 'au') 
                        && mapBusinessHours.containsKey('Support Team Australia')) {
                        bhid = mapBusinessHours.get('Support Team Australia').Id;
                    } else if (mapBusinessHours.containsKey('Support Team')) {
                        bhid = mapBusinessHours.get('Support Team').Id;
                    }
                }
                
                if (bhid != null && c.Status_Start_Time__c != null) {
                    Long diffMillis = BusinessHours.diff(bhid, c.Status_Start_Time__c, System.now());
                    if (diffMillis != null && diffMillis > 0) {
                        Decimal elapsedHours = (Decimal.valueOf(diffMillis)).divide(3600000, 2);
                        
                        Decimal currentTotal = c.Total_Status_Time_in_Business_Hours__c == null 
                            ? 0 : c.Total_Status_Time_in_Business_Hours__c;
                        
                        c.Total_Status_Time_in_Business_Hours__c = currentTotal + elapsedHours;
                        
                        // Reset start time to now for next batch run
                        c.Status_Start_Time__c = System.now();
                        
                        casesToUpdate.add(c);
                    }
                }
            }
            
            if (!casesToUpdate.isEmpty()) {
                update casesToUpdate;
            }
            
        } catch (Exception ex) {
            exception_List.add(ex.getMessage() + '\n' + ex.getStackTraceString());
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        if (!exception_List.isEmpty()) {
            batchProcessUtil.sendErrorNotificationEmail(
                'Batch_CalculateCABHOnCaseObj',
                String.join(exception_List, '\n')
            );
        }
    }
}