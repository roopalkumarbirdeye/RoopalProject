import { LightningElement, wire, track, api } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getContractData from '@salesforce/apex/ServiceContractToContract.getContractData';
import createContractSubs from '@salesforce/apex/ServiceContractToContract.CreateContractSubs';
import serviceContractToRecurly from '@salesforce/apex/ServiceContractToContract.ServiceContractToRecurly';

export default class ServiceContractToContract extends NavigationMixin(LightningElement) {
    ismessage = false;
    isDetails = false;
    isDisplaySyncRecurly = false;
    contractId = '';
    @api recordId;
    @track contractdata;
    @track error;
    @wire(getContractData, {strSCId: '$recordId'}) 
    wiredcontractdata({ error, data }) {
        if (data) {
            this.contractdata = data;
            if(data.messageType=='warning' || data.messageType=='error'){
                this.isDetails = false;
                this.ismessage = true;
                this.error = data.message;
            }

            if(data.messageType=='success' && data.objContract.Id==null){
                this.isDetails = true;
                this.ismessage = false;
                
            }
            this.isDisplaySyncRecurly=false;
            if(data.accountObj.IS_CPQ_Recurly_Migrated__c==false && data.accountObj.Is_CPQ_Account__c==true){
                this.isDisplaySyncRecurly=true;
            }
            console.log(data);

        } else if (error) {
            console.log(error);
            this.error = error;
            this.isDetails = false;
            this.ismessage = true;
        }
    }

    /*async handleLoad() {
        try {
            this.contractdata = await getContractData({strSCId: '$recordId'});
            this.error = undefined;
        } catch (error) {
            this.error = error;
            this.contractdata = undefined;
        }
    }*/

    saveFormData(event) {
        //alert('1');
        console.log('this.contractdata----'+JSON.stringify(this.contractdata));
        createContractSubs({wrapObject:this.contractdata}).then(res =>{ 
            console.log('*****'+res);
            if(res.messageType=='warning' || res.messageType=='error'){
                this.isDetails = false;
                this.ismessage = true;
                this.error = res.message;
            }

            if(res.messageType=='success'){
                this.contractdata = res;
                this.contractId = res.objContract.Id;
                this.isDetails = false;
                this.ismessage = true;
                this.error = res.message;
                //refreshApex(this.contractdata);
                this.showNotification('', res.message,res.messageType);
                //this.navigateToRecordEditPage();
                this.callRecurlyAPI();
                
            }
        }).catch(err => console.log(err));
    }

    showNotification(titleText, messageVal,variantType) {
        const evt = new ShowToastEvent({
            title: titleText,
            message: messageVal,
            variant: variantType,
        });
        this.dispatchEvent(evt);
    }

    navigateToRecordEditPage() {
        // Opens the Account record modal
        // to view a particular record.
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
            recordId: this.contractId,
            objectApiName: "Contract", // objectApiName is optional
            actionName: "view",
            },
        });
    }

    syncRecurly(event) {
        this.callRecurlyAPI();
    }

    callRecurlyAPI() {
        serviceContractToRecurly({wrapObject:this.contractdata}).then(res =>{ 
            console.log('*****'+res);
            this.isDisplaySyncRecurly=false;
            if(res.accountObj.IS_CPQ_Recurly_Migrated__c==false && res.accountObj.Is_CPQ_Account__c==true){
                this.isDisplaySyncRecurly=true;
            }
            if(res.messageType=='warning' || res.messageType=='error'){
                this.isDetails = false;
                this.ismessage = true;
                this.error = res.message;
            }

            if(res.messageType=='success'){
                this.contractdata = res;
                this.contractId = res.objContract.Id;
                this.isDetails = false;
                this.ismessage = true;
                this.error = res.message;
                //refreshApex(this.contractdata);
                this.showNotification('', res.message,res.messageType);
                this.navigateToRecordEditPage();
                
            }
        }).catch(err => console.log(err));
    }

}