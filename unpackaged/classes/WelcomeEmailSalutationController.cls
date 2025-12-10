Public Class WelcomeEmailSalutationController
{
public Id objAccId{get;set;}

public String getoutText()
{
String salutation='Dear Valued Customer';

// Account objAcc = [Select id,name, (Select id,firstname,name from contacts where title = 'Implementation POC') from account where id = : objAccId ];
 Account objAcc = [Select id,name, (Select id,firstname,name from contacts where User_Title__c = 'Implementation POC') from account where id = : objAccId ];

if(objAcc.contacts.size()==1)
{
salutation= 'Hi '+(objAcc.contacts[0].firstname<>null?objAcc.contacts[0].firstname:objAcc.contacts[0].name);
}
else if(objAcc.contacts.size()>1)
{
salutation='Dear '+objAcc.name;
}
return salutation;
}


}