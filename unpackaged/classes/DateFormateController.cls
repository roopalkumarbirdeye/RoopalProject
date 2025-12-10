Public Class DateFormateController
{
    public Date objDate{get;set;}
    
    public String getoutText()
    {
        if(objDate==null)
            return '';
        else{
            Date dToday = objDate;
            Datetime dt = datetime.newInstance(dToday.year(), dToday.month(),dToday.day());
            system.debug('--MM/dd/yyyy-'+(dt ).format('MM/dd/yyyy','America/Los_Angeles'));
            return (dt ).format('MM/dd/yyyy','America/Los_Angeles');
         }     
    }
    
}