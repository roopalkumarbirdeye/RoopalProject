public class CPQCommonWrapper {

    @AuraEnabled
    public Account objAcc;
    @AuraEnabled
    public Contact objCon;
    @AuraEnabled
    public Opportunity objOpp;
    @AuraEnabled
    public SBQQ__Quote__c objQuote;
    //@AuraEnabled
    //public blng__PaymentMethod__c payMethod;
    @AuraEnabled
    public String message;
    @AuraEnabled
    public String messageType;
    @AuraEnabled
    public String sowID;
    @AuraEnabled
    public DECIMAL purchasedQTY;
    @AuraEnabled
    public Boolean isPrimaryQuoteMismatch;
    
    
        
    public CPQCommonWrapper(){
        this.objAcc = new Account();
        this.objCon = new Contact();
        this.objOpp = new Opportunity();
        //this.payMethod = new blng__PaymentMethod__c();
        this.message ='';
        this.messageType ='';
        this.purchasedQTY =1;
        this.isPrimaryQuoteMismatch = false;
    }
}