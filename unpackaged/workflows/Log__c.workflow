<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <outboundMessages>
        <fullName>Account_deletion_Alert</fullName>
        <apiVersion>65.0</apiVersion>
        <endpointUrl>https://qabizappsapi.birdeye.com/operations/sfdc/kafka/push?topicName=salesforce_account_delete</endpointUrl>
        <fields>Id</fields>
        <fields>Message__c</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>admin@birdeye.com</integrationUser>
        <name>Account deletion Alert</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
</Workflow>
