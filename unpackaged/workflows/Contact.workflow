<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Set_Contact_Status</fullName>
        <field>Contact_Status__c</field>
        <literalValue>Downgrade</literalValue>
        <name>Set Contact Status</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Contact_Status</fullName>
        <description>Update Contact Status to Closed Customer</description>
        <field>Contact_Status__c</field>
        <literalValue>Downgrade</literalValue>
        <name>Update Contact Status</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Current_Customer</fullName>
        <field>Downgrade_Reason__c</field>
        <literalValue>Current Customer</literalValue>
        <name>Update Current Customer</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <outboundMessages>
        <fullName>Contact_Twilio_API</fullName>
        <apiVersion>61.0</apiVersion>
        <endpointUrl>https://demo13bizappsapi.birdeye.com/operations/sfdc/kafka/push?topicName=check-mobile-textable</endpointUrl>
        <fields>Country__c</fields>
        <fields>Id</fields>
        <fields>MobilePhone</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>admin@birdeye.com</integrationUser>
        <name>Contact Twilio API</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
</Workflow>
