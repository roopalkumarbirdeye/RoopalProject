<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Increment_Reschedule_Counter</fullName>
        <field>Reschedule_Counter__c</field>
        <formula>IF(ISBLANK(PRIORVALUE(	Reschedule_Counter__c)), 1, PRIORVALUE(	Reschedule_Counter__c) + 1)</formula>
        <name>Increment Reschedule Counter</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
</Workflow>
