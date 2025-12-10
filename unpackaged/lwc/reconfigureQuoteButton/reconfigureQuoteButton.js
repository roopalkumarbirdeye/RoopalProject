import { LightningElement, api, wire, track } from 'lwc';
import prepareQuoteForExtendClone from '@salesforce/apex/CPQ_QuoteTriggerHandler.prepareQuoteForExtendClone';
import { getRecord, updateRecord, refreshApex } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import reconfigureOpportunity from '@salesforce/apex/OpportunityReconfigureService.reconfigureOpportunity';
import getLatestPilotOrOptOutQuote from '@salesforce/apex/OpportunityReconfigureService.getLatestPilotOrOptOutQuote';


import ID_FIELD from '@salesforce/schema/Opportunity.Id';
import STAGE_FIELD from '@salesforce/schema/Opportunity.StageName';
import PRIMARY_QUOTE_FIELD from '@salesforce/schema/Opportunity.SBQQ__PrimaryQuote__c';
import SEGMENT_FIELD from '@salesforce/schema/Opportunity.Opportunity_Sales_Segment__c';
import PAYMENTSTATUS_FIELD from '@salesforce/schema/Opportunity.Payment_Status__c';
import DOCUSIGN_FIELD from '@salesforce/schema/Opportunity.Docusign_Status__c';
import PILOT_FIELD from '@salesforce/schema/Opportunity.Pilot_Type__c';
import END_DATE_FIELD from '@salesforce/schema/Opportunity.Contract_End_Date__c';


const FIELDS = [
    STAGE_FIELD,
    PRIMARY_QUOTE_FIELD,
    SEGMENT_FIELD,
    PAYMENTSTATUS_FIELD,
    DOCUSIGN_FIELD,
    PILOT_FIELD,
    END_DATE_FIELD
];

export default class ReconfigureQuoteButton extends NavigationMixin(LightningElement) {
    @api recordId;
    primaryQuoteId;
    segment;
    pilottype;
    paymentstatus;
    docusignstatus;
    tooltipVisible = false;
    endDate;

    currentOpportunityStage;
    isFinalizeStage = true;
    showQuoteButtons = false;
    showExtendButton = true;
    isExtendButtonDisabled = false;
    
    // --- NEW STATE VARIABLE TO CONTROL FLOW VISIBILITY ---
    @track isFlowRunning = false; 

    wiredOpptResult;

    // Getter for flow input variables
    get flowVariables() {
        return [
            {
                name: 'recordId',
                type: 'String',
                value: this.recordId
            }
        ];
    }

    // Handler for flow status changes
    handleStatusChange(event) {
        if (event.detail.status === 'FINISHED' || event.detail.status === 'FINISHED_SCREEN' || event.detail.status === 'CANCELED') {
            // Hide the flow component and refresh data when flow completes or is canceled
            this.isFlowRunning = false; 
            if (this.wiredOpptResult) {
                refreshApex(this.wiredOpptResult);
            }
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredOpportunity(result) {
        this.wiredOpptResult = result;
        if (result.data) {
            
            const f = result.data.fields;
            const stage = f.StageName.value;
            this.currentOpportunityStage = stage;
 
            this.primaryQuoteId = f.SBQQ__PrimaryQuote__c.value;
            this.segment = f.Opportunity_Sales_Segment__c.value;
            this.pilottype = f.Pilot_Type__c.value;
            this.paymentstatus = f.Payment_Status__c.value;
            this.docusignstatus = f.Docusign_Status__c.value;
            this.endDate = f.Contract_End_Date__c.value;

            this.isFinalizeStage = stage === 'Finalize';
            this.showQuoteButtons = true;

            if(this.endDate < getTodayAsYYYYMMDD()){
                this.isExtendButtonDisabled = true;
            } else {
                this.isExtendButtonDisabled = false;
            }
        } else if (result.error) {
            this.showToast('Error', 'Unable to fetch Opportunity', 'error');
        }
    }

    async handleReconfigure() {
        if (this.currentOpportunityStage === 'Align' || this.currentOpportunityStage === 'Acceptance') {
            console.log('Opportunity stage is already Align or Acceptance. Skipping reconfigure update.');
            if (this.wiredOpptResult) {
                try {
                    await refreshApex(this.wiredOpptResult);
                } catch (refreshError) {
                    console.error('Error during refreshApex (skipped reconfigure): ', refreshError);
                }
            }
            return;
        }
        
        const targetStage = (this.segment === 'Small Business' || this.segment === 'Mid Market') ? 'Align' : 'Acceptance';
        const targetPaymentStatus = null;
        const targetDocusignStatus = null;
        const targetpilottype =  this.pilottype;

        try {
            await reconfigureOpportunity({
                opportunityId: this.recordId,
                stageName: targetStage,
                paymentStatus: targetPaymentStatus,
                docusignStatus: targetDocusignStatus,
                pilottype: targetpilottype
            });

            this.showToast(
                'Success',
                `Stage updated to ${targetStage}`,
                'success'
            );

            if (this.wiredOpptResult) {
                try {
                    await refreshApex(this.wiredOpptResult);
                } catch (refreshError) {
                    console.error('Error during refreshApex: ', refreshError);
                }
            }

        } catch (error) {
            console.error('Error during updateRecord: ', error);
            this.showToast('Error', error.body?.message || error.message || 'Unknown error', 'error');
        }
    }

    async handleCreateQuote() {
        await this.handleReconfigure(); // Ensure Opportunity stage is updated first
        
        // --- ACTION: Set state to TRUE to launch the Flow and hide buttons ---
        this.isFlowRunning = true; 
        
        // Note: The previous NavigationMixin call is no longer needed here.
    }


    async handleCloneQuote() {
        if (this.primaryQuoteId) {
            await this.handleReconfigure(); // This call is now safe
            
            window.location.href = `/apex/SBQQ__CloneLineItems?id=${this.primaryQuoteId}`;
        } else {
            this.showToast('Error', 'Primary Quote not found.', 'error');
        }
    }

    async handleCloneQuoteExtend() {
        try {
            await this.handleReconfigure(); // ensure opp stage is updated

            const latestQuoteId = await getLatestPilotOrOptOutQuote({ opportunityId: this.recordId });
            const quoteToCloneId = latestQuoteId ? latestQuoteId : this.primaryQuoteId;

            if (quoteToCloneId) {
                await prepareQuoteForExtendClone({ primaryQuoteId: quoteToCloneId });

                window.location.href = `/apex/SBQQ__CloneLineItems?id=${quoteToCloneId}&setExtendOptOut=true`;
            } else {
                this.showToast('Error', 'No valid Quote found.', 'error');
            }
        } catch (error) {
            console.error('Error in handleCloneQuoteExtend: ', error);
            this.showToast('Error', error.body?.message || error.message || 'Unknown error', 'error');
        }
    }


    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    showTooltip() {
        this.tooltipVisible = true;
    }

    hideTooltip() {
        this.tooltipVisible = false;
    }
}
function getTodayAsYYYYMMDD() {
  const today = new Date();
  const year = today.getFullYear();
  
  const month = String(today.getMonth() + 1).padStart(2, '0'); 
  
  const day = String(today.getDate()).padStart(2, '0');

  return `${year}-${month}-${day}`;
}