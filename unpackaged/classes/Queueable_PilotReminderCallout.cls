/**
 * @description A Queueable class to handle the asynchronous API callout for
 * pilot expiration alerts. This allows the callout to be made from a Batch
 * class without hitting synchronous governor limits.
 */
public class Queueable_PilotReminderCallout implements System.Queueable, Database.AllowsCallouts {

    // A list of accounts to process.
    private List<Account> accountsToProcess;

    /**
     * @description Constructor to pass the list of accounts from the Batch class.
     * @param accountsToProcess The list of Accounts.
     */
    public Queueable_PilotReminderCallout(List<Account> accountsToProcess) {
        this.accountsToProcess = accountsToProcess;
    }

    /**
     * @description The execute method where the HTTP callout is performed.
     * @param qc The QueueableContext.
     */
    public void execute(System.QueueableContext qc) {
        if (accountsToProcess == null || accountsToProcess.isEmpty()) {
            System.debug('No accounts to process for API callout.');
            return;
        }

        for (Account acc : accountsToProcess) {
            try {
                // Only proceed if the required fields are not null.
                if (acc.Name == null || acc.Current_Contract_End_Date__c == null || acc.AccountNumber == null) {
                    System.debug('Required data is missing for API callout for account Id: ' + acc.Id);
                    continue; // Skip to the next account
                }

                Http http = new Http();
                HttpRequest request = new HttpRequest();
                
                // Set the endpoint and headers
                request.setEndpoint('https://bizappsapi.birdeye.com/operations/ringcentral/send/pilotexpiringalert');
                request.setHeader('Accept', 'application/json');
                request.setHeader('Content-Type', 'application/json');
                request.setMethod('POST');
                
                // Prepare the JSON payload
                Map<String, Object> payload = new Map<String, Object>();
                payload.put('Name', acc.Name);
                payload.put('Current_Contract_End_Date__c', String.valueOf(acc.Current_Contract_End_Date__c));
                payload.put('AccountNumber', acc.AccountNumber);

                request.setBody(JSON.serialize(payload));

                // Send the request and process the response
                HttpResponse response = http.send(request);

                if (response.getStatusCode() == 200) {
                    System.debug('API Callout successful for Account: ' + acc.Name);
                    System.debug('Response Body: ' + response.getBody());
                } else {
                    System.debug('API Callout failed with status code: ' + response.getStatusCode());
                    System.debug('Response Body: ' + response.getBody());
                }

            } catch (Exception e) {
                System.debug('An error occurred during the API callout for account Id: ' + acc.Id + '. Error: ' + e.getMessage());
            }
        }
    }
}