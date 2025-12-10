public class Contact_Customcompare {
    
  public List<Contact> contacts {get;set;}
  public List<ContactWrapper> contactWrappers {get;set;}

  public  List<ContactWrapper> LSort(set<Id> ContactIds) {
    
    contactWrappers = new List<ContactWrapper>();
    String fldtoSort='createddate';
    
    contacts = database.query('Select id,email,firstname,phone,mobilephone,campaign_name__c,createddate,lastactivitydate from contact where id in : ContactIds');
    
    for(contact c: contacts)
    {
    if(c.lastactivitydate<>null)
    {
    fldtoSort='lastactivitydate';
    break;
    }
    }
    
    for(Contact c : contacts){
      contactWrappers.add(new ContactWrapper(c,fldtoSort));
    }
    contactWrappers.sort();
    return contactWrappers;
  }

  public class ContactWrapper implements Comparable{
    public Contact contact {get;set;}
    public DateTime sortDate{get;set;}
    public Boolean sortdatePresent{get;set;}
    public string fldtoSort;

      
    public ContactWrapper(Contact c,string fldtoSort){
      contact = c;
      fldtoSort=fldtoSort;
      sortDate = (datetime)c.get(fldtoSort);

      
      if(fldtoSort<>null){
        sortdatePresent = true;
      } else {
        sortdatePresent = false;
      }
    }

    public Integer compareTo(Object compareTo){
      ContactWrapper otherContact = (ContactWrapper)compareTo;
        if(sortdatePresent == otherContact.sortdatePresent){
            if(sortDate==otherContact.sortDate){
              return 0;
            } else if(SortDate<otherContact.sortDate){
              return 1;
            } else {
              return -1;
            }         
    }
    else
    return 0;
    }
  }
}