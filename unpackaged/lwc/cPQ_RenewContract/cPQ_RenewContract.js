/**
* @File Name : CPQ_RenewContractController.cls
* @Description :
* @Author : Suresh Naralasetti
* @Last Modified By :
* @Last Modified On : February 24, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 24, 2025 | Suresh Naralasetti  | Initial Version
**/

import { LightningElement, api } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions";
import { NavigationMixin } from 'lightning/navigation';
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled } from 'lightning/empApi';
//import getRenewalContractInfo from '@salesforce/apex/CPQ_RenewContractController.getRenewalContractInfo';
import startRenewal from '@salesforce/apex/CPQ_RenewContractController.startRenewal';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const RENEWAL_GENERATION_EVENT_NAME = '/event/CPQ_RenewContractEvent__e';
const RENEWAL_DELINK_COMPLETE = 'Delink Complete';
const RENEWAL_COMPLETE = 'Complete';
const RENEWAL_ERROR = 'Error';
const RENEWAL_INPROGRESS_MESSAGE = 'Hang on tight....Renewing in Progress and it would take few seconds to be completed..Please do not close the window while this is in progress';
export default class CPQ_RenewContract extends LightningElement {

    @api recordId;
    retrievedRecordId = false;
    currentStatus;
    executing = false;
    completed = false;
    error = false;
    errorMessage = '';
    navigationDisabled = true;
    CloseDisabled = true;
    renewalQuote ='';
    renewalOpportunity ='';
    receivedDelinkEvent = false;
    isTimerSet = false;
   

    renderedCallback() {
        // One-time executed block
        // Executes when Salesforce provides the recordId
        if (!this.retrievedRecordId && this.recordId) {
            
            this.retrievedRecordId = true; // Escape case from recursion
            console.log('Found recordId: ' + this.recordId);

            this.currentStatus = 'Starting Renewal...';
            this.executing = true;

            this.subscribePlatformEvent();
            this.registerErrorListener();
            this.renewContract();
        }
    }

    renewContract(){
            startRenewal({contractId: this.recordId})
            .then((result) => {
                console.log('result : ' + result);
                if(result != null){
                    console.log('result : ' + result);
                    if(result == 'Completed'){
                        /*const evt = new ShowToastEvent({
                            title: 'Warning',
                            message: 'There is an existing open Renewal Opportunity to this Contract.',
                            variant: 'warning'
                        });
                        console.log('renewContract() > Contract Renewal started successfully');
                        this.dispatchEvent(evt); */
                        this.errorMessage = 'There is an existing Renewal Opportunity to this Contract.'
                        this.error = true;
                        this.CloseDisabled = false;
                    }else if(result == 'In Progress'){
                        this.currentStatus = RENEWAL_INPROGRESS_MESSAGE;
                        if(this.isTimerSet == false){
                            this.setTimer();
                        }
                    }
                    else if(result == 'Renewal Delink'){
                        this.currentStatus = RENEWAL_INPROGRESS_MESSAGE;
                        /*if(this.isTimerSet == false){
                            this.setTimer();
                        }*/
                    }
                    return;
                }else{
                    console.log('renewContract() > Contract Renewal started successfully');
                }
            })
            .catch(error => {
                console.log('renewContract() > An Error occured during the start of the Contract Renewal');
                console.log(error);
                this.error = true;

                if (error.body.message) {
                    this.errorMessage = error.body.message;
                } else {
                    this.errorMessage = JSON.stringify(error);
                }

                this.unsubscribePlatformEvent();
            });
    } 

    handleEventReceived(eventPayload) {
        console.log('handleEventReceived() > ContractID = ' + eventPayload.ContractID__c);
        console.log('handleEventReceived() > QuoteId = ' + eventPayload.QuoteID__c);
        console.log('handleEventReceived() > OpportunityId = ' + eventPayload.OppId__c);

        let recordId_15d = this.recordId.slice(0,15);     console.log('recordId_15d : ' + recordId_15d);
        if(eventPayload.ContractID__c == recordId_15d || eventPayload.ContractID__c == this.recordId){

            switch (eventPayload.Status__c) {
                case RENEWAL_COMPLETE:
                    this.currentStatus = 'Renewal Completed';
                    this.executing = false;
                    this.completed = true;
                    this.navigationDisabled = false;
                    this.CloseDisabled = false;
                    this.renewalQuote = eventPayload.QuoteID__c;
                    this.renewalOpportunity = eventPayload.OppId__c;
                    break;
                case RENEWAL_DELINK_COMPLETE:
                    if(this.receivedDelinkEvent == false){
                        this.renewContract();
                        this.receivedDelinkEvent = true;
                    }
                    break;
                case RENEWAL_ERROR:
                    this.currentStatus = 'Renewal Failed';
                    this.executing = false;
                    this.error = true;
                    this.errorMessage = 'An error has occured during the Renewal';
                    break;
                default:
                    this.currentStatus = 'Executing: ' + eventPayload.Status__c;
                    break;
            }
            if (!this.executing) {
                this.unsubscribePlatformEvent();
            }
        }
    }
 
    handleNavigate() {
        console.log('renewalQuote : ' + this.renewalQuote);
        this.navigateToRecord(this.renewalQuote)
       /* getRenewalContractInfo({contractId: this.recordId})
            .then(renewalOppId => {
                this.navigateToRecord(renewalOppId)
            })
            .catch(error => {
                console.log('getRenewalContractInfo() > An Error occured trying to get the Renewal Contract Info.');
                console.log(error);
            });*/
    }
    
    handleClose() {
        // Unsubscribe?
        this.dispatchEvent(new CloseActionScreenEvent());
        var navigateToURL = window.location.origin + '/lightning/r/Contract/'+ this.recordId + '/view';
        window.location.href = navigateToURL;
    }

    navigateToRecord(recId) {
        console.log('renewal recId : ' + recId);
        this.dispatchEvent(new CloseActionScreenEvent()); 
        var navigateToURL = window.location.origin + '/lightning/r/SBQQ__Quote__c/'+ this.renewalQuote + '/view';
        //var navigateToURL = window.location.origin + '/lightning/r/Opportunity/'+ this.renewalOpportunity + '/view';
        window.location.href = navigateToURL;
    }

    /**
    * Methods to handle the subscriptions to the Platform Events    
    */
    subscribePlatformEvent() {
        const self = this;

        const messageCallback = function (response) {
            console.log('Event received: ', JSON.stringify(response));

            var obj = JSON.parse(JSON.stringify(response));

            if (response && response.data && response.data.payload) {
                const platformEventPayload = response.data.payload;
                self.handleEventReceived(platformEventPayload);
            }
            else {
                console.log('There was an error with the payload received from the event.');
            }
        };
    
        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(RENEWAL_GENERATION_EVENT_NAME, -1, messageCallback).then(response => {
            console.log(
                'subscribeToPlatformEvent > Renewal request sent to: ',
                JSON.stringify(response.channel)
            );

            this.eventSubscription = response;
        });
    }

    unsubscribePlatformEvent() {
        // Invoke unsubscribe method of empApi
        unsubscribe(this.eventSubscription, (response) => {
            console.log('unsubscribe() response: ', JSON.stringify(response));
            // Response is true for successful unsubscribe
        });
    }

    /**
     * Error handler for platform events
     */
    registerErrorListener() {
        onError(error => {
            console.log('Received error from server: ', JSON.stringify(error));
        });
    }

    setTimer(){
        console.log('setTimer method executed...');
        this.isTimerSet = true;
        setTimeout(() => {
            if(this.executing == true){
                    console.log('setTimeOut method executed...');
                    this.currentStatus = 'Renewal Failed';
                    this.executing = false;
                    this.error = true;
                    this.errorMessage = 'An error has occured during the Renewal. Please click on close button to see the error on contract page.';
                    this.navigationDisabled = true;
                    this.CloseDisabled = false;
            }
        }, 75000);
    }

}