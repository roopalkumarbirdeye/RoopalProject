({
    invoke : function(component, event, helper) {
        // Ensure the record ID is being passed correctly
        var recordId = component.get("v.recordId");
        console.log("recordId :: " + recordId);

        // If recordId exists, navigate to it
        if (recordId) {
            if (recordId.includes('006')) {
                var url = '/lightning/r/Opportunity/' + recordId + '/view';
                window.location.href = url;
            } else {
                var url = '/lightning/r/Contact/' + recordId + '/view';
                window.location.href = url;
            }
        } else {
            console.error("No record ID found!");
        }
    }
})