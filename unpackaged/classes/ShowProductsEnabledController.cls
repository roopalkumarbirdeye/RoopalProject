/*
Name:Om Shankar
Date:06-01-2020
Userstory:
Change:New
Description:if segment is not Channel
then 5 columns - parent account equals null(product name, purchase quality, enaabled quanity, enable) if child - 2 columns - product name and enabled else if it is channel enabled flag on account - as it is showing
Modifications: as part of BIRDEYE-68218 on June 29,2020
*/
public class ShowProductsEnabledController {
    
    public List<Account>accountItemList{get;set;}
    public List<Product_Detail__c>productItemList{get;set;}
    public Account accountObj{get;set;}
    public boolean showFiveColumn{get;set;}
    public boolean showTwoColumn{get;set;}
    public boolean showDefault {get;set;}
    public ShowProductsEnabledController (ApexPages.StandardController standardController){
        try{
            Account accountRecord = (Account)standardController.getRecord();
            if(accountRecord.Id!=null){
                accountItemList=new List<Account>();
                productItemList=new List<Product_Detail__c>();
                showFiveColumn=false;
                showTwoColumn=false;
                showDefault=false;
                List<Product_Enable__mdt>  listProductEnabled= getProductEnableMetaData();
                accountItemList= queryAccountRecord(accountRecord.Id);
                if(accountItemList!=null && !accountItemList.isEmpty()){
                    accountObj=accountItemList.get(0);
                    if(accountObj.Segment__c!=null){
                        if(accountObj.parentId==null){
                            showFiveColumn=true;
                        }
                        else if(accountObj.parentId!=null){
                            showTwoColumn=true;
                        }
                        for(Account accObj:accountItemList){
                            if(!accObj.Products__r.IsEmpty()){
                                productItemList.addAll(getProductDetails(accObj.Products__r,listProductEnabled));
                            }
                        }
                    }
                    /*
                    else if(accountObj.Segment__c=='Channel'){
                        showDefault=true;
                    }
                    */
                }
            }
        }catch(Exception e)
        {
            system.debug(e.getmessage());
            apexPages.addMessage(new ApexPages.message(ApexPages.Severity.Error,'Some Error Occured, Please Contact System Administrator'));
            batchProcessUtil.sendErrorNotificationEmail ('Error: Class > ShowProductsEnabledController.ShowProductsEnabledController\n',e.getmessage()+'\n'+e.getStackTraceString());
        //    Log.get().publish(e, 'ShowProductsEnabledController'); 
        } 
    }
    public static List<Account> queryAccountRecord(Id accountId){
        try{
            return [
                SELECT Id, Name,ParentId,Segment__c,
                (SELECT Id,Name,Product_Name__c,Account__c,Purchased__c,Purchased_Quantity__c,Enabled__c,Enabled_Quantity__c FROM Products__r)
                FROM Account
                WHERE Id = :accountId
            ];
        }catch(Exception e)
        {
            system.debug(e.getmessage());
            apexPages.addMessage(new ApexPages.message(ApexPages.Severity.Error,'Some Error Occured, Please Contact System Administrator'));
            batchProcessUtil.sendErrorNotificationEmail ('Error: Class > ShowProductsEnabledController.queryAccountRecord\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'ShowProductsEnabledController.queryAccountRecord'); 
            return null;
        }
    }

    public static List<Product_Enable__mdt> getProductEnableMetaData(){
            return [
                SELECT Id, DeveloperName, MasterLabel, Label, QualifiedApiName, Order__c 
                FROM Product_Enable__mdt 
                ORDER BY Order__c ASC
            ];
    }

    public static List<Product_Detail__c> getProductDetails(List<Product_Detail__c> listProducts , List<Product_Enable__mdt> listProductEnable){
        List<Product_Detail__c> productItemList = new List<Product_Detail__c>();
        for(Product_Enable__mdt productEnabled: listProductEnable){
            for(Product_Detail__c productDetail : listProducts){
                if(productEnabled.Label.equalsIgnoreCase(productDetail.Product_Name__c)){
                    productItemList.add(productDetail);
                    break;
                }
            }
        }
        return productItemList;
    }

}