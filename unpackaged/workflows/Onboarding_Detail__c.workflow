<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <outboundMessages>
        <fullName>Reason_for_Not_Setup</fullName>
        <apiVersion>57.0</apiVersion>
        <endpointUrl>https://demo13bizappsapi.birdeye.com/operations/sfdc/kafka/push?topicName=sfdc-onboarding-object-update</endpointUrl>
        <fields>Account__c</fields>
        <fields>External_Id__c</fields>
        <fields>Facebook_Reason_for_not_Setup__c</fields>
        <fields>Google_Reason_for_not_Setup__c</fields>
        <fields>Id</fields>
        <fields>Instagram_Reason_for_not_Setup__c</fields>
        <fields>LinkedIn_Reason_for_not_Setup__c</fields>
        <fields>Listings_Fixed_Reason_for_not_setup__c</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>admin@birdeye.com</integrationUser>
        <name>Reason for Not Setup</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
    <outboundMessages>
        <fullName>onboarding_review_widget_update</fullName>
        <apiVersion>62.0</apiVersion>
        <endpointUrl>https://demo13bizappsapi.birdeye.com/operations/sfdc/kafka/push?topicName=sfdc-onboarding-review-widget-update</endpointUrl>
        <fields>Account__c</fields>
        <fields>External_Id__c</fields>
        <fields>Id</fields>
        <fields>Review_Widget_Reason_for_not_setup__c</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>admin@birdeye.com</integrationUser>
        <name>onboarding-review-widget-update</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
</Workflow>
