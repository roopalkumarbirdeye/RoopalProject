public class AssignCasesUsingAssignmentRules
{
    @InvocableMethod
    public static void CaseAssign(List<Id> CaseIds)
    {
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.assignmentRuleHeader.useDefaultRule= true;          
             List<Case> Cases = [select id from Case where Case.id in :CaseIds];
            for(Case ld : Cases)

            {

                 ld.setOptions(dmo);

            }
            update Cases;
   }
}