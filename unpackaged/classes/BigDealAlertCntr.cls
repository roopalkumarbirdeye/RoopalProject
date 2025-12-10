Public Class BigDealAlertCntr
{
    public string objType {get;set;}
    
    public String getoutText()
    {
        string value;
        if(objType==null){
            value='';
        }
        else if(objType=='space' ){
         value=' ';
        }   
        else if(objType=='Small Business' ){
         value='SMB';
        }
        else if(objType=='Existing Business' ){
         value='Upsell';
        }    
       return value ;
    }
    
}