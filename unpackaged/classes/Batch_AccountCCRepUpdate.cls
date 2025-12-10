public class Batch_AccountCCRepUpdate implements Database.Batchable<sObject>, Database.Stateful{
   public final String query;
   String queryFlds;
   List<String> fldNms = new List<String>();
   public Batch_AccountCCRepUpdate(){
       List<Copy_Parent_Values__mdt> lstCopy = [select field_name__c from Copy_Parent_Values__mdt];                
       for(Copy_Parent_Values__mdt objCP : lstcopy)
       {
           queryFlds=queryFlds==null?objCP.field_name__c+','+'parent.'+objCP.field_name__c:queryFlds+','+objCP.field_name__c+','+'parent.'+objCP.field_name__c;  
           fldNms.add(objCP.field_name__c); 
       }
   }

   public Database.QueryLocator start(Database.BatchableContext BC){
	  String query = 'SELECT Id,ParentId,'+queryFlds+' FROM Account WHERE Is_valid_CC_Rep__c=false AND ParentId!=null AND Parent.CC_Rep__c !=null';
      return Database.getQueryLocator(query);
   }

	public void execute(Database.BatchableContext BC, List<Account> accRecods){
        try{
            for(Account objAcc : accRecods){
                //objAcc.CC_Rep__c = objAcc.Parent.CC_Rep__c;
                for(String fldNm : fldNms)
                {
                    objAcc.put(fldNm,objAcc.parent.get(fldNm));
                }
            }
            update accRecods;
        }catch(Exception e){
        //    ExceptionHandler.logInsertORUpdateError('Batch_AccountCCRepUpdate', 'execute', e.getLineNumber(), e.getMessage(), e.getTypeName());
        	Log.get().publish(e, 'Batch_AccountCCRepUpdate.execute');
        }
    }
   public void finish(Database.BatchableContext BC){
   }
}