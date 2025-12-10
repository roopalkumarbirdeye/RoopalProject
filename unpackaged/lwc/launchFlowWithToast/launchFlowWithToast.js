import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import APPROVAL_STATUS_FAILED from '@salesforce/schema/SalesAIContent__c.Approval_Status_Failed__c';

export default class ApprovalStatusFailed extends LightningElement {
    @api recordId; // automatically populated when placed on a record page
    approvalStatus;

    @wire(getRecord, { recordId: '$recordId', fields: [APPROVAL_STATUS_FAILED] })
    wiredRecord({ error, data }) {
        if (data) {
            this.approvalStatus = data.fields.Approval_Status_Failed__c.value;
        } else if (error) {
            console.error('Error loading field:', error);
        }
    }
}