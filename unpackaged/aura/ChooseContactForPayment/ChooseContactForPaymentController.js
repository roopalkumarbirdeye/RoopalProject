({
    doInit : function(component, event, helper) {
        component.set('v.mycolumns', [
            {label: 'Contact Name', fieldName: 'linkName', type: 'url', 
             typeAttributes: {label: { fieldName: 'Name' }, target: '_blank'}},
            {label: 'Email', fieldName: 'Email', type: 'text'},
            {label: 'Phone', fieldName: 'Phone', type: 'Integer'}
        ]);
        
        helper.fetchContacts(component, event);
        helper.getSeniorityValues(component, event);
        helper.getDepartmentValues(component, event);
        //helper.GetAccount(componet,event);
        
    },
    handleRowSelect : function(component, event, helper) {
        var tableT = component.find("activeContactsTable");
        
        if (component.get("v.showNewContact")){
            tableT.set("v.selectedRows",null);
            return;
        }
        
        var selectedRows = event.getParam('selectedRows');
        console.log('selectedRowslength'+selectedRows.length);
        if(selectedRows.length == 0){
            component.set("v.DisablepaymentLink",true);
        }
        if(selectedRows.length == 1){
            component.set("v.oldSelectedRow",selectedRows[0]);
            component.set("v.selectedconts",selectedRows);
            component.set("v.DisablepaymentLink",false);
        }
        if(selectedRows.length >= 2){
            component.set("v.DisablepaymentLink",true);
            var original = component.get("v.oldSelectedRow");
            for (var i = 0; i < selectedRows.length; i++){
                
                if(original!=selectedRows[i]){
                    
                    var r = [];
                    r.push(selectedRows[i]);
                    tableT.set("v.selectedRows",r);
                    component.set("v.oldSelectedRow",selectedRows[i]);
                }
            }
        }
    },
    CreateContact : function(component, event, helper) {
        
        var isValidate = true;
        
        var Newconlist =component.get('v.NewContactList');

        var lastName = component.get("v.NewContactList.LastName");
        var titleVal = component.get("v.NewContactList.Title");
        var seniorityVal = component.get("v.NewContactList.Seniority_Level__c");
        var departmentVal = component.get("v.NewContactList.Department__c");
        
        
        if($A.util.isUndefinedOrNull(lastName) || $A.util.isUndefined(lastName) || $A.util.isEmpty(lastName)){
            isValidate = false;
            helper.showErrorToast(component, event, "Last Name is mandatory for creaing a contact");
        } 
                
        if($A.util.isUndefinedOrNull(titleVal) || $A.util.isUndefined(titleVal) || $A.util.isEmpty(titleVal)){
            isValidate = false;
            helper.showErrorToast(component, event, "Title is mandatory for creaing a contact");
        }      
        
        if($A.util.isUndefinedOrNull(seniorityVal) || $A.util.isUndefined(seniorityVal) || $A.util.isEmpty(seniorityVal)){
            isValidate = false;
            helper.showErrorToast(component, event, "Seniority is mandatory for creaing a contact");
        } 
        
        
        if($A.util.isUndefinedOrNull(departmentVal) || $A.util.isUndefined(departmentVal) || $A.util.isEmpty(departmentVal)){
            isValidate = false;
            helper.showErrorToast(component, event, "Department is mandatory for creaing a contact");
        } 
        
        
        
        component.set('v.NewContactList');
        Newconlist.AccountId =component.get('v.Accountid');
        component.set("v.NewContactList",Newconlist);
        //Calling server-side apex method
        
        if(isValidate)
        { 
            var action = component.get('c.createContact');
            
            action.setParams({
                "Con": component.get('v.NewContactList')
            });
            
            action.setCallback(this, function(response) {
                var state = response.getState();
                //alert(state);
                if (state === "SUCCESS") {
                    Newconlist.Name ='';
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        
                        title : 'Success',
                        message: 'The Record Created Successfully.',
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                    toastEvent.fire();   
                    
                }
                else if (state == 'Error') {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message:'Error in Creating Contact',
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                }
            });
            
            $A.enqueueAction(action);
            $A.get('e.force:refreshView').fire(); 
            let checked =component.set("v.showNewContact", false);
            
            //var isChecked = component.find("newContactCheckbox").get("v.checked");
            //component.set("v.DisclaimerValue", isChecked);
            
            component.find("newContactCheckbox").set("v.checked");
            helper.fetchContacts(component, event);
            
            /* component.set("v.NewContactList.FirstName", ""); 
        component.set("v.NewContactList.LastName", ""); 
        component.set("v.NewContactList.Email", ""); 
        component.set("v.NewContactList.Phone", ""); 
        */
        }
    },
    
    createNewContact : function(component, event, helper){
         component.set("v.NewContactList.FirstName", ""); 
        component.set("v.NewContactList.LastName", ""); 
        component.set("v.NewContactList.Email", ""); 
        component.set("v.NewContactList.Phone", ""); 
        let checked = component.find("newContactCheckbox").get("v.checked");
        if (checked){
            var table = component.find("activeContactsTable");
            table.set("v.selectedRows",null);
        }
        component.set("v.showNewContact", checked);
       
        
    },
    showSelectedName : function(component, event, helper) {
        
        var records = component.get("v.selectedconts");
        for ( var i = 0; i < records.length; i++ ) {
            
            alert(records[i].Name);
            
        }
    },
    
    closeModel: function(component, event, helper) {
        component.set("v.ShowContactforpayment", false);
    },
    
    submitDetails: function(component, event, helper) {
        component.set("v.DisablepaymentLink",true);
        var selectedcontsnew =component.get("v.selectedconts");
        
        var showNewContactnewbutton = component.get("v.showNewContact");
        console.log('selectedcontsnew'+selectedcontsnew);
        console.log('showNewContactnewbutton'+showNewContactnewbutton);
        
        
        
        if(selectedcontsnew.length == 1 && showNewContactnewbutton != true ){
            var selectedcontsnewid =component.get("v.selectedconts")[0].Id; 
            var action = component.get("c.Paymentlinkmethod");
            
            action.setParams({ 
                "OpportunityId": component.get("v.recordId"),
                "contactId":selectedcontsnewid
            });
            
            action.setCallback(this, function(response) {
                console.log('response'+ response.getReturnValue());
                var responsevalue =response.getReturnValue();
                var state = response.getState();
                var substring ='successfully';
                var stringifyresponse =JSON.stringify(response);
                //console.log('Responseobject'+response.getReturnValue().[0]);
                console.log('state23'+state);
                 console.log('Sucessresponse'+responsevalue['Success']);
                 console.log('Errorresponse'+responsevalue['Error']);
                //console.log('response23'+response.get('status'));
                console.log('stringifyresponse'+stringifyresponse);
                 
                if(state === "SUCCESS"){
                if (responsevalue['Success']!= null ) {
                    component.set("v.DisablepaymentLink",true);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: responsevalue['Success'],
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                    toastEvent.fire(); 
                    component.set("v.ShowContactforpayment", false);
                    var event = component.getEvent("cmpEvent2"); 
                    
                    //fire the event    
                    event.fire();
               }    
                else if (responsevalue['Error'] !=null) {
                    var errors = response.getError();
                    component.set("v.DisablepaymentLink",true);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message: responsevalue['Error'] ,
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                    // component.set("v.ShowContactforpayment", false);
                    component.set("v.DisablepaymentLink",false);
                  
                }
            }
                else {
                    
                     var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error',
                        message: 'API Link Fail',
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                    toastEvent.fire(); 
                    component.set("v.DisablepaymentLink",false);
                }
                
            });
            
            $A.enqueueAction(action);
            
            
            
        } 
        else {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title : 'Error',
                message:'Please select one contact for send payment link',
                duration:' 5000',
                key: 'info_alt',
                type: 'error',
                mode: 'pester'
            });
            toastEvent.fire();
        }
    },
    
    handleOnChangeSeniority : function(component, event, helper) {
        var seniority = component.get("v.NewContactList.Seniority_Level__c");
        alert(seniority);
    },
    
    handleOnChangeDepartment : function(component, event, helper) {
        var department = component.get("v.NewContactList.Department__c");
        alert(department);
    },
   
})