/*
Name:Om Shankar
Date:11-06-2021
Userstory:BIRDEYE-85208
*/
public class Queueable_SetNotificationFields implements Queueable, Database.AllowsCallouts{ 
    Set<Id> setOfIds=new set<Id>();
    set<Id> set1;
    set<Id> set2;
    set<Id> set3;
    set<Id> set4;
    set<Id> set5;
    set<Id> set6;
    
    Public Queueable_SetNotificationFields (set<Id> setIds){
        if(setIds!=null && !setIds.isempty()){
            setOfIds=setIds;
        }
        set1 = new set<Id>();
        set2 = new set<Id>();
        set3 = new set<Id>();
        set4 = new set<Id>();
        set5 = new set<Id>();
        set6 = new set<Id>();
        set6.addAll(set5);
        set6.addAll(set4);
        set6.addAll(set3);
        set6.addAll(set2);
        set6.addAll(set1);
        
    }
    
    public void execute(QueueableContext context) {
        
        List<Lead> lstLeads=new List<Lead>();
        Master_Config__c mConfig=Master_Config__c.getInstance('BusinessHours');
        Id bhours;
        try{
            if(mConfig!=null){
                bhours=mConfig.FieldValue__c;
            }
            Lead_Escalations__c lEsc;
            if(setOfIds!=null && !setOfIds.isempty()){
                for( Lead leadObj : [Select id,segment__c FROM LEAD WHERE ID IN :setOfIds] ){
                    if(leadObj.segment__c!=null){
                        lEsc=Lead_Escalations__c.getInstance(leadObj.segment__c);
                    }
                    if(lEsc!=null){
                        Integer level1=Integer.valueOf(lEsc.Escalation_Level1__c);
                        Integer level2=Integer.valueOf(lEsc.Escalation_Level2__c);
                        DateTime dt = Datetime.now();
                        Datetime nextStart;
                        //leadObj.Lead_Escalation_Level1__c=dt.addMinutes(level1).addMinutes(-60);
                        //leadObj.Lead_Escalation_Level2__c=dt.addMinutes(level2).addMinutes(-60);
                        //leadObj.Send_Escalation__c=true;
                        Boolean level1IsWithin= BusinessHours.isWithin(bhours,dt.addMinutes(level1));
                        Boolean level2IsWithin= BusinessHours.isWithin(bhours,dt.addMinutes(level2));
                        if(level1IsWithin && level2IsWithin){
                       //     leadObj.Lead_Escalation_Level1__c=dt.addMinutes(level1).addMinutes(-60);
                      //      leadObj.Lead_Escalation_Level2__c=dt.addMinutes(level2).addMinutes(-60);
                      //      leadObj.Send_Escalation__c=true;
                        }else if(level1IsWithin && level2IsWithin==false){
                      //      leadObj.Lead_Escalation_Level1__c=dt.addMinutes(level1).addMinutes(-60);
                            nextStart = BusinessHours.nextStartDate(bhours, dt.addMinutes(level2));
                     //       leadObj.Lead_Escalation_Level2__c=nextStart.addMinutes(level2).addMinutes(-60);
                    //        leadObj.Send_Escalation__c=true;
                        }else if(level1IsWithin==false && level2IsWithin==true){
                            nextStart = BusinessHours.nextStartDate(bhours, dt.addMinutes(level1));
                     //       leadObj.Lead_Escalation_Level1__c=nextStart.addMinutes(level1).addMinutes(-60);
                     //       leadObj.Lead_Escalation_Level2__c=nextStart.addMinutes(level2).addMinutes(-60);
                   //         leadObj.Send_Escalation__c=true;
                        }
                        else if(level1IsWithin==false && level2IsWithin==false){
                            nextStart = BusinessHours.nextStartDate(bhours, dt.addMinutes(level1));
                     //       leadObj.Lead_Escalation_Level1__c=nextStart.addMinutes(level1).addMinutes(-60);
                    //        leadObj.Lead_Escalation_Level2__c=nextStart.addMinutes(level2).addMinutes(-60);
                    //        leadObj.Send_Escalation__c=true;
                        }
                        lstLeads.add(leadObj);
                    }
                }
                if(!lstLeads.isempty()){
                    update lstLeads;
                }
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > Queueable.SetNotificationFields\n',+e.getLineNumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString()); 
            Log.get().publish(e, 'Queueable_SetNotificationFields.execute'); 
		} 
        
    }
}