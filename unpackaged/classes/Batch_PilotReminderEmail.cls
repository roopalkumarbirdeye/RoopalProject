public class Batch_PilotReminderEmail implements Database.Batchable<SObject>, Database.Stateful, Schedulable {

    // For error tracking
    private List<String> errorMessages = new List<String>();
    List<Account> accountsToSendTo = new List<Account>();

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date targetDate = Date.today().addDays(10);

        String query = 'SELECT Id, Name, Current_Contract_End_Date__c,AccountNumber ' +
                       'FROM Account ' +
                       'WHERE Current_Contract_End_Date__c = :targetDate ' +
                       'AND Active_Subscription__c = true ' +
                       'AND Customer_Type__c = \'Pilot\' ' +
                       'AND Subscription_Plan__c LIKE \'%Pilot%\'';

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {
        if (scope.isEmpty()) {
            return;
        }

        try {
            // Query latest opportunities for accounts in scope
            Map<Id, Opportunity> latestOppByAccount = new Map<Id, Opportunity>();

            List<Opportunity> opps = [
                SELECT Id, AccountId, OwnerId, Owner.Name, CreatedDate
                FROM Opportunity
                WHERE AccountId IN :scope
                AND Type = 'New Business'
                AND IsClosed = false
                ORDER BY CreatedDate DESC
            ];

            for (Opportunity opp : opps) {
                if (!latestOppByAccount.containsKey(opp.AccountId)) {
                    latestOppByAccount.put(opp.AccountId, opp);
                }
            }

            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

            for (Account acc : scope) {
                Opportunity opp = latestOppByAccount.get(acc.Id);
                if (opp != null) {
                    try {
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setTargetObjectId(opp.OwnerId);
                        email.setSaveAsActivity(false);

                        String body = 'Hi ' + opp.Owner.Name + ',<br/><br/>' +
                            'Heads up: The pilot for <b>' + acc.Name + '</b> is expiring in <b> 10 days </b>' +
                            '(on <b>' + acc.Current_Contract_End_Date__c.format() + '</b>). ' +
                            'Please connect with your champion and stakeholders to confirm next steps and position the expansion.<br/><br/>' +
                            'Now is the perfect time to:<br/>' +
                            '- Recap the value delivered so far<br/>' +
                            '- Confirm success criteria met<br/>' +
                            '- Outline the path to full rollout<br/><br/>' +
                            'Let me know if you need any support on materials, pricing, or exec alignment.<br/><br/>' +
                            '— Your RevOps team';

                        email.setSubject('Pilot Expiring Soon: ' + acc.Name);
                        email.setHtmlBody(body);
                        emails.add(email);
                        
                        accountsToSendTo.add(acc);
                        
                    } catch (Exception innerEx) {
                        errorMessages.add('AccountId: ' + acc.Id + ' - Error preparing email: ' + innerEx.getMessage());
                    }
                }
            }

            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails);
            }
            
            if (!accountsToSendTo.isEmpty()) {
                System.enqueueJob(new Queueable_PilotReminderCallout(accountsToSendTo));
            }

        } catch (Exception ex) {
            errorMessages.add('Batch execution error: ' + ex.getMessage());
        }
    }

    public void finish(Database.BatchableContext bc) {
        if (!errorMessages.isEmpty()) {
            // Log errors (custom object or debug logs - here using debug)
            for (String msg : errorMessages) {
                System.debug('Batch_PilotReminderEmail Error: ' + msg);
            }
        }
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new Batch_PilotReminderEmail(), 200);
    }
}