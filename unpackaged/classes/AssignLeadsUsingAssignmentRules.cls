public class AssignLeadsUsingAssignmentRules
{
    @InvocableMethod
    public static void LeadAssign(List<Id> LeadIds)
    {
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.assignmentRuleHeader.useDefaultRule= true;          
             List<Lead> Leads = [select id from lead where lead.id in :LeadIds];
            for(Lead ld : Leads)

            {

                 ld.setOptions(dmo);

            }
            update Leads;
   }
}