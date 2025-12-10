import { LightningElement, api, track, wire} from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import { updateRecord } from 'lightning/uiRecordApi';

const FIELDS = ['Opportunity.Primary_Churn_Reason__c', 'Opportunity.StageName', 'Opportunity.Key_Risk_Category__c', 'Opportunity.Key_Risk_Sub_Category__c', 'Opportunity.Churn_Reason__c'];

export default class ChurnReasonScreen extends LightningElement {

    @api recordId;
    @api currentStage;

    isLoading = false;

    primaryReason;
    churnReasonValue
    churnCategoryValue;
    churnSubCategoryValue
    stageName;

    labelList = ['Feature gaps', 'Functional bugs', 'Issues connecting Social channels', 'Low lead conversion', 'Not easy of use', 'Setup issues', 'Poor communication skills', 'Unresponsive / Delays in communication', 'Lacked understanding of use cases'];

    accordionData = [
        {
            header: 'External Factors',
            categories: [
                {
                    name: 'Bankruptcy',
                    options: [{ label: 'Filed bankruptcy', value: 'Filed bankruptcy' }]
                },
                {
                    name: 'Business Downsizing',
                    options: [{ label: 'Downsizing (Staff, Locations, Budget)', value: 'Downsizing (Staff, Locations, Budget)' }]
                },
                {
                    name: 'Consolidated Vendors',
                    options: [
                        { label: 'Moved to Birdeye Channel Partner or Direct', value: 'Moved to Birdeye Channel Partner or Direct' },
                        { label: 'Switched to CRM (offering similar services)', value: 'Switched to CRM (offering similar services)' }
                    ]
                },
                {
                    name: 'Merger and Acquisition',
                    options: [{ label: 'Acquisition (Acquirer uses different vendor)', value: 'Acquisition (Acquirer uses different vendor)' }]
                },
                {
                    name: 'Owner Retired / Deceased',
                    options: [{ label: 'Owner retired or passed', value: 'Owner retired or passed' }]
                },
                {
                    name: 'Vendor Product / API Deprecated',
                    options: [
                        { label: 'External vendor guidelines changed', value: 'External vendor guidelines changed' },
                        { label: 'External vendor API deprecated', value: 'External vendor API deprecated' },
                        { label: 'External vendor product deprecated', value: 'External vendor product deprecated' }
                    ]
                }
            ]
        },
        {
            header: 'Pricing and Billing',
            categories: [
                {
                    name: 'Billing Errors',
                    options: [
                        { label: 'Unit price errors', value: 'Unit price errors' },
                        { label: 'Incorrect products billed', value: 'Incorrect products billed' },
                        { label: 'Inapplicable Sales tax', value: 'Inapplicable Sales tax' }
                    ]
                },
                {
                    name: 'Innovation Fee',
                    options: [
                        { label: 'Innovation fee', value: 'Innovation fee' }
                    ]
                },
                {
                    name: 'Too expensive',
                    options: [
                        { label: "Value doesn't justify the cost", value: "Value doesn't justify the cost" },
                        { label: 'Found a cheaper product', value: 'Found a cheaper product' }
                    ]
                }
            ]
        },
        {
            header: 'Product Issues',
            categories: [
                {
                    name: 'Aggregation',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Aggregation' },
                        { label: 'Feature gaps', value: 'Feature gaps-Aggregation' },
                        { label: 'Reviews not aggregating on time', value: 'Reviews not aggregating on time' },
                        { label: 'Review attribution is incorrect', value: 'Review attribution is incorrect' },
                        { label: 'API related issues', value: 'API related issues' }
                    ]
                },
                {
                    name: 'Reviews AI',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Reviews AI' },
                        { label: 'Feature gaps', value: 'Feature gaps-Reviews AI' },
                        { label: 'Reviews reports are wrong', value: 'Reviews reports are wrong' },
                        { label: 'Missing review source', value: 'Missing review source' },
                        { label: 'No change in reviews trend', value: 'No change in reviews trend' },
                        { label: 'Better results from competitors', value: 'Better results from competitors' },
                        { label: 'Reviews primarily coming in as direct feedback', value: 'Reviews primarily coming in as direct feedback' }
                    ]
                },
                {
                    name: 'Appointments',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Appointments' },
                        { label: 'Feature gaps', value: 'Feature gaps-Appointments' },
                        { label: 'Functional bugs', value: 'Functional bugs-Appointments' }
                    ]
                },
                {
                    name: 'Competitor AI',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Competitor AI' },
                        { label: 'Feature gaps', value: 'Feature gaps-Competitor AI' },
                        { label: 'Issues with the product', value: 'Issues with the product' },
                        { label: 'No insight identified', value: 'No insight identified' },
                        { label: 'Functional bugs', value: 'Functional bugs-Competitor AI' }
                    ]
                },
                {
                    name: 'CRM Integration',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-CRM Integration' },
                        { label: 'CRM not supported', value: 'CRM not supported' },
                        { label: 'Data not pulling correctly', value: 'Data not pulling correctly' },
                        { label: 'Missing triggers', value: 'Missing triggers' },
                        { label: 'Incorrect data pulled', value: 'Incorrect data pulled' },
                        { label: 'Supported but not functional', value: 'Supported but not functional' },
                        { label: 'Repetitive connection break', value: 'Repetitive connection break' }
                    ]
                },
                {
                    name: 'Inbox',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Inbox' },
                        { label: 'Functional bugs', value: 'Functional bugs-Inbox' },
                        { label: 'Feature gaps', value: 'Feature gaps-Inbox' },
                        { label: 'Spam message delivered', value: 'Spam message delivered' },
                        { label: 'MMS downgraded to SMS', value: 'MMS downgraded to SMS' },
                        { label: 'Not easy of use', value: 'Not easy of use-Inbox' },
                        { label: 'Latency issues', value: 'Latency issues' },
                        { label: 'Alerts not working for new messages', value: 'Alerts not working for new messages' },
                        { label: '10DLC registration failed,client rejected 800 number option', value: '10DLC registration failed,client rejected 800 number option' },
                        { label: 'Low lead volume', value: 'Low lead volume' },
                        { label: 'Low lead conversion', value: 'Low lead conversion-Inbox' }
                    ]
                },
                {
                    name: 'Listings',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Listings' },
                        { label: 'Feature gaps (beyond sync issues)', value: 'Feature gaps (beyond sync issues)' },
                        { label: 'Not easy of use', value: 'Not easy of use-Listings' },
                        { label: 'Scan tool shows incorrect results', value: 'Scan tool shows incorrect results' },
                        { label: 'No increase in website traffic', value: 'No increase in website traffic' },
                        { label: 'Google not syncing updated information', value: 'Google not syncing updated information' },
                        { label: 'Apple Maps not syncing updated information', value: 'Apple Maps not syncing updated information' },
                        { label: 'Bing not syncing updated information', value: 'Bing not syncing updated information' },
                        { label: 'Third-party sites not syncing correct info', value: 'Third-party sites not syncing correct info' },
                        { label: 'Functional bugs', value: 'Functional bugs-Listings' }
                    ]
                },
                {
                    name: 'Mass Texting',
                    options: [
                        { label: 'Issues sending mass texts/emails', value: 'Issues sending mass texts/emails' },
                        { label: 'Problems building templates', value: 'Problems building templates' },
                        { label: 'Delivery issues with mass texts/emails', value: 'Delivery issues with mass texts/emails' },
                        { label: 'Low lead conversion', value: 'Low lead conversion-Mass Texting' },
                        { label: 'Low engagement on messages sent', value: 'Low engagement on messages sent' }
                    ]
                },
                {
                    name: 'Partner Setup',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Partner Setup' },
                        { label: 'Reseller level feature gaps', value: 'Reseller level feature gaps' },
                        { label: 'Issues connecting Social channels', value: 'Issues connecting Social channels-Partner Setup' },
                        { label: 'Problems with bulk updates', value: 'Problems with bulk updates' },
                        { label: 'Reseller level Feature bugs', value: 'Reseller level Feature bugs' }
                    ]
                },
                {
                    name: 'Platform UI / UX',
                    options: [
                        { label: 'Platform performance is slow', value: 'Platform performance is slow' },
                        { label: 'Alerts are missing or delayed', value: 'Alerts are missing or delayed' },
                        { label: 'Mobile app not working', value: 'Mobile app not working' },
                        { label: 'Platform is difficult to use', value: 'Platform is difficult to use' },
                        { label: 'Messaging under platform is confusing', value: 'Messaging under platform is confusing' }
                    ]
                },
                {
                    name: 'Referrals AI',
                    options: [
                        { label: 'Feature gaps', value: 'Feature gaps-Referrals AI' },
                        { label: 'Inability to incentivize', value: 'Inability to incentivize' },
                        { label: 'Not usable for industry-specific needs', value: 'Not usable for industry-specific needs' },
                        { label: 'No trackable results', value: 'No trackable results' }
                    ]
                },
                {
                    name: 'Social AI',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Social AI' },
                        { label: 'Feature gaps', value: 'Feature gaps-Social AI' },
                        { label: 'Incorrect posts by managed services team', value: 'Incorrect posts by managed services team' },
                        { label: 'No increase in followers or social engagement', value: 'No increase in followers or social engagement' },
                        { label: 'Posts directly on social platforms', value: 'Posts directly on social platforms' },
                        { label: 'Limited ROI as ads/reels handled directly on social platforms', value: 'Limited ROI as ads/reels handled directly on social platforms' }
                    ]
                },
                {
                    name: 'Social Integration',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Social Integration' },
                        { label: 'Feature gaps', value: 'Feature gaps-Social Integration' },
                        { label: 'Issues connecting Social channels', value: 'Issues connecting Social channels-Social Integration' }
                    ]
                },
                {
                    name: 'Surveys AI',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Surveys AI' },
                        { label: 'Feature gaps', value: 'Feature gaps-Surveys AI' },
                        { label: 'Functional bugs', value: 'Functional bugs-Surveys AI' },
                        { label: 'Problems with survey reporting', value: 'Problems with survey reporting' },
                        { label: 'Not receiving enough survey responses', value: 'Not receiving enough survey responses' },
                        { label: 'NPS dropped after switching to Birdeye', value: 'NPS dropped after switching to Birdeye' }
                    ]
                },
                {
                    name: 'Chatbot AI',
                    options: [
                        { label: 'Setup issues', value: 'Setup issues-Chatbot AI' },
                        { label: 'Feature gaps', value: 'Feature gaps-Chatbot AI' },
                        { label: 'Functional bugs', value: 'Functional bugs-Chatbot AI' },
                        { label: 'Issues with alerts and messages', value: 'Issues with alerts and messages' },
                        { label: 'Latency problems', value: 'Latency problems' },
                        { label: 'Incorrect Robin responses', value: 'Incorrect Robin responses' },
                        { label: 'No increase in leads', value: 'No increase in leads' },
                        { label: 'Receiving spam messages', value: 'Receiving spam messages' }
                    ]
                },
                {
                    name: 'Google Seller Rating',
                    options: [
                        { label: "Ratings didn't show up", value: "Ratings didn't show up" },
                        { label: 'No increase in CTR', value: 'No increase in CTR' }
                    ]
                },
                {
                    name: 'Insights AI',
                    options: [
                        { label: 'No value seen in Insights', value: 'No value seen in Insights' },
                        { label: 'Data inaccuracy', value: 'Data inaccuracy' }
                    ]
                },
                {
                    name: 'Ticketing',
                    options: [
                        { label: 'Feature gaps', value: 'Feature gaps-Ticketing' },
                        { label: 'No value seen in Ticketing', value: 'No value seen in Ticketing' }
                    ]
                }
            ]
        },
        {
            header: 'Sales Issue',
            categories: [
                {
                    name: 'Aggressive Upsell',
                    options: [
                        { label: 'Excessive AM outreach', value: 'Excessive AM outreach' },
                        { label: 'Excessive MKTG outreach', value: 'Excessive MKTG outreach' },
                        { label: 'Excessive Addoption outreach', value: 'Excessive Addoption outreach' }
                    ]
                },
                {
                    name: 'Buyers remorse',
                    options: [
                        { label: 'Onboarder located in a different country', value: 'Onboarder located in a different country' },
                        { label: 'Previous vendor contract not canceled', value: 'Previous vendor contract not canceled' },
                        { label: 'Client is not the authorized signer', value: 'Client is not the authorized signer' }
                    ]
                },
                {
                    name: 'Feature Overpromised',
                    options: [
                        { label: 'Oversold product / features', value: 'Oversold product / features' },
                        { label: 'Overpromissed unsupported product / features', value: 'Overpromissed unsupported product / features' },
                        { label: 'Overpromissed CRM integration', value: 'Overpromissed CRM integration' },
                        { label: 'No / incomplete SOW', value: 'No / incomplete SOW' }
                    ]
                },
                {
                    name: 'No Google',
                    options: [
                        { label: 'No GBP profile', value: 'No GBP profile' },
                        { label: 'GBP suspended', value: 'GBP suspended' }
                    ]
                },
                {
                    name: 'Ineligible Product Attached',
                    options: [
                        { label: 'Not a standard Birdeye industry', value: 'Not a standard Birdeye industry' },
                        { label: 'Sold GSR when not applicable', value: 'Sold GSR when not applicable' },
                        { label: 'Sold Survey when not applicable', value: 'Sold Survey when not applicable' },
                        { label: 'Sold Reviews when not applicable', value: 'Sold Reviews when not applicable' },
                        { label: 'Sold Referrals when not applicable', value: 'Sold Referrals when not applicable' }
                    ]
                },
                {
                    name: 'Overcommitted Licenses',
                    options: [
                        { label: 'Partner oversold licenses beyond onboarding capacity', value: 'Partner oversold licenses beyond onboarding capacity' }
                    ]
                },
                {
                    name: 'Results Overpromised',
                    options: [
                        { label: 'Sales oversold unrealistic results', value: 'Sales oversold unrealistic results' }
                    ]
                }
            ]
        },
        {
            header: 'CSM Related',
            categories: [
                {
                    name: 'CSM Frequently Changed',
                    options: [
                        { label: 'CSM changed multiple times', value: 'CSM changed multiple times' }
                    ]
                },
                {
                    name: 'Lack of engagement',
                    options: [
                        { label: 'No meetings with CSM', value: 'No meetings with CSM' },
                        { label: 'Lack of recurring check-ins', value: 'Lack of recurring check-ins' },
                        { label: 'No rapport building', value: 'No rapport building' },
                        { label: 'Single-threaded engagement', value: 'Single-threaded engagement' }
                    ]
                },
                {
                    name: 'Lack of Onsite Visits',
                    options: [
                        { label: 'No/low onsite visits per ACV', value: 'No/low onsite visits per ACV' }
                    ]
                },
                {
                    name: 'Lack of QBRs',
                    options: [
                        { label: 'Lack of QBRs', value: 'Lack of QBRs' }
                    ]
                },
                {
                    name: 'Limited Product Adoption',
                    options: [
                        { label: 'Product adoption dropped over time', value: 'Product adoption dropped over time' },
                        { label: 'No effort made to boost adoption', value: 'No effort made to boost adoption' },
                        { label: 'C-suite not receiving Birdeye reports', value: 'C-suite not receiving Birdeye reports' },
                        { label: 'Low platform user engagement', value: 'Low platform user engagement' }
                    ]
                },
                {
                    name: 'CSM Rep Communication',
                    options: [
                        { label: 'Poor communication skills', value: 'Poor communication skills-CSM Rep Communication' },
                        { label: 'Unresponsive / Delay in response', value: 'Unresponsive / Delay in response' },
                        { label: 'Lacked understanding of use cases', value: 'Lacked understanding of use cases-CSM Rep Communication' }
                    ]
                }
            ]
        },
        {
            header: 'Onboarding Related',
            categories: [
                {
                    name: 'Lack of 90 Days ROI',
                    options: [
                        { label: 'Customer onboarded or not, but saw no ROI', value: 'Customer onboarded or not, but saw no ROI' }
                    ]
                },
                {
                    name: 'OB Rep Communication',
                    options: [
                        { label: 'Poor communication skills', value: 'Poor communication skills-OB Rep Communication' },
                        { label: 'Unresponsive / Delays in communication', value: 'Unresponsive / Delays in communication-OB Rep Communication' },
                        { label: 'Lacked understanding of use cases', value: 'Lacked understanding of use cases-OB Rep Communication' }
                    ]
                },
                {
                    name: 'Took too long',
                    options: [
                        { label: 'Onboarding started later than expected', value: 'Onboarding started later than expected' },
                        { label: 'Onboarding took way too long', value: 'Onboarding took way too long' }
                    ]
                }
            ]
        },
        {
            header: 'Retention Related',
            categories: [
                {
                    name: 'Already held to agreement once',
                    options: [
                        { label: 'Previously Held to Contract', value: 'Previously Held to Contract' }
                    ]
                },
                {
                    name: 'Closed saved without resolution',
                    options: [
                        { label: 'Churn case closed without addressing customer concern', value: 'Churn case closed without addressing customer concern' }
                    ]
                },
                {
                    name: 'Lack of ROI Discussion',
                    options: [
                        { label: 'No downsell offered instead product swapped previously', value: 'No downsell offered instead product swapped previously' }
                    ]
                }
            ]
        },
        {
            header: 'Support Related',
            categories: [
                {
                    name: 'Delay in resolution',
                    options: [
                        { label: 'Customer issues took multiple attempts to resolve', value: 'Customer issues took multiple attempts to resolve' }
                    ]
                },
                {
                    name: 'Lack of rep follow-up',
                    options: [
                        { label: 'Support rep made insufficient follow-ups internally/externally', value: 'Support rep made insufficient follow-ups internally/externally' }
                    ]
                },
                {
                    name: 'Support Rep Communication',
                    options: [
                        { label: 'Poor communication skills', value: 'Poor communication skills-Support Rep Communication' },
                        { label: 'Unresponsive / Delays in communication', value: 'Unresponsive / Delays in communication-Support Rep Communication' },
                        { label: 'Lacked understanding of use cases', value: 'Lacked understanding of use cases-Support Rep Communication' }
                    ]
                },
                {
                    name: 'Unresolved cases',
                    options: [
                        { label: 'Customer issues remained unresolved', value: 'Customer issues remained unresolved' }
                    ]
                }
            ]
        }
    ];

    @track isModalOpen = true;
    @track isModalOpen2 = true;
    @track selectedReason = '';

    selectedReasons = [];
    deSelectedReasons = [];
    // Initialize arrays
    ChurnCategory = [];
    ChurnSubCategory = [];
    ChurnReason = [];
    finalSelectedReason = [];
     @track churnReasonList = [];

    connectedCallback() {
        //this.preprocessData();
    }


    preprocessData() {
        this.accordionData = this.accordionData.map(section => {
            return {
                ...section,
                categories: section.categories.map(category => {
                    return {
                        ...category,
                        options: category.options.map(option => {
                            var isChecked = this.ChurnReason.includes(option.value) && this.ChurnSubCategory.includes(category.name) && this.ChurnCategory.includes(section.header);
                            if(isChecked){
                                const reasonKey = `${section.header} > ${category.name} > ${option.value}`;
                                this.finalSelectedReason.push(reasonKey);
                            }
                            return {
                                ...option,
                                checked: isChecked
                            };
                        })
                    };
                })
            };
        });

        this.churnReasonList = this.ChurnReason.map(reason => ({
            label: reason,
            value: reason,
            checked: reason === this.primaryReason
        }));
        console.log('this.finalSelectedReason:', this.finalSelectedReason);
    }

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.primaryReason = data.fields.Primary_Churn_Reason__c.value;
            this.churnCategoryValue = data.fields.Key_Risk_Category__c.value;
            this.churnSubCategoryValue = data.fields.Key_Risk_Sub_Category__c.value;
            this.stageName = data.fields.StageName.value;
            this.churnReasonValue = data.fields.Churn_Reason__c.value;

            this.isModalOpen = true;
            if(this.churnReasonValue != undefined) this.ChurnReason = this.churnReasonValue.split(';');
            if(this.churnCategoryValue != undefined) this.ChurnCategory = this.churnCategoryValue.split(';');
            if(this.churnSubCategoryValue != undefined) this.ChurnSubCategory = this.churnSubCategoryValue.split(';');

            this.preprocessData();
        } else if (error) {
            console.error('Error retrieving record:', error);
        }
    }

    handleCheckboxChange(event) {
        const checkbox = event.target;
        const header = checkbox.dataset.header;
        const category = checkbox.dataset.category;
        const label = checkbox.dataset.label;
        const selected = checkbox.checked;

        console.log('label:', label);
        let updatedLabel = label;
        if (this.labelList.includes(label)) {
            updatedLabel = `${label}-${category}`;
        }
        

        const reasonKey = `${header} > ${category} > ${updatedLabel}`;

        if (selected) {
            this.selectedReasons.push(reasonKey);
            this.deSelectedReasons = this.deSelectedReasons.filter(item => item !== reasonKey);
        } else {
            this.selectedReasons = this.selectedReasons.filter(item => item !== reasonKey);
            this.deSelectedReasons.push(reasonKey);
        }

        console.log('Selected Reasons:', this.selectedReasons);
        console.log('De-Selected Reasons:', this.deSelectedReasons);
    }

    /*handleRadioChange(event) {
        this.selectedReason = event.target.value;
        this.primaryReason = this.selectedReason;
        this.ChurnReason = this.ChurnReason.map(reason => ({
            ...reason,
            checked: reason.value === this.selectedReason
        }));
    }*/

    submitDetails() {
        if (this.selectedReasons.length > 0 || this.deSelectedReasons.length > 0) {
            this.isLoading = true;

            if(this.selectedReasons.length > 0){
                this.selectedReasons.forEach(item => {
                const parts = item.split(' > ');
                if (parts.length === 3) {
                    const [category, subCategory, reason] = parts;

                    if (!this.ChurnCategory.includes(category)) {
                        this.ChurnCategory.push(category);
                    }
                    if (!this.ChurnSubCategory.includes(subCategory)) {
                        this.ChurnSubCategory.push(subCategory);
                    }
                    if (!this.ChurnReason.includes(reason)) {
                        this.ChurnReason.push(reason);
                    }
                }
                });
            }

            if(this.deSelectedReasons.length > 0){
                this.deSelectedReasons.forEach(item => {
                const parts = item.split(' > ');
                if (parts.length === 3) {
                    const [category2, subCategory2, reason2] = parts;

                    /*if (this.ChurnCategory.includes(category2)) {
                        this.ChurnCategory = this.ChurnCategory.filter(item => item !== category2);
                    }
                    if (this.ChurnSubCategory.includes(subCategory2)) {
                        this.ChurnSubCategory = this.ChurnSubCategory.filter(item => item !== subCategory2);
                    }*/

                    if (this.ChurnReason.includes(reason2)) {
                        this.ChurnReason = this.ChurnReason.filter(item => item !== reason2);
                    }

                    // Check if any remaining reasons still use the category or subcategory
                    //this.selectedReasons
                    const isCategoryUsed = this.finalSelectedReason.some(sel => {
                        const [cat, , res] = sel.split(' > ');
                        return cat === category2 && this.ChurnReason.includes(res);
                    });
                    console.log('isCategoryUsed :: '+isCategoryUsed);
                    const isSubCategoryUsed = this.finalSelectedReason.some(sel => {
                        const [, subCat, res] = sel.split(' > ');
                        return subCat === subCategory2 && this.ChurnReason.includes(res);
                    });
                    console.log('isSubCategoryUsed :: '+isSubCategoryUsed);

                    // Remove category if no other reason is using it
                    if (!isCategoryUsed && this.ChurnCategory.includes(category2)) {
                        this.ChurnCategory = this.ChurnCategory.filter(c => c !== category2);
                    }

                    // Remove subcategory if no other reason is using it
                    if (!isSubCategoryUsed && this.ChurnSubCategory.includes(subCategory2)) {
                        this.ChurnSubCategory = this.ChurnSubCategory.filter(sc => sc !== subCategory2);
                    }
                }
                });
            }

            //this.isModalOpen = false;
            var ChurnCategory1 = this.ChurnCategory;
            var ChurnSubCategory1 = this.ChurnSubCategory;
            var ChurnReason1 = this.ChurnReason;
            
            console.log('Updating record with ID:', this.recordId);
            const fields2 = {
                Id: this.recordId,
                Key_Risk_Category__c: ChurnCategory1.join(';'),
                Key_Risk_Sub_Category__c: ChurnSubCategory1.join(';'),
                Churn_Reason__c: ChurnReason1.join(';')
            };

            const recordInput = { fields: fields2 };
            console.log('Record input:', JSON.stringify(fields2, null, 2));
            updateRecord(recordInput)
            .then(() => {
                this.showToast('Success', 'Churn Category, Churn Sub Category & Churn Reason Saved on Opportunity.', 'success');
                //this.isModalOpen2 = true;
                this.preprocessData();
                this.isLoading = false;
                this.deSelectedReasons = [];
            })
            .catch(error => {
                console.log('error :: '+error.body.message);
                this.showToast('Error', 'Error updating Churn Reason fields: ' + error.body.message, 'error');
                this.isLoading = false;
            });

        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'No new churn Reason selected or de-selected for data to be Saved',
                    variant: 'error'
                })
            );
        }

    }

    /*submitPrimaryChurn(){

        if (this.selectedReason != '') {
            console.log('Updating record with ID:', this.recordId);
            console.log('selectedReason :', this.selectedReason);

            const fields = {
                Id: this.recordId,
                Primary_Churn_Reason__c: this.selectedReason
            };
            const recordInput = { fields };

            updateRecord(recordInput)
                .then(() => {
                    this.showToast('Success', 'Primary Churn Reason updated successfully', 'success');
                    this.preprocessData();
                    //this.isModalOpen2 = false;
                })
                .catch(error => {
                    this.showToast('Error', 'Error updating Primary Churn Reason: ' + error.body.message, 'error');
                    this.isModalOpen2 = true;
                });
        }else{
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Primary Churn Reason Not Selected',
                    variant: 'error'
                })
            );
        }

    }*/

    renderedCallback() {
        this.attachEventListeners();
        //this.preprocessData();
    }

    attachEventListeners() {
        // Prevent duplicate listeners by removing any before re-adding (if needed)

        // Handle checkboxes showing/hiding textboxes
        this.template.querySelectorAll('.other-checkbox').forEach(checkbox => {
            checkbox.removeEventListener('change', this.toggleTextbox);
            checkbox.addEventListener('change', this.toggleTextbox);
        });

        // Handle accordion behavior
        this.template.querySelectorAll('.accordion-header').forEach(header => {
            header.removeEventListener('click', this.toggleAccordion);
            header.addEventListener('click', this.toggleAccordion);
        });
    }

    // Define the bound methods to avoid issues with `this`
    toggleTextbox = (event) => {
        const targetId = event.target.getAttribute('data-target');
        const inputField = this.template.querySelector(`#${targetId}`);
        if (inputField) {
            inputField.style.display = event.target.checked ? 'inline-block' : 'none';
        }
    };

    toggleAccordion = (event) => {
        const header = event.currentTarget;
        const content = header.nextElementSibling;
        const isActive = content.classList.contains('show');

        // Close all
        this.template.querySelectorAll('.accordion-content').forEach(c => c.classList.remove('show'));
        this.template.querySelectorAll('.accordion-header').forEach(h => h.classList.remove('active'));

        // Open clicked if not already
        if (!isActive) {
            content.classList.add('show');
            header.classList.add('active');
        }
    };

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({title, message, variant}));
    }

    get showChurnModal() {
        console.log('showChurnModal ::'+this.isModalOpen+' '+this.currentStage+' '+this.isLoading);
        return this.isModalOpen && this.currentStage === 'At Risk' && this.isLoading === false;
    }

    get showChurnModal2() {
        return this.isModalOpen2 && this.currentStage === 'Closed Lost' && this.churnReasonValue != null;
    }

}