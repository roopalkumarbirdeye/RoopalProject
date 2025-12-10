import { LightningElement, wire , track, api} from 'lwc';

import fetchAccount from '@salesforce/apex/LtngHealthStatusController.accountDetails';
import fetchRecords from '@salesforce/apex/LtngHealthStatusController.HealthStatusDetails';
import fetchDownloadUrl from '@salesforce/apex/LtngHealthStatusController.fetchDownloadDetails';
import { NavigationMixin } from 'lightning/navigation';


export default class LtngHealthStatus extends NavigationMixin(LightningElement) {
    // to track object name from vf page
    
    @api businessNumber;
    @api enterpriseId;
    //for downloading data as excel  
    @track hrefdata; 
    downLoadString='';
    accWrapData;
    @track error;
    columns = [];
    //data=data;
    data=[];
    platformtype='';
    defaultSortDirection = 'asc';
    sortDirection = 'asc';
    sortedBy;
    @track showLoader = false;
    

   @wire(fetchAccount, { businessNumber: '$businessNumber'})
    wiredAccount(result){
        if(result.data){
            if(result.data[0]===undefined){
                this.platformtype='';
            }else{
                this.platformtype= result.data[0].Platform_Account_Type__c ;
            }
        }
        if(result.error){
            this.error=result.error;
        }
    }

    @wire(fetchRecords, { businessNumber: '$businessNumber', enterpriseId:'$enterpriseId'})
    wiredData(result){
        console.log(result.data);
       // result.data = JSON.parse(result.data);
        if(result.data){
            var columns = [];
            if(this.platformtype=='Reseller'){
                columns.push({ label: 'Sub Reseller Name', fieldName: 'subResellerName', type: 'string' });
                columns.push({ label: 'Enterprise Name', fieldName: 'enterpriseName', type: 'string' });
            }
            columns.push({ label: 'Name', fieldName: 'name', sortable: true });
            columns.push({ label: 'ID', fieldName: 'businessNumber', type: 'string', sortable: true });
            columns.push({ label: 'Health score', fieldName: 'healthScore', type: 'string' });
            columns.push({ label: 'Facebook integrated', fieldName: 'facebookIntegrated', type: 'string' });
            columns.push({ label: 'GMB integrated', fieldName: 'gmbIntegrated', type: 'string' });
            columns.push({ label: 'Landline texting', fieldName: 'landlineTextingEnabled', type: 'string' });
            columns.push({ label: 'Adding contacts', fieldName: 'addingContact', type: 'string' });
            columns.push({ label: 'Review widget', fieldName: 'reviewWidget', type: 'string' });
            columns.push({ label: 'CRM integrated', fieldName: 'crmIntegrated', type: 'string' });
            columns.push({ label: 'Google in review reqs', fieldName: 'googleIncluded', type: 'string' });
            columns.push({ label: 'Generating 3+ reviews', fieldName: 'generateReview', type: 'string' });
            columns.push({ label: 'Review responses', fieldName: 'reviewResponse', type: 'string' });
            columns.push({ label: 'Listings fixed', fieldName: 'listingFixed', type: 'string' });
            columns.push({ label: 'Webchat installed', fieldName: 'webchatInstalled', type: 'string' });
            columns.push({ label: 'Receiving 5+ msgs', fieldName: 'webchatReceived', type: 'string' });
            columns.push({ label: 'Replying 5+ msgs', fieldName: 'webchatReply', type: 'string' });
            columns.push({ label: 'Receptionist setup completed', fieldName: 'receptionistEnabled', type: 'string' });
            columns.push({ label: 'Received a referral', fieldName: 'referralsReceived', type: 'string' });
            columns.push({ label: '10+ Bookings Received', fieldName: 'tenPlusBookingReceived', type: 'string' });
            columns.push({ label: '50+ Reminders Sent', fieldName: 'fiftyPlusRemindersSent', type: 'string' });
            columns.push({ label: '1+ Google Post', fieldName: 'onePlusGooglePost', type: 'string' });
            columns.push({ label: '1+ Instagram Post', fieldName: 'onePlusInstagramPost', type: 'string' });
            columns.push({ label: '1+ Facebook Post', fieldName: 'onePlusFacebookPost', type: 'string' });
            columns.push({ label: 'Generating 1+ reviews', fieldName: 'generateOnePlusReview', type: 'string' });


            
            this.columns =columns ;
            this.data=JSON.parse(result.data);           
            //{ label: 'Running a survey', fieldName: 'surveyRunning', type: 'string' });
            //{ label: '10+ survey responses', fieldName: 'surveyResponse', type: 'string' });
            //{ label: 'Creating 5+ tickets', fieldName: 'ticketingCreated', type: 'string' });
            //{ label: 'Created 3+ categories', fieldName: 'insightsCreated', type: 'string' });
            //{ label: 'Added 3+ competitors', fieldName: 'benchmarkingAdded', type: 'string' });
            
            console.log('Inside wired data' + this.data[0].x_platformAccountType);
        }
        if(result.error){
            this.error=result.error;
        }
    }
    // fetch download url from backend
    @wire(fetchDownloadUrl, { businessNumber: '$businessNumber', enterpriseId: '$enterpriseId' })
    wiredUrl(result) {
        //this.accWrapData = result;
        if (result.data) {
            console.log('Inside wired data' + this.data);
            this.downLoadString = result.data;
            console.log('Download url----->' + this.downLoadString );
        }
        if (result.error) {
            this.error = result.error;
        }
    }
    // Used to sort the  column
    sortBy(field, reverse, primer) {
        
        const key = primer
            ? function (x) {
                return primer(x[field]);
            }
            : function (x) {
                return x[field];
            };

        return function (a, b) {
            a = key(a);
            b = key(b);
            return reverse * ((a > b) - (b > a));
        };
    }

    onHandleSort(event) {
        console.log('-------'+this.businessNumber);
        console.log('--%%%%%%---'+this.enterpriseId);
        const { fieldName: sortedBy, sortDirection } = event.detail;
        const cloneData = [...this.data];

        cloneData.sort(this.sortBy(sortedBy, sortDirection === 'asc' ? 1 : -1));
        this.data = cloneData;
        this.sortDirection = sortDirection;
        this.sortedBy = sortedBy;
    }
    handleClick(event) {
       console.log(event.target.label);
       console.log(this.downLoadString);
       /*
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: this.downLoadString
                
            }
        });*/
        window.open(this.downLoadString, '_blank');
    }
    /*
    exportToCSV() {
        let columnHeader = ['Name', 'ID', 'Health score', 'Facebook integrated', 'GMB integrated', 'Landline texting', 'Adding contacts', 'Review widget', 'CRM integrated', 'Google in review reqs', 'Generating 3+ reviews', 'Review responses', 'Listings fixed', 'Webchat installed', 'Receiving 5+ msgs', 'Replying 5+ msgs', 'Running a survey', '10+ survey responses', 'Creating 5+ tickets', 'Created 3+ categories', 'Added 3+ competitors', 'Receptionist setup completed', 'Received a referral'];  // This array holds the Column headers to be displayd
        let jsonKeys = ["name", "businessNumber", "healthScore", "facebookIntegrated", "gmbIntegrated", "landlineTextingEnabled", "addingContact", "reviewWidget", "crmIntegrated", "googleIncluded", "generateReview", "reviewResponse", "listingFixed", "webchatInstalled", "webchatReceived", "webchatReply", "surveyRunning", "surveyResponse", "ticketingCreated", "insightsCreated", "benchmarkingAdded", "receptionistEnabled", "referralsReceived"]; // This array holds the keys in the json data  
        var jsonRecordsData = this.data;
        let csvIterativeData;
        let csvSeperator
        let newLineCharacter;
        csvSeperator = ",";
        newLineCharacter = "\n";
        csvIterativeData = "";
        csvIterativeData += columnHeader.join(csvSeperator);
        csvIterativeData += newLineCharacter;
        for (let i = 0; i < jsonRecordsData.length; i++) {
            let counter = 0;
            for (let iteratorObj in jsonKeys) {
                let dataKey = jsonKeys[iteratorObj];
                if (counter > 0) { csvIterativeData += csvSeperator; }
                if (jsonRecordsData[i][dataKey] !== null &&
                    jsonRecordsData[i][dataKey] !== undefined
                ) {
                    csvIterativeData += '"' + jsonRecordsData[i][dataKey] + '"';
                } else {
                    csvIterativeData += '""';
                }
                counter++;
            }
            csvIterativeData += newLineCharacter;
        }
        console.log("csvIterativeData", csvIterativeData);
        this.hrefdata = "data:text/csv;charset=utf-8," + encodeURI(csvIterativeData);
    }  
    */
    handleHeaderAction(event){
        const actionName = event.detail.action.name;
        console.log('actionName--->'+actionName);
    }
}