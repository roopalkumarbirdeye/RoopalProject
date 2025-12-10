import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
import { getRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import updateRecord from '@salesforce/apex/UpdateLocationRevenueController.updateAccRecord';

const FIELDS = [
    'case.AccountId'
];

export default class ToastSubscriber extends NavigationMixin(LightningElement) {

    @track isModalOpen = false;
    @track isModalOpen2 = false;
    @track accDataId;
    @track oldValue;
    @track error;

    @api recordId;
    channelName = '/event/Toast_Event__e';
    subscription = {};

    connectedCallback() {
        this.registerErrorListener();
        this.subscribeToPlatformEvent();
    }

    disconnectedCallback() {
        this.unsubscribeFromPlatformEvent();
    }

    subscribeToPlatformEvent() {
        subscribe(this.channelName, -1, (event) => {
            const payload = event.data.payload;
            if(payload.recordId__c === this.recordId){
                this.isModalOpen = true;
                this.oldValue = payload.Old_Value__c;
                console.log('this.isModalOpen ::',this.isModalOpen );
                console.log('this.oldValue ::',this.oldValue );
            }
        }).then(response => {
            this.subscription = response;
        });
    }

    unsubscribeFromPlatformEvent() {
        if (this.subscription) {
            unsubscribe(this.subscription, () => {
                console.log('Unsubscribed from platform event channel');
            });
        }
    }

    registerErrorListener() {
        onError(error => {
            console.error('EMP API error: ', JSON.stringify(error, null, 2));
        });
    }

    closeModal() {
        this.isModalOpen = false;
        this.isModalOpen2 = false;
    }

    submitDetails() {
        this.isModalOpen = false;
        this.isModalOpen2 = true;

        updateRecord({
                accId: this.accDataId,
                OnboardStatus : this.oldValue
            })
            .then(() => { console.log('SUCCESS');})
            .catch((error) => {
                this.errorMessage=error;
                console.log('unable to update the record due to'+JSON.stringify(this.errorMessage));
            });
            setTimeout(() => {
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Case',
                        actionName: 'view'
                    }
                });
                this.isModalOpen2 = false;
            }, 5000);
    }

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.accDataId = data.fields.AccountId.value;
        } else if (error) {
            console.error('Error loading record:', error);
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}