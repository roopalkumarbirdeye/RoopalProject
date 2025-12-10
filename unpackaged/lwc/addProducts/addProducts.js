import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import getCustomActionRecordIdByName from '@salesforce/apex/AddProductsQuoteCPQ.getCustomActionRecordIdByName';
export default class AddProducts extends NavigationMixin(LightningElement) {

@api recordId;
actionId;
actionName = "Add Products";
orgBaseUrl;

@api async invoke() { 
    this.navigateUrl();
}

constructor()
{
super()
    this.dispatchEvent(new CloseActionScreenEvent());
}


@wire(getCustomActionRecordIdByName, { actionName: '$actionName' })
    wiredCustomAction({ error, data }) {
        if (data) {
            this.actionId = data
            const baseUrl = window.location.origin;
            this.orgBaseUrl = baseUrl.replace('.sandbox.lightning.force.com', '--sbqq.sandbox.vf.force.com');
        } else if (error) {
            // Handle error if needed
            console.error('Error retrieving custom action actionId:', error);
        }
    }

navigateUrl() {
    
   // alert('action Id is '+this.actionId);
    setTimeout(()=>{
      //  alert(this.recordId);
    this[NavigationMixin.Navigate]({
           type: 'standard__webPage',
           attributes: {
               url: this.orgBaseUrl+'/apex/sb?scontrolCaching=1&id=' + this.recordId + '#/product/lookup?qId=' + this.recordId + '&aId=' + this.actionId + ''
              // url: 'https://birdeye--pcopy'+'--sbqq.sandbox.vf.force.com/apex/sb?scontrolCaching=1&id=' + this.recordId + '#/product/lookup?qId=' + this.recordId + '&aId=' + this.actionId + ''
           },
       });
},100);

}



// renderedCallback(){
//     alert(this.recordId);
// }


}