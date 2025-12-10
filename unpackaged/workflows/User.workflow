<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>Line_Manager_User_Deactivation_Email_Notification</fullName>
        <ccEmails>sfdc.dev@birdeye.com</ccEmails>
        <description>Line Manager User Deactivation Email Notification</description>
        <protected>false</protected>
        <senderAddress>bizappsupport@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Line_Manager_Email_Template_HTML</template>
    </alerts>
    <alerts>
        <fullName>User_Activation_Email_Notification</fullName>
        <description>User Activation Email Notification</description>
        <protected>false</protected>
        <recipients>
            <recipient>admin@birdeye.com</recipient>
            <type>user</type>
        </recipients>
        <senderAddress>bizappsupport@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>Business_App_Internal/User_Activation_Email</template>
    </alerts>
    <alerts>
        <fullName>User_Deactivation_Email_Notification</fullName>
        <description>User Deactivation Email Notification</description>
        <protected>false</protected>
        <recipients>
            <recipient>admin@birdeye.com</recipient>
            <type>user</type>
        </recipients>
        <senderAddress>bizappsupport@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>Business_App_Internal/User_Deactivation_Email</template>
    </alerts>
    <fieldUpdates>
        <fullName>User_Department_Update</fullName>
        <field>Department</field>
        <formula>If (CONTAINS(UserRole.Name,&apos;Sales&apos; ),&apos;Sales&apos;,
If (CONTAINS(UserRole.Name,&apos;Finance&apos; ),&apos;Finance&apos;,
If (CONTAINS(UserRole.Name,&apos;Marketing&apos; ),&apos;Marketing&apos;,
If (CONTAINS(UserRole.Name,&apos;Content&apos; ),&apos;Marketing&apos;,
If (CONTAINS(UserRole.Name,&apos;Technical Support&apos; ),&apos;Customer Success&apos;,
If (CONTAINS(UserRole.Name,&apos;CSM&apos; ),&apos;Customer Success&apos;,
If (CONTAINS(UserRole.Name,&apos;Onboarding&apos; ),&apos;Customer Success&apos;,
If (CONTAINS(UserRole.Name,&apos;VA Team&apos; ),&apos;Customer Success&apos;,
If (CONTAINS(UserRole.Name,&apos;Executive&apos; ),&apos;Executive&apos;,&apos;&apos; )))))))))</formula>
        <name>User Department Update</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <outboundMessages>
        <fullName>Add_User_active_status_update</fullName>
        <apiVersion>50.0</apiVersion>
        <description>Webhook to update LeadGen when Salesforce user is activated - BIRDEYE-75518</description>
        <endpointUrl>https://demo13leadgen.birdeye.com/leadgen/sfdcWebhook/adduser</endpointUrl>
        <fields>Department</fields>
        <fields>Email</fields>
        <fields>Extension</fields>
        <fields>Fax</fields>
        <fields>FirstName</fields>
        <fields>FullPhotoUrl</fields>
        <fields>Id</fields>
        <fields>IsActive</fields>
        <fields>LastName</fields>
        <fields>MobilePhone</fields>
        <fields>Phone</fields>
        <fields>SmallPhotoUrl</fields>
        <fields>Title</fields>
        <fields>User_Role__c</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>integrations@birdeye.com</integrationUser>
        <name>Add User active status update</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
    <outboundMessages>
        <fullName>User_active_status_update</fullName>
        <apiVersion>48.0</apiVersion>
        <description>Webhook to update LeadGen when Salesforce user is deactivated - BIRDEYE-63152</description>
        <endpointUrl>https://demo13leadgen.birdeye.com/leadgen/sfdcWebhook/user</endpointUrl>
        <fields>Department</fields>
        <fields>Email</fields>
        <fields>Extension</fields>
        <fields>Fax</fields>
        <fields>Id</fields>
        <fields>IsActive</fields>
        <fields>LastLoginDate</fields>
        <fields>MobilePhone</fields>
        <fields>Phone</fields>
        <fields>Title</fields>
        <fields>User_Role__c</fields>
        <includeSessionId>false</includeSessionId>
        <integrationUser>integrations@birdeye.com</integrationUser>
        <name>User active status update</name>
        <protected>false</protected>
        <useDeadLetterQueue>false</useDeadLetterQueue>
    </outboundMessages>
</Workflow>
