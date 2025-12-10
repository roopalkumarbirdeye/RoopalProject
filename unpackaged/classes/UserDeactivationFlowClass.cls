public class UserDeactivationFlowClass {
    @InvocableMethod(label='Get Line Manager' description='Iterate over Line Manager, to check wether the inactive user is Line Manager or Not')
    public static List<String> checkIfLineManager(List<User> userList) {
        List<id> respone = new List<id>();
        /*
        List<String> idToCheckLineManager = new List<String>();
        if(userList.size() > 0){
            id userId = userList.get(0).Id;
            System.debug('userId : '+userId);
            List<Line_Manager__mdt> lineManagerData = [SELECT Id, First_Line_Manager__c, Second_Line_Manager__c From Line_Manager__mdt];
            if(lineManagerData.size() > 0){
                for(Line_Manager__mdt lm: lineManagerData){
                    if(lm.First_Line_Manager__c != null){
                        idToCheckLineManager.add(lm.First_Line_Manager__c);
                    }
                    if(lm.Second_Line_Manager__c != null){
                        idToCheckLineManager.add(lm.Second_Line_Manager__c);
                    }
                }
            }
            System.debug('idToCheckLineManager : '+idToCheckLineManager);
            if(idToCheckLineManager.contains(userId)){
                respone.add(userId);
            }
            System.debug('respone : '+respone);
        */
        return respone;
    }
}