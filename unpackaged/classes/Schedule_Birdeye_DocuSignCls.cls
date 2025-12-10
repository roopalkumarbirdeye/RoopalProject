public class Schedule_Birdeye_DocuSignCls implements Schedulable{
    public void execute(SchedulableContext sc){        
        Database.executeBatch(new Birdeye_DocuSignCls(), 1);
    }
}