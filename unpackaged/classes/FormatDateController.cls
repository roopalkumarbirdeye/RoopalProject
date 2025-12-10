Public Class FormatDateController
{
    public Datetime objDate{get;set;}
    
    public String getoutText()
    {
        if(objDate==null)
            return '';
        else
            return (objDate).format('MM/dd/yyyy','America/Los_Angeles');
    }
    
}