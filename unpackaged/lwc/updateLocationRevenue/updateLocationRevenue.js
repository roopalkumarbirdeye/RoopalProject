import { LightningElement, wire, api, track } from 'lwc';
import { subscribe } from 'lightning/empApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import displayAccounts from '@salesforce/apex/UpdateLocationRevenueController.displayAccounts';
import updateRecord from '@salesforce/apex/UpdateLocationRevenueController.updateRecord';

export default class UpdateLocationRevenue extends LightningElement {
    subscription = {};
    @api channelName = '/event/Update_Location_Revenue__e';
    @api recordId;
    @api objectApiName;
    @track data = [];
    @track isModalOpen = false;
    @track isSegmentChangeJustificationOpen = false;
    @track error;
    Segment_Change_Justification = '';
    accRecordId;

    @wire(displayAccounts, { accId: '$accRecordId'})
    wiredData(result){
        if(result.data){
            this.Segment_Change_Justification = result.data[0].Segment_Change_Justification__c;
        }if(result.error){
            this.error=result.error;
        }
    }

    connectedCallback() {
        this.handleSubscribe();
    }

    proxyToObj(obj) {
        return JSON.parse(JSON.stringify(obj));
    }

    handleSubscribe() {
        const self = this;
        const messageCallback = function (response) {
            console.log('New message received 1: ', JSON.stringify(response));
            console.log('New message received 2: ', response);
            var obj = JSON.parse(JSON.stringify(response));

            console.log('self.objectApiName : ', self.objectApiName);
            if(self.recordId == obj.data.payload.Record_Id__c || self.objectApiName == 'Opportunity_Insights__c' ){
                self.data = self.proxyToObj(self.data);            
                self.data.push({Record_Id__c: obj.data.payload.Record_Id__c});
                self.accRecordId = obj.data.payload.Record_Id__c;
                console.log('accRecordId -> ',this.accRecordId);
                console.log('this.data -> ' + JSON.stringify(self.data));
                self.isModalOpen = true;
                console.log('this.isModalOpen ::',self.isModalOpen );
            }
        };
        subscribe(this.channelName, -1, messageCallback).then(response => {
            console.log('Subscription request sent to: ', JSON.stringify(response.channel));
            this.subscription = response;
        });   
    }

    closeModal() {
        this.isModalOpen = false;
    }
    closeModal2() {
        this.isSegmentChangeJustificationOpen = false;
    }
    submitDetails() {
        this.isModalOpen = false;
        this.isSegmentChangeJustificationOpen = true;
    }
    handleChange(event){
        this.Segment_Change_Justification = event.target.value;
    }
    handleSave(event) {
        this.isSegmentChangeJustificationOpen = false;
        console.log('accRecordId ->',this.accRecordId);
            updateRecord({
                accId:this.accRecordId,
                SegmentChangeJustification : this.Segment_Change_Justification
            })
            .then(() => {
                console.log('SUCCESS');
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Your request has been submitted for Review',
                        variant: 'success',
                    })
                );
            })
            .catch((error) => {
                this.errorMessage=error;
                console.log('unable to update the record due to'+JSON.stringify(this.errorMessage));
            });
        
    }
}