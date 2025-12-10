<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Update_Case_Owner</fullName>
        <field>OwnerId</field>
        <lookupValue>managedservices@birdeye.com</lookupValue>
        <lookupValueType>User</lookupValueType>
        <name>Update Case Owner</name>
        <notifyAssignee>true</notifyAssignee>
        <operation>LookupValue</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Case_Reason</fullName>
        <description>Update Case Reason to Free Profile</description>
        <field>Reason</field>
        <literalValue>Free Profile</literalValue>
        <name>Update Case Reason</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Case_Reason_Sikka_Issue</fullName>
        <description>Update Case Reason to Sikka Issue</description>
        <field>Reason</field>
        <literalValue>Sikka Issue</literalValue>
        <name>Update Case Reason Sikka Issue</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Case_Status_To_Reopen</fullName>
        <field>Status</field>
        <literalValue>Reopen</literalValue>
        <name>Update Case Status To Reopen</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Case_Status_as_In_Support</fullName>
        <field>Status</field>
        <literalValue>In Support</literalValue>
        <name>Update Case Status as In Support</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Case_Type_as_Support</fullName>
        <field>Type</field>
        <literalValue>Support</literalValue>
        <name>Update Case Type as Support</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Category_as_Change_Business_Statu</fullName>
        <field>Case_Reason_dependent__c</field>
        <literalValue>Change Business Status</literalValue>
        <name>Update Category as Change Business Statu</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Category_as_PMS</fullName>
        <field>Case_Reason_dependent__c</field>
        <literalValue>PMS</literalValue>
        <name>Update Category as  PMS</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Last_Activity_date_field_Outbound</fullName>
        <field>Last_Activity_Date_Time__c</field>
        <formula>now()</formula>
        <name>Update Last Activity date field-Outbound</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Module_as_Account</fullName>
        <field>Modules__c</field>
        <literalValue>Account</literalValue>
        <name>Update Module as Account</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Module_as_Free_Profile</fullName>
        <field>Modules__c</field>
        <literalValue>Free Profile</literalValue>
        <name>Update Module as Free Profile</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Module_as_Integration</fullName>
        <field>Modules__c</field>
        <literalValue>Integration</literalValue>
        <name>Update Module as Integration</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Module_to_Integrations</fullName>
        <field>Modules__c</field>
        <literalValue>Integrations</literalValue>
        <name>Update Module to Integrations</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Module_to_Sikka</fullName>
        <field>Modules__c</field>
        <literalValue>Sikka</literalValue>
        <name>Update Module to Sikka</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Sub_Module_Sikka</fullName>
        <field>Sub_module__c</field>
        <literalValue>Sikka</literalValue>
        <name>Update Sub Module Sikka</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_case_category_as_Integration_API</fullName>
        <field>Case_Reason_dependent__c</field>
        <literalValue>Integrations/API</literalValue>
        <name>Update case category as Integration/API</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_case_category_as_Product</fullName>
        <field>Case_Reason_dependent__c</field>
        <literalValue>Product</literalValue>
        <name>Update case category as Product</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_case_category_as_Task</fullName>
        <field>Case_Reason_dependent__c</field>
        <literalValue>Task</literalValue>
        <name>Update case category as Task</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>ParentId</targetObject>
    </fieldUpdates>
</Workflow>
