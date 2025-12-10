trigger ClosedWonOppEventTrigger on ClosedWonOpp__e (after insert) {
    ClosedWonOppEventTriggerHandler.closedWonOpp(Trigger.new);
}