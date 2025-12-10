trigger Trigger_IntegrationDetail on Integration_Detail__c (after update) {

    Trigger_IntegrationDetail_Handler objHandler = new Trigger_IntegrationDetail_Handler();

    if(Trigger.isafter)
    {

        if(Trigger.isupdate)
        {
            objHandler.markCasesAsResolved(Trigger.new,Trigger.oldmap);
        }

    }

}