import { LightningElement,track,api } from 'lwc';
import voidCpqWebCheckoutContract from "@salesforce/apex/FieldSetComponentController.voidCpqWebCheckoutContract";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class voidWebCheckoutContractLink extends LightningElement {
    
    @api recordId;
    

    @api async invoke() {
        console.log("Hi, I'm an action.");
        let params = {
            "quoteId": this.recordId
        };

        voidCpqWebCheckoutContract(params)
        
        .then(result => {
            
        console.log('Api called with status code - ', result);
        const evt = new ShowToastEvent({
            title: 'Success',
            message: 'The Contract link has been voided.',
            variant: 'success',
        });
        this.dispatchEvent(evt);
        })

        .catch(error => {
            console.error('Error', error);
            const evt = new ShowToastEvent({
                title: 'Error',
                message: 'The Contract link cannot be voided, Please contact the system administrator.',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        });
      }

      sleep(ms) {
        return new Promise((resolve) => setTimeout(resolve, ms));
      }
}