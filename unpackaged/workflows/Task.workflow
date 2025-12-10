<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Chorus_Notes</fullName>
        <field>Type</field>
        <literalValue>Chorus Notes</literalValue>
        <name>Chorus Notes</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Email_Activity</fullName>
        <field>Email_Activity__c</field>
        <formula>1</formula>
        <name>Email Activity</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Meeting_Push_Counter</fullName>
        <field>Meeting_Push_Counter__c</field>
        <formula>IF(ISBLANK( Meeting_Push_Counter__c ), 1,  Meeting_Push_Counter__c  + 1)</formula>
        <name>Meeting Push Counter</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Subject</fullName>
        <field>Subject</field>
        <formula>SUBSTITUTE(Subject,&quot;Inbound from&quot;,&quot;Outbound to&quot;)</formula>
        <name>Subject</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Call_Object_Unique_Identifier</fullName>
        <field>Call_Object_Unique_Identifier__c</field>
        <formula>CallObject</formula>
        <name>Update Call Object Unique Identifier</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Call_Start_Time</fullName>
        <field>Call_Start_Time__c</field>
        <formula>CreatedDate</formula>
        <name>Update Call Start Time</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>update_patched_flag</fullName>
        <field>Patched__c</field>
        <literalValue>1</literalValue>
        <name>update patched flag</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <outboundMessages>
        <fullName>Personalized_Emails</fullName>
        <apiVersion>62.0</apiVersion>
        <endpointUrl>https://demo13bizappsapi.birdeye.com/operations/sfdc/kafka/push?topicName=personalized-emails</endpointUrl>
        <fields>AccountId</fields>
        <fields>Description</fields>
        <fields>Id</fields>
        <fields>Subject</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>ameya@birdeye.com</integrationUser>
        <name>Personalized Emails</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
    <outboundMessages>
        <fullName>Webhook_for_chorus_task</fullName>
        <apiVersion>64.0</apiVersion>
        <endpointUrl>https://demo13bizappsapi.birdeye.com/operations/sfdc/kafka/push?topicName=chorus-task-created</endpointUrl>
        <fields>Account_Name__c</fields>
        <fields>Assigned_Email__c</fields>
        <fields>Description</fields>
        <fields>Id</fields>
        <fields>Lead_Email__c</fields>
        <fields>Opportunity_Sales_Stage__c</fields>
        <fields>Subject</fields>
        <fields>Type</fields>
        <fields>WhatId</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>shilpi.gera@birdeye.com</integrationUser>
        <name>Webhook for chorus task</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
</Workflow>
