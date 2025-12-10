({
    checkQCRecord : function(component, event) {
        var qcId = component.get("v.recordId");
        var action = component.get('c.checkQuotaCreditRecord');
        action.setParams({
                qcId : qcId                
            });
            
        action.setCallback(this,function(res){
            if (res.getState() === 'SUCCESS') {
                var response = res.getReturnValue();
                if(response == 'No Restriction For Split'){
                    component.set("v.message","");
                    component.set("v.isMessage",false);
                    component.set("v.messageType",'');
                }else if(response == 'Marketing User'){
                    component.set("v.message","You are not allowed to split this record as this is owned by Marketing User");
                    component.set("v.isMessage",true);
                    component.set("v.messageType",'warning');                    
                }else if(response == 'Owner Mismatch'){
                    component.set("v.message","Only Revops and finance should be able to Split the Record");
                    component.set("v.isMessage",true);
                    component.set("v.messageType",'warning');
                }else{
					component.set("v.message",response);
                    component.set("v.isMessage",true);
                    component.set("v.messageType",'error');
                }
                console.log(res.getReturnValue());
            } else if (res.getState() === 'ERROR'){
                var errors = res.getError();
                if(errors.length>0){
                    component.set("v.message",errors[0].message);
                    component.set("v.isMessage",true);
                    component.set("v.messageType",'error');
                    
                }
            }
        });
    	$A.enqueueAction(action);        
    },
    splitQCRecordCall : function(component, event) {
        var userId = '';
        if(component.get("v.userRec")!=null){
            userId = component.get("v.userRec").val;
        }        
        var qcId = component.get("v.recordId");
        var splitVal = component.get("v.splitVal");
        var action = component.get('c.splitQCRecord');
        action.setParams({
                qcId : qcId,
            	userId : userId,
                splitPercent : splitVal
                
            });
    
            action.setCallback(this,function(res){
                if (res.getState() === 'SUCCESS') {
                    var response = res.getReturnValue()
                    console.log(res.getReturnValue());
                    if(response.status=='success'){
                        component.set("v.message",'Split is successful.Please navigate to this <a href="/'+response.recId+'">link</a>to see the Split quota credit record.');
                    	component.set("v.isMessage",true);
                        component.set("v.splittedRecId",response.recId);
                        component.set("v.messageType",'confirm');
                        $A.get('e.force:refreshView').fire();
                    }
                    if(response.status=='error'){
                        component.set("v.message",response.message);
                    	component.set("v.isMessage",true);
                        component.set("v.messageType",'error');
                    }
                } else if (res.getState() === 'ERROR'){
                	var errors = res.getError();
                    if(errors.length>0){
                        component.set("v.message",errors[0].message);
                    	component.set("v.isMessage",false);
                        component.set("v.messageType",'error');
                        
                    }
                    console.log(res.getError());
                }
            });
            
            $A.enqueueAction(action);        
    }
})