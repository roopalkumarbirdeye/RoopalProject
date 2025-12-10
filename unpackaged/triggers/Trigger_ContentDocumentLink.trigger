trigger Trigger_ContentDocumentLink on ContentDocumentLink (After insert) {
    
    if(Trigger.isAfter && Trigger.isInsert){
        Trigger_ContentDocumentLinkHandler.createFileOnAccount(Trigger.new);
        //BIRD-25917-Sushant
        Trigger_ContentDocumentLinkHandler.updateCheckboxOnPDFCreation(Trigger.new);
		Trigger_ContentDocumentLinkHandler.updateCheckboxOnPDFCreationCPQ(Trigger.new);
          Trigger_ContentDocumentLinkHandler.handleAfterInsert(Trigger.new);
    }
    
 }