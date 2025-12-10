public class Sch_Batch_UpdateOppManagerJugmentBlank implements Schedulable{
    
    public void execute(SchedulableContext SC) {
        Batch_UpdateOppManagerJugmentBlank  bs = new Batch_UpdateOppManagerJugmentBlank();
        Database.Executebatch(bs);
    }
}