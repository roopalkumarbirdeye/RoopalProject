<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>DSR_Assignment_Notification</fullName>
        <description>DSR Assignment Notification</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Deal_Support_Notification</template>
    </alerts>
    <alerts>
        <fullName>DSR_Resolved_Notification</fullName>
        <description>DSR Resolved Notification</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/DSR_Resolved_Notification</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_DSR_Approved</fullName>
        <description>Manual Contract DSR Approved</description>
        <protected>false</protected>
        <recipients>
            <field>Opportunity_owner__c</field>
            <type>userLookup</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_DSR_Approved</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_DSR_Approved_Peacock</fullName>
        <description>Manual Contract DSR Approved Peacock</description>
        <protected>false</protected>
        <recipients>
            <field>Opportunity_owner__c</field>
            <type>userLookup</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_DSR_Approved_Peacock</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_Deal_support_Created</fullName>
        <description>Manual Contract Deal support Created</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_Created</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_Deal_support_Created_Peacock</fullName>
        <description>Manual Contract Deal support Created Peacock</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_Created_Peacock</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_Deal_support_reopened</fullName>
        <description>Manual Contract Deal support reopened</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_Reopened</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_Proposal_Created</fullName>
        <description>Manual Contract Proposal Created</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_Proposal_Created</template>
    </alerts>
    <alerts>
        <fullName>Manual_Contract_Proposal_Created_Peacock</fullName>
        <description>Manual Contract Proposal Created_Peacock</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_Proposal_Created_Peacock</template>
    </alerts>
    <alerts>
        <fullName>Manual_contract_Rejected</fullName>
        <description>Manual contract Rejected</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_DSR_is_Rejected</template>
    </alerts>
    <alerts>
        <fullName>Manual_contract_to_Revops</fullName>
        <description>Manual contract to Revops</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/Manual_Contract_to_revops</template>
    </alerts>
    <alerts>
        <fullName>SOW_Deal_support_is_Resolved</fullName>
        <description>SOW Deal support is Resolved</description>
        <protected>false</protected>
        <recipients>
            <type>owner</type>
        </recipients>
        <senderAddress>admin@birdeye.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>unfiled$public/SOW_Deal_Support_resolved</template>
    </alerts>
</Workflow>
