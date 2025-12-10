({
    handleSearch: function(component, event, helper) {
        var searchKey = component.get("v.searchKey");
        console.log('searchKey in handleSearch ::'+searchKey);
        if(searchKey == '' || searchKey == null){
            component.set("v.userResults", []);
        }else{
            var action = component.get("c.getUsers");
            action.setParams({ searchKey: '%' + searchKey + '%' });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    component.set("v.userResults", response.getReturnValue());
                }
            });
            $A.enqueueAction(action); 
        }
    },

    handleUserSelect: function(component, event, helper) {
        var userId = event.target.getAttribute("data-user-id");
        var userResults = component.get("v.userResults");

        var selectedUser = userResults.find(function(user) {
            return user.Id === userId;
        });
        
        console.log('userId : '+userId);
        console.log('selectedUser : '+selectedUser);
        console.log('selectedUser : '+selectedUser.Name);
        
        component.set("v.searchKey", selectedUser.Name);
        component.set("v.userResults", []);
        // Set selected user in the component
        component.set("v.selectedUser", selectedUser);
        if(selectedUser){
            console.log('userId line 33 : '+userId);
            // Now, fire the event to notify the parent component
            var selectedUserEvent = component.getEvent("selectedUserEvent");
            //var selectedUserEvent = $A.get("e.c:selectedUserEvent");
            if (selectedUserEvent) {
                console.log('log test');
                selectedUserEvent.setParams({ "userData": userId });
                selectedUserEvent.fire();
            } else {
                console.error("selectedUserEvent is undefined or incorrect event name");
            }
        }else{
            console.error("selectedUser is undefined or incorrect name");
        }
    },
})