public without sharing class Queueable_revertContactOwner implements Queueable{
    public map<String, String> mapContactToOldOwner = new map<String, String>();
    public Queueable_revertContactOwner(Map<String, String> mapContactToOldOwner) {
        this.mapContactToOldOwner = mapContactToOldOwner;
    }
    
    public void execute(QueueableContext qc) {  
    	try{
            List<Contact> updateContact = new List<Contact>();
            for(String conId : this.mapContactToOldOwner.keySet()){
                Contact con = new Contact();
                con.Id = conId;
                con.OwnerId = this.mapContactToOldOwner.get(conId);
                updateContact.add(con);
            }
            update updateContact;
                
        }
        catch(exception ex) {
            Log.get().publish(ex, 'Queueable_revertContactOwner.execute');
        }
    
    }

}