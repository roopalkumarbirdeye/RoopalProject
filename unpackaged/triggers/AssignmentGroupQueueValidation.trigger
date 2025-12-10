trigger AssignmentGroupQueueValidation on Assignment_Group_Queue__c (before insert, before update) {
  Map<Integer, Assignment_Group_Queue__c> agqsToValidate = new Map<Integer, Assignment_Group_Queue__c>();

  Integer index = 0;
  for (Assignment_Group_Queue__c agq : Trigger.new) {
    // Continue for new AGQs or when AGQ name changes
    if (Trigger.isInsert || (agq.Name != Trigger.oldMap.get(agq.Id).Name)) {
      agqsToValidate.put(index, agq);
    }
    index++;
  }

  // Save on unnecessary SOQL queries
  if (agqsToValidate.values().size() == 0) { return; }

  Map<String,Group> standardQueues = new Map<String,Group>();
  for (Group q : [SELECT Id,Name FROM Group WHERE Type = 'Queue']) {
    // Todo: may be problematic when two queues have the same name, but different DeveloperNames
    standardQueues.put(q.Name, q);
  }

  Map<String,String> existingAGQueues = new Map<String,String>();
  for (Assignment_Group_Queue__c agq : [SELECT Name, Assignment_Group__r.Name
                                        FROM Assignment_Group_Queue__c]) {
      existingAGQueues.put(agq.Name, agq.Assignment_Group__r.Name);
  }

  for (Integer i : agqsToValidate.keySet()) {
    String agqName = agqsToValidate.get(i).Name;

    if (standardQueues.containsKey(agqName)) {  // AG-Queue Name matches a Salesforce Queue
      if (!existingAGQueues.containsKey(agqName)) {  // AG-Queue Name is unique among other AG-Queues
        Id queueId = standardQueues.get(agqName).Id;
        Trigger.new[i].QueueId__c = queueId;
      } else {
        Trigger.new[i].addError('Assignment Group Queue "' + agqName + '" already connected to another Assignment Group ' + existingAGQueues.get(agqName));
      }
    } else {
      Trigger.new[i].addError('Salesforce Queue cannot be found with the name: ' + agqName);
    }
  }
}