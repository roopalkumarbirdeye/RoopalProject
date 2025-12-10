public with sharing class LookupPage2Controller {
    
    public Boolean render1 { get; set; }
    
    List<account> records=new List<account>();
    
    public String searchvalue { get; set; }
    
    public LookupPage2Controller()
    {
        try
        {
           // searchvalue=ApexPages.currentPage().getParameters().get('parentname');
           // String id=ApexPages.currentPage().getParameters().get('parentid');
            
            if(String.IsNotBlank(searchvalue)){
                render1=true;
                records=[Select id,Name from account where Name like :'%'+searchvalue+'%' order by createddate asc limit 50];
            }else
            {
                render1=true;
                records=[Select id,Name  from account order by createddate asc limit 50];
                
            }
        }catch(Exception e)
        {
        }
    }
    
    public List<account> getRecords() {
        if(records.size()!=0)
        {
            return records;
        }else
        {
            return null;
        }
    }
    
    public PageReference onkeyupAction() {
        searchAction();
        return null;
    }
    
    public PageReference searchAction() {
        render1=true;
        records=[Select id, Name from account where Name like :'%'+searchvalue+'%' order by createddate asc limit 50];
        if(records.isEmpty())
        {
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.Error,'No Account Found'));
        }
        return null;
    }
    
}