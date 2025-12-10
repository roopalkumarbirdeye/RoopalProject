import { LightningElement,api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class CPQ_AmendContract extends LightningElement {
    @api recordId;
    connectedCallback(){
        console.log('Connected Callback invoked ' + this.recordId);
    }
    @api invoke(){
        console.log('Invoke ' + this.recordId);
        const evt = new ShowToastEvent({
                            title: 'Error',
                            message: 'Please proceed with Renew instead of amendment, as the contract is ending within the next 15 days.',
                            variant: 'Error'
                        });
        this.dispatchEvent(evt);
    }
}