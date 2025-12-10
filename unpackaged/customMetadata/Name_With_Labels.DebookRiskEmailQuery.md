<?xml version="1.0" encoding="UTF-8"?>
<CustomMetadata xmlns="http://soap.sforce.com/2006/04/metadata" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
    <label>DebookRiskEmailQuery</label>
    <protected>false</protected>
    <values>
        <field>ExcludedOriginalProductNames__c</field>
        <value xsi:nil="true"/>
    </values>
    <values>
        <field>Json_Data__c</field>
        <value xsi:type="xsd:string">{
  &quot;selectQuery&quot;: &quot;SELECT ID,Doc_Call_Type__c,CloseDate,Billing_Frequency__c,Opportunity_Sales_Segment__c,Owner.Name, Owner.Email,Owner.Manager.Name,Owner.Manager.Email,AccountId,Account.Name,Account.CurrencyIsoCode, Account.Birdeye_Entity__c, Account.Onboard_Status__c, Account.Health_Score__c,Account.Original_Contract_Start_Date__c, Account.Total_Past_Due__c, Account.ACV__c, Account.Integration_Status__c, Account.Number_of_Children__c ,Account.Quantity__c, Account.Active_locations_in_Dashboard__c FROM OPPORTUNITY&quot;,
  &quot;whereQuery&quot;: &quot;WHERE TYPE=&apos;New Business&apos; AND ACCOUNT.Account_Status__c!=&apos;Inactive&apos; AND Subscription_Plan__c NOT IN (&apos;Pilot&apos;,&apos;Reseller Pilot&apos;) AND isWon=true AND CloseDate=LAST_N_DAYS:180 AND (ACCOUNT.Total_Past_Due__c&gt;0 OR ACCOUNT.Integration_Status__c NOT IN (&apos;Working&apos;,&apos;Not Working&apos;) OR Account.Onboard_Status__c=&apos;Reassigned to Sales&apos; OR ( Opportunity_Sales_Segment__c=&apos;Channel&apos; AND  ACCOUNT.Active_locations_in_Dashboard__c&gt;=0 AND  ACCOUNT.Quantity__c&gt;0))&quot;,
  &quot;orderbyRepEmail&quot;: &quot;ORDER by ACCOUNT.Original_Contract_Start_Date__c DESC, Account.ACV__c DESC&quot;,
  &quot;orderBySalesLeader&quot;: &quot;ORDER by ACCOUNT.Original_Contract_Start_Date__c DESC&quot;,
  &quot;orderByManager&quot;: &quot;ORDER by ACCOUNT.Original_Contract_Start_Date__c DESC&quot;
}</value>
    </values>
    <values>
        <field>ProductLabel__c</field>
        <value xsi:nil="true"/>
    </values>
    <values>
        <field>Value__c</field>
        <value xsi:type="xsd:string">50</value>
    </values>
</CustomMetadata>
