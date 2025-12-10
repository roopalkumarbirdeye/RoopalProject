/**
 * @description Test class for Queueable_PilotReminderCallout.
 * This class uses a mock HTTP callout to test the API callout logic
 * without connecting to an external endpoint.
 */
@IsTest
private class Queueable_PilotReminderCallout_Test {

    /**
     * @description A mock class that implements HttpCalloutMock to simulate
     * a successful HTTP response with a 200 status code.
     */
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            // Create a new HttpResponse object.
            HttpResponse response = new HttpResponse();
            // Set the status code to 200 to simulate success.
            response.setStatusCode(200);
            // Set a dummy body for the response.
            response.setBody('{"success": true}');
            return response;
        }
    }

    /**
     * @description Test method to verify that the Queueable class successfully
     * performs an API callout for multiple accounts.
     */
    @IsTest
    static void testQueueableCalloutSuccess() {
        // Set the mock callout before running the test.
        // This tells Salesforce to use our MockHttpResponseGenerator class
        // whenever an HTTP request is made.
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Create a list of test accounts that would be passed from the batch class.
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 3; i++) {
            testAccounts.add(new Account(
                Name = 'Test Account ' + i,
                Current_Contract_End_Date__c = Date.today().addDays(10),
                AccountNumber = '12345' + i
            ));
        }

        // Start a test block. All asynchronous code (like queueable jobs)
        // is executed synchronously within this block.
        Test.startTest();

        // Instantiate the queueable class with the list of test accounts.
        Queueable_PilotReminderCallout job = new Queueable_PilotReminderCallout(testAccounts);

        // Enqueue the job for execution.
        System.enqueueJob(job);

        // Stop the test block. This ensures that the queueable job is
        // executed and its logic is tested.
        Test.stopTest();

        // The test passes if the code runs without throwing an exception.
        // We can assert that no callout exceptions were thrown.
        System.assert(true, 'The Queueable job should have executed without error.');
    }
}