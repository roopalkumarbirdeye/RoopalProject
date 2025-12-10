Public Class DashboardVFController
{
public String idDashboard{get;set;}

public String getoutputText()
{
PageReference ref = new pagereference('/'+idDashboard+'?isdtp=vw');
//Blob b = ref.getContentAsPDF();
String PageContents = ref.getContent().toString().replace('<head>','<head><style type="text/css">@page{size:landscape;}</style>');
return PageContents;

} 


}