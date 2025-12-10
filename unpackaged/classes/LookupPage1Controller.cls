public with sharing class LookupPage1Controller {
    
    public Boolean render1 { get; set; }
    
    List<contact> records=new List<contact>();
    
    public String searchvalue { get; set; }
    
    public LookupPage1Controller()
    {
        try
        {
            
            String accountid1=ApexPages.currentPage().getParameters().get('parentid');
            String accountname=ApexPages.currentPage().getParameters().get('parentname');
            if(String.IsNotBlank(searchvalue)){
                render1=true;
                if ((accountid1 !=null && String.IsNotBlank(accountid1) )&& (accountname !=null && String.IsNotBlank(accountname)) ){
                records=[Select id,Name ,accountid, account.name,email from contact where Accountid =: accountid1 And Account.name =: accountname And  Name like :+searchvalue+'%' order by Name asc limit 25];
                }
                else {
                     records=[Select id,Name , accountid,account.name,email from contact where Name like : '%'+searchvalue+'%' order by createddate asc limit 25];
                
                }
            }else
            {
                render1=true;
                if ((accountid1 !=null  && String.IsNotBlank(accountid1) )&& (accountname !=null && String.IsNotBlank(accountname))){
                records=[Select id,Name,accountid,account.name,email  from contact where Accountid =: accountid1 and Account.name =:accountname order by createddate asc limit 25];
               system.debug('account'+accountid1);
                   // system.debug('sahil');
                }
                else {
                 records=[Select id,Name,accountid,account.name,email  from contact order by Name asc limit 25];
          
                }
                
            }
        }catch(Exception e)
        {
        }
    }
    
    public List<contact> getRecords() {
        if(records.size()!=0)
        {
            return records;
        }else
        {
           ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.Error,'No Contact Found'));
            return null;
        }
    }
    
    public PageReference onkeyupAction() {
        searchAction();
        return null;
    }
    
    public PageReference searchAction() {
        render1=true;
         String accountid1=ApexPages.currentPage().getParameters().get('parentid');
         String accountname=ApexPages.currentPage().getParameters().get('parentname');
        if ((accountid1 !=null && String.IsNotBlank(accountid1))&& (accountname !=null && String.IsNotBlank(accountname))){
        records=[Select id, Name,account.name,accountid, email from contact where accountid =:accountid1 and Account.name =:accountname and  Name  like :+searchvalue+'%' order by createddate asc limit 25];
        }
        else {
          records=[Select id, Name,account.name,accountid, email from contact where Name like :'%'+searchvalue+'%' order by createddate asc limit 25];
       
                }
        if(records.isEmpty())
        {
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.Error,'No Contact Found'));
        }
        return null;
    }
    
}