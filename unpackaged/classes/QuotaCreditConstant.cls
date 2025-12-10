public class QuotaCreditConstant {
    public static String SMALL_BUSINESS = 'Small Business';
    public static String MID_MARKET = 'Mid Market';
    public static String COMMERCIAL = 'Commercial';
    public static String ENTERPRISE = 'Enterprise';
    public static String CHANNEL = 'Channel';
    
    public static String NEW_BUSINESS = 'New Business';
    public static String EXISTING_BUSINESS = 'Existing Business';
    public static String RENEWAL = 'Renewal';
    public static String REACTIVATION = 'Reactivation';
    public static String RULE_URL = Label.Quota_Credit_Rule_URL;
    public static String SYSTEMADMIN = 'System Administrator';
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('QuotaCreditConstant');
    public static String STANDARD_FINANACE_USER = rolesUsed.get('QuotaCredit-Finance');
    public static String TRADESHOW_SALES_MANAGER = rolesUsed.get('QuotaCredit-Tradeshow');
    public static LIST<String> SPLIT_PROFILE_PERMISSION = Label.Quota_Split_ProfileName.split(',') ;
    
    public static MAP<String, String> quoteToOppDocusign = new Map<String, String>{'Contract Sent' => 'Sent', 'Contract Signed' => 'Completed', 'Contract Voided' => 'Voided'};
    public static MAP<String, String> quoteToOppApprovalStatus = new Map<String, String>{'Pending' => 'In Progress', 'Approved' => 'Approved', 'Rejected' => 'Rejected', 'Recalled' => '', '' => ''};
}