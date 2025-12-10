public without sharing class OutofOfficeCtlr {
    @AuraEnabled
    public static user getUser(String uId){
        try{
            //,Out_of_Office_Start_Date__c,Out_of_Office_End_Date__c
            List<User> listUser = new List<User>([SELECT Id,Name FROM User WHERE Id=:uId AND (Id=:userInfo.getUserId() OR ManagerId=:userInfo.getUserId()) LIMIT 1]);
            if(listUser.size()>0){
                return listUser[0];
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Class > OutofOfficeCtlr\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'OutofOfficeCtlr.getUser');
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        return null;
    }
    
    @AuraEnabled
    public static String setUserData(User userData){
        string dmlStatus='';
        try{
            update userData;
            dmlStatus = 'Success';
          
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Class > OutofOfficeCtlr\n',ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'OutofOfficeCtlr.setUserData');
            dmlStatus = ex.getMessage();
        }
        return dmlStatus;
    }

}