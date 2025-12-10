import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { updateRecord } from 'lightning/uiRecordApi';
import { encodeDefaultFieldValues } from "lightning/pageReferenceUtils";
import getContactList from '@salesforce/apex/customerRelationshipsCtrl.fetchContactData';
import getContactList2 from '@salesforce/apex/customerRelationshipsCtrl.fetchContactData2';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
//import getRoleValue from '@salesforce/apex/customerRelationshipsCtrl.getRoleValue';
export default class CustomerRelationships extends NavigationMixin(LightningElement) {
    @api recordId;

    @track isShowModal = false;
    timeSpan = 5000;
    event2;
    showViewAllButton = false;
    
    @track columns = [
        { label: 'Contact Name', fieldName: 'conLink', type: 'url', typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }, wrapText:true},
        //{ label: 'Title', fieldName: 'Title', type: 'text', editable: true},
        //{ label: 'Email', fieldName: 'Email', type: 'email'},
        { label: 'Engagement', fieldName: 'Engagement__c', type: 'text', editable: true, wrapText:true},
        { label: 'Department', fieldName: 'Department__c', type: 'text', editable: true, wrapText:true},        
        { label: 'Birdeye Sponsor', fieldName: 'BirdeyeSponsor', type: 'text', wrapText:true}
    ];

    @track columns2 = [
        { label: 'Contact Name', fieldName: 'conLink', type: 'url', typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }, wrapText:true},
        { label: 'Title', fieldName: 'Title', type: 'text', editable: true, wrapText:true},
        { label: 'Email', fieldName: 'Email', type: 'email', wrapText:true},
        { label: 'Department', fieldName: 'Department__c', type: 'text', editable: true, wrapText:true},
        { label: 'Role', fieldName: 'Role__c', type: 'text', editable: true, wrapText:true},
        { label: 'Engagement', fieldName: 'Engagement__c', type: 'text', editable: true, wrapText:true},
        { label: 'Contact Owner', fieldName: 'ContactOwner', type: 'text', wrapText:true}
    ];
    //sortable: true
    //sorted-by={sortBy}
    //sorted-direction={sortDirection}
    //onsort={doSorting}
    
    conList;
    @track sortBy;
    @track sortDirection;

    _wiredResult;
    saveDraftValues = [];
    filterOptions = [
        { label: 'All', value: 'All'},
        { label: 'Business User: Manages listings or reviews or social', value: 'Business User: Manages listings or reviews or social'},
        { label: 'Decision Maker: Manages the budget for marketing or CX dept', value: 'Decision Maker: Manages the budget for marketing or CX dept' },
        { label: 'Champion', value: 'Champion' },
        { label: 'Manager: Their team manages listings or reviews or social', value: 'Manager: Their team manages listings or reviews or social' },
        { label: 'Economic Buyer: Owner, CEO, COO', value: 'Economic Buyer: Owner, CEO, COO' },
        { label: 'Other', value: 'Other' }
        //{ label: 'Influencer', value: 'Influencer' }
        
    ];
    error;
    contacts = [];
    contactToDisplay = [];
    status = 'All';
    firstTime = true;
    showAll = false;
    showContact = false;

    connectedCallback() {
        //this.refresh();
        //this.triggerEventContinuously();
    }

    passwordHintClass = "slds-popover slds-popover_tooltip slds-nubbin_bottom-left slds-fall-into-ground slds-hide";
    togglePasswordHint() {
        this.passwordHintClass = this.passwordHintClass == 'slds-popover slds-popover_tooltip slds-nubbin_bottom-left slds-fall-into-ground slds-hide' ? "slds-popover slds-popover_tooltip slds-nubbin_bottom-left slds-rise-from-ground" : "slds-popover slds-popover_tooltip slds-nubbin_bottom-left slds-fall-into-ground slds-hide"
    }
    
    get cardLabel() {
        return 'Customer Relationships';
    }


    handleSelection(event) {
        this.status = event.detail.value;
        this.updateList();
    }

    handleClick(event){
        const defaultValues = encodeDefaultFieldValues({
            AccountId: this.recordId
        });

        this[NavigationMixin.Navigate]({
            type: "standard__objectPage",
            attributes: {
                objectApiName: "Contact",
                actionName: "new",
            },
            state: {
                defaultFieldValues: defaultValues,
                recordTypeId: '012PA000000hzBVYAY'
            },
        });
    }

    handleViewAll(event){
        this.isShowModal = true;
    }

    hideModalBox() {  
        this.isShowModal = false;
    }

    handleSave(event) {
        this.saveDraftValues = event.detail.draftValues;
        const recordInputs = this.saveDraftValues.slice().map(draft => {
            const fields = Object.assign({}, draft);
            return { fields };
        });
 
        // Updateing the records using the UiRecordAPi
        const promises = recordInputs.map(recordInput => updateRecord(recordInput));
        Promise.all(promises).then(res => {
            this.ShowToast('Success', 'Records Updated Successfully!', 'success', 'dismissable');
            this.saveDraftValues = [];
            return this.refresh();
        }).catch(error => {
            console.log('error : '+error);
            this.ShowToast('Error', 'Please enter a correct value', 'error', 'dismissable');
        }).finally(() => {
            this.saveDraftValues = [];
        });
    }

    ShowToast(title, message, variant, mode){
        const evt = new ShowToastEvent({
                title: title,
                message:message,
                variant: variant,
                mode: mode
            });
            this.dispatchEvent(evt);
    }

    /*@wire(getRoleValue)
    wiredGetRoleValue({error, data}) {
        if (data) {
            let item;
            for(let i=0; i<data.length; i++){
                item = { label: data[i], value: data[i]};
                console.log(data[i]);
                this.filterOptions.push(item);
                console.log('this.filterOptions : '+this.filterOptions.values);
            }
        } else if (error) {
            this.error = error;
        }
    }*/

    @wire(getContactList, {accountId:'$recordId'})
    wiredContacts({error, data}) {
        //this._wiredResult = data;
        if (data) {
            data = JSON.parse(JSON.stringify(data));
            data.forEach(res => {
                res.conLink = '/' + res.Id;
                res.ContactOwner = res.Owner.Name;
                if(res.BE_Contact__c != undefined)
                    res.BirdeyeSponsor = res.BE_Contact__r.Name;
            });
            this.conList = data;
            this.updateList();
        } else if (error) {
            this.error = error;
        }
    }

    updateList() {
        if(this.firstTime ){
            this.contactToDisplay = this.conList;
        }else{
            //this.contactToDisplay = this.conList.filter(elem => elem.Role__c == this.status);
            if(this.status === 'All'){
                this.contactToDisplay = this.conList;
            }
            else{
                this.contactToDisplay = this.conList.filter(elem => elem.Role__c == this.status);
            }
        }
        this.showViewAllButton = this.conList.length > 0 ? false : true;
        let arrLimit = 7;
        this.contactToDisplay = this.contactToDisplay.slice(0,arrLimit);
        this.firstTime = false;
        this.showContact = this.contactToDisplay.length > 0 ? true : false;
    }

    doSorting(event) {
        console.log('sortBy : '+event.detail.fieldName);
        console.log('sortDirection : '+event.detail.sortDirection);
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.contactToDisplay));
        let keyValue = (a) => {
            return a[fieldname];
        };
        let isReverse = direction === 'asc' ? 1: -1;
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : '';
            y = keyValue(y) ? keyValue(y) : '';
            return isReverse * ((x > y) - (y > x));
        });
        this.contactToDisplay = parseData;
    }

    refresh() {
        console.log('Refresh');
        //refreshApex(this.conList);
        //console.log('this.conList : '+JSON.stringify(this.conList));
        getContactList2({ accountId: this.recordId }).then(result =>{
            console.log('Result : '+result);
            console.log('data : '+JSON.stringify(result));
            let data = JSON.parse(JSON.stringify(result));
            data.forEach(res => {
                res.conLink = '/' + res.Id;
                res.ContactOwner = res.Owner.Name;
                if(res.BE_Contact__c != undefined)
                    res.BirdeyeSponsor = res.BE_Contact__r.Name;
            });
            this.conList = data;
            this.updateList();
        }).catch(error => {
            console.error('Error'+ error);
        });
    }

    refresh2() {
        console.log('Refresh 2');
        refreshApex(this.conList);
        console.log('this.conList : '+JSON.stringify(this.conList));
        this.updateList();
    }

    triggerEventContinuously() {
        this.event2 = setInterval(() => {
        this.refresh2();
        }, this.timeSpan);
    }

    navigateRelatedListView() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordRelationshipPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: 'Account',
                relationshipApiName: 'Contacts',
                actionName: 'view'
            },
        });
    }
}