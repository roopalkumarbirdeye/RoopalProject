public class GetEligibleRoleNames 
{
    public static Map<String,String> populateRoleMap (String className)
    {
        map<String,String> labelsRolesUsed = new map<String,String>();
        for (Class_Name_Role_Relationship__mdt custInc: [Select label,Role_Names__c from Class_Name_Role_Relationship__mdt where Class_Name__c=:className])
        {
            labelsRolesUsed.put(custInc.label, custInc.Role_Names__c);
        }
        return labelsRolesUsed;
    }
    
    public static boolean roleNameContains(String roleName,String fetchedRoleNames)
    {
        Boolean ifContainsRoleName = false;
        if (fetchedRoleNames.length()>0)
        {
            List<String> roleList = fetchedRoleNames.split(',');
            for (String s : roleList)
            {
                if (roleName!=null && roleName.containsIgnoreCase(s))
                {
                    ifContainsRoleName = true;
                    break;
                }
            }
        }
        return ifContainsRoleName;
    }
    
    public static Set<String> returnLikeRoleList (String roleName)
    {
        List<String> roleNames = roleName.split(',');
        Set<String> returnRoleNames = new Set<String>();
            if (roleNames!= null && roleNames.size()>0)
            {
                for (String role : roleNames)
                {
                    //returnRoleNames.add('\''+'%'+role+'%'+'\'');
                    returnRoleNames.add('%'+role+'%');
                }
            }
        return returnRoleNames; 
    }
    
    public static Map<String,Attribution_Date__mdt> populateAttributionDate(){
        map<String,Attribution_Date__mdt> mapOfAttributionDate = new map<String,Attribution_Date__mdt>();
        for (Attribution_Date__mdt custInc: [Select label, Number_Of_Days__c, Number_Of_Months__c, Opportunity_Sales_Segment__c, Opportunity_Type__c from Attribution_Date__mdt]){
            mapOfAttributionDate.put(custInc.Opportunity_Type__c +''+custInc.Opportunity_Sales_Segment__c, custInc);
        }
        return mapOfAttributionDate;
    }
}