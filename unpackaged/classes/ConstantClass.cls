public class ConstantClass {
    public static final String Lead_Campaign_Tradeshow = 'tradeshow';
    public static final String Lead_Campaign_Dashboard = 'Dashboard';
    public static final String Lead_Sub_Campaign_In_App_Upsell = 'In-app upsell';
    
    public static final String Opp_Type_Reactivation = 'Reactivation';
    public static final String Opp_Type_New_Business ='New Business';
    public static final String Opp_Type_Renewal ='Renewal';
    public static final String Opp_StageName_Align = 'Align';
    public static final String Opp_Business_Type_Single = 'Single location';
    public static final String Opp_Business_Type_Multiple = 'Multiple location';
    
    public static final String Docusign_Status_Completed = 'Completed';
    
    public static final String Marketing_channel_Direct = 'Direct';
    public static final String Marketing_channel_SEO = 'SEO';
    
    public static final String Account_Segment_Channel ='Channel';
    public static final String Account_Segment_Small_Business ='Small Business';
    
    public static final Set<String> systemUser = new Set<String>{'Marketing User', 'Integration User'};
    public static final Set<String> billingType = new Set<String>{'Location Level Billing', 'Hybrid Level Billing'};
    public static final Set<String> alignToClosedWonStage = new Set<String>{'Align', 'Acceptance', 'Negotiate', 'Finalize', 'Closed Won','Closed Lost'};
    public static final Set<String> ClosedStage = new Set<String>{'Closed Won', 'Closed Lost', 'Dead'};
        
    Public static Map<Id, Account> accIdMapFromLead = new Map<Id, Account>();
        
    public static final Map<String,String> engStatusVsLossReasonMap = New Map<String,String>{
        'Wanted a Point Solution'=>'Not a Fit',
            'Platform Integrations'=>'Integration',
            'Product Functionality'=>'Not a Fit',
            'Ease of Use (UI/UX)'=>'Not a Fit',
            'CS Team / Support'=>'Need',
            'Prior Relationship / Use of Product'=>'Lost to Competitor',
            'Contract Terms'=>'Budget',
            'Price'=>'Budget',
            'Single Threaded / Lack of Authority'=>'Authority',
            'Don\'t See Value'=>'Not a Fit',
            'Budget Not Approved'=>'Budget',
            'Not a Current Priority'=>'Need',
            'Decision Pushed'=>'Timing',
            'Business Uncertainty'=>'Timing',
            'Out of business'=>'Out of Business',
            'Ghosted / Unresponsive'=>'Timing',
            'Duplicate'=>'Duplicate'
            };//Created as part of BIRDEYE-109787 - SFDC : Account Downgrade Reasons update based on new Opp Loss reasons
                
     
                Public static string getRecordTypeIdByDevName(String objName, String rTypeDevName){
                    return Schema.getGlobalDescribe().get(objName)?.getDescribe().getRecordTypeInfosByDeveloperName().get(rTypeDevName)?.getRecordTypeId();
                }
}