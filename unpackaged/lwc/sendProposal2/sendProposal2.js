import { LightningElement,track,api } from 'lwc';
import sendProposalforcpq from "@salesforce/apex/FieldSetComponentController.sendProposalforcpq";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import manualContractFileQuery from '@salesforce/label/c.ManualContractFileQuery';
import manualContractLegalTeam from '@salesforce/label/c.Manual_Contract_Legal_Team';
import congaEmailTemplateId from '@salesforce/label/c.CongaEmailTemplateId';
import USER_ID from '@salesforce/user/Id';
export default class SendProposalforCPQ extends LightningElement {
 @api recordId;
  myMap;
QuoteName='';
PrimaryContact='';
TemplateId ='';
ApprovalStatus ='';
Quote ='';
@api async invoke() {
        console.log("Hi, I'm an action.");
        let params = {
            "quoteId": this.recordId
        };
          sendProposalforcpq(params)
        
        .then(result => {

                  this.myMap = result;
                // Handle success response

                    console.log('Quote & Opportunity details:', result);
                 let Quoteids =this.recordId;
let QuoteName = this.myMap['SBQQ__Quote__c'].Name;
QuoteName ='Final Proposal Document - '+ QuoteName;
let PrimaryContact = this.myMap['SBQQ__Quote__c'].SBQQ__PrimaryContact__c;
let TemplateId ='';
if (this.myMap['Opportunity'].Account_Segment__c =='Channel'){
  if ( this.myMap['SBQQ__Quote__c'].SBQQ__Type__c == 'Amendment' && this.myMap['SBQQ__Quote__c'].Channel_deal_type__c !='Product agnostic'){
 TemplateId ='0T_041MAK327478';
}
else if ( this.myMap['SBQQ__Quote__c'].Channel_deal_type__c =='Product agnostic' &&  this.myMap['SBQQ__Quote__c'].SBQQ__Type__c != 'Amendment'){
TemplateId ='0T_048MAK719782';
}
else if ( this.myMap['SBQQ__Quote__c'].Channel_deal_type__c =='Product agnostic' &&  this.myMap['SBQQ__Quote__c'].SBQQ__Type__c == 'Amendment'){
TemplateId ='0T_049MAK891494';
}
else {
TemplateId ='0T_040MAK414838';
}
}
else {
if ( this.myMap['SBQQ__Quote__c'].Pilot__c =='Paid Pilot' ){
TemplateId ='0T_037MAK950445';
}
else if ( this.myMap['SBQQ__Quote__c'].Channel_deal_type__c =='Product agnostic'){
TemplateId ='0T_022MAK511883';
}
else  if ( this.myMap['SBQQ__Quote__c'].SBQQ__Type__c == 'Amendment'){
 TemplateId ='0T_020MAK497549';
}
else  if ( this.myMap['SBQQ__Quote__c'].SBQQ__Type__c == 'Renewal'){
 TemplateId ='0T_022MAK511883';
 
}
else {
  TemplateId ='0T_022MAK511883';  
  //TemplateId ='0T_037MAK950445';
}
}
let ApprovalStatus='';
/*if ( this.myMap['SBQQ__Quote__c'].ApprovalStatus__c =='Approved'){
ApprovalStatus  = 'DRAFT';

}
else {
  ApprovalStatus='';  
}*/
 console.log('TemplateId', TemplateId);
  console.log('ApprovalStatus', ApprovalStatus);
    console.log('PrimaryContact', PrimaryContact);
    console.log('QuoteName', QuoteName);
    
    
    let sowID = '';
  /*  if (this.myMap['Opportunity'].SOW_Required__c && this.myMap['SBQQ__Quote__c'].SBQQ__Primary__c ){
        if(!this.myMap['sowID']){
          const evt = new ShowToastEvent({
                title: 'Error',
                message: 'SOW is required for this quote. Please generate SOW first then proceed',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }
        else{
            sowID = ','+this.myMap['sowID'];
        }
    } 

    if(this.myMap['Opportunity'].Manual_Contract__c && (!(this.myMap['Opportunity'].Manual_Contract_Status__c == 'Resolved' || this.myMap['Opportunity'].Manual_Contract_Status__c == 'Approved') || (!this.myMap['SBQQ__Quote__c'].CombinedAttachments || this.myMap['SBQQ__Quote__c'].CombinedAttachments.length < 0)) && !((manualContractLegalTeam && manualContractLegalTeam.includes(USER_ID)) || (this.myMap['profileName'] == 'Marketing Operation' || this.myMap['profileName'] == 'System Administrator'))){
                      //    helper.showErrorToast(component, event, "You are not authorized to Send Proposal for this Manual Contract at this time as contract is not yet finalized by Legal team");
                          const evt = new ShowToastEvent({
                          title: 'Error',
                          message: 'You are not authorized to Send Proposal for this Manual Contract at this time as contract is not yet finalized by Legal team. Please move the opportunity to Acceptance stage and fill key fields so that Legal can create Proposal.',
                          variant: 'error',
                          mode: 'dismissable'
                      });
                      this.dispatchEvent(evt);
                      return;
                    }  */
                /*    if(this.myMap['Opportunity'].Manual_Contract__c && this.myMap['SBQQ__Quote__c'].CombinedAttachments && this.myMap['SBQQ__Quote__c'].CombinedAttachments.length > 0){
                      console.log('inside manual contract test');
                      var opendURL = "/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&id="+this.recordId+"&QVar0ID="+manualContractFileQuery+"&EmailSubject="+QuoteName+"&EmailToId="+PrimaryContact+"&CongaEmailTemplateId="+congaEmailTemplateId+"&TemplateId={QVar0}&QVar0Format=10010&DefaultPDF=1";
								      window.location.href = opendURL;
                      return;
                    }  */
            if (this.myMap['Opportunity'].SOW_Required__c && this.myMap['SBQQ__Quote__c'].SBQQ__Primary__c ){
                if(!this.myMap['sowID'] || this.myMap['SOWStatus']){
                  const evt = new ShowToastEvent({
                        title: 'Error',
                        message: 'SOW is required for this quote. Please make sure SOW DSR is resolved and SOW file is uploaded',
                        variant: 'error',
                        mode: 'dismissable'
                    });
                    this.dispatchEvent(evt);
                    return;
                }
                else{
                    sowID = ','+this.myMap['sowID'];
                }
            } 

            if(this.myMap['Opportunity'].Manual_Contract__c && (!(this.myMap['Opportunity'].Manual_Contract_Status__c == 'Resolved' || this.myMap['Opportunity'].Manual_Contract_Status__c == 'Approved') || (!this.myMap['SBQQ__Quote__c'].CombinedAttachments || this.myMap['SBQQ__Quote__c'].CombinedAttachments.length < 0))){
                              //    helper.showErrorToast(component, event, "You are not authorized to Send Proposal for this Manual Contract at this time as contract is not yet finalized by Legal team");
                                  const evt = new ShowToastEvent({
                                  title: 'Error',
                                  message: 'You are not authorized to Send Proposal for this Manual Contract at this time. Please make sure manual contract DSR is approved and contract file is uploaded',
                                  variant: 'error',
                                  mode: 'dismissable'
                              });
                              this.dispatchEvent(evt);
                              return;
                            }  
  
    if ((this.myMap['Opportunity'].Account_Segment__c =='Small Business' || this.myMap['Opportunity'].Account_Segment__c =='Mid Market') && (this.myMap['Opportunity'].StageName =='Align' || (this.myMap['Opportunity'].StageName =='Negotiate' && this.myMap['Opportunity'].RecordType.Name =='Renewal'))){
//const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id=${quoteids}&QueryId=[lineItems]0Q_090MAK636035,[SoftwareProducts]0Q_092MAK333349,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote&EmailSubject=${QuoteName}&EmailToId=${PrimaryContact}&templateid=${TemplateId}&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId=${quoteids}&FP0=1&SC0=1&DS7=2&SC1=SalesforceFile&UF0=1&OFN=${QuoteName}&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0=${ApprovalStatus}';
const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id='+Quoteids+'&QueryId=[MassProductss]0Q_410MAP576636,[BirdeyePrime]0Q_403MAB175255,[ManageBundle]0Q_402MAB291892,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[YelpProdDiscountCPQ]0Q_153MAK163037,[isSOWRequiredOpp]0Q_172MAK029239,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote_SOW&EmailSubject='+QuoteName+'&EmailToId='+PrimaryContact+'&templateid='+this.myMap['manualContractID']+sowID+'&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId='+Quoteids+'&SC0=1&DS4=1&DefaultPDF=1&LRTF=1&SC1=SalesforceFile&UF0=1&OFN='+QuoteName+'&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0='+ApprovalStatus+'&&SelectTemplates=1&AWD=1';
console.log('URL'+url);
window.location.href = url;
    } 
     /*else if (this.myMap['Opportunity'].Account_Segment__c =='Small Business' && this.myMap['Opportunity'].StageName =='Align' && (!(this.myMap['Opportunity'].Demo_Held__c !=null && this.myMap['Opportunity'].Prioritized_Requirements__c !=null  && this.myMap['Opportunity'].Reason_for_Non_Annual_Billing__c !=null  && this.myMap['Opportunity'].Business_Contact__c !=null && this.myMap['Opportunity'].NextStep !=null && this.myMap['Opportunity'].Follow_Up_Date__c !=null)) ){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please fill key fields on Align Stage',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }*/
     else if ((this.myMap['Opportunity'].Account_Segment__c =='Small Business' || this.myMap['Opportunity'].Account_Segment__c =='Mid Market') &&  this.myMap['Opportunity'].StageName !='Negotiate' && this.myMap['Opportunity'].RecordType.Name =='Renewal'){
        const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Move the Opportunity stage to Negotiate before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    }
    else if ((this.myMap['Opportunity'].Account_Segment__c =='Small Business' || this.myMap['Opportunity'].Account_Segment__c =='Mid Market') &&  this.myMap['Opportunity'].StageName !='Align' && this.myMap['Opportunity'].RecordType.Name !='Renewal'){
        const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Move the Opportunity stage to Align before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    }
    if (this.myMap['Opportunity'].Account_Segment__c !='Small Business' && this.myMap['Opportunity'].Account_Segment__c !='Channel' && ((this.myMap['Opportunity'].Account_Segment__c =='Mid Market' && this.myMap['Opportunity'].StageName =='Align') || this.myMap['Opportunity'].StageName =='Acceptance' || this.myMap['Opportunity'].StageName =='Negotiate')){
//const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id=${quoteids}&QueryId=[lineItems]0Q_090MAK636035,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[SoftwareProducts]0Q_092MAK333349,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote&EmailSubject=${QuoteName}&EmailToId=${PrimaryContact}&templateid=${TemplateId}&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId=${quoteids}&FP0=1&SC0=1&DS7=2&SC1=SalesforceFile&UF0=1&OFN=${QuoteName}&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0=${ApprovalStatus}';
const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_370}&Id='+Quoteids+'&QueryId=[MassProductss]0Q_410MAP576636,[BirdeyePrime]0Q_403MAB175255,[ManageBundle]0Q_402MAB291892,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[resellerBillVol]0Q_150MAK906265,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[YelpProdDiscountCPQ]0Q_153MAK163037,[isSOWRequiredOpp]0Q_172MAK029239,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote_SOW&EmailSubject='+QuoteName+'&EmailToId='+PrimaryContact+'&templateid='+this.myMap['manualContractID']+sowID+'&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId='+Quoteids+'&SC0=1&DS4=1&DefaultPDF=1&LRTF=1&SC1=SalesforceFile&UF0=1&OFN='+QuoteName+'&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0'+ApprovalStatus+'&&SelectTemplates=1&AWD=1';
console.log('URL'+url);
window.location.href = url;
    } 
    else if (this.myMap['Opportunity'].Account_Segment__c =='Channel' && (this.myMap['Opportunity'].StageName =='Acceptance' || this.myMap['Opportunity'].StageName =='Negotiate' )){
      //const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id=${quoteids}&QueryId=[lineItems]0Q_090MAK636035,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[SoftwareProducts]0Q_092MAK333349,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote&EmailSubject=${QuoteName}&EmailToId=${PrimaryContact}&templateid=${TemplateId}&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId=${quoteids}&FP0=1&SC0=1&DS7=2&SC1=SalesforceFile&UF0=1&OFN=${QuoteName}&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0=${ApprovalStatus}';
      const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id='+Quoteids+'&QueryId=[MassProductss]0Q_410MAP576636,[BirdeyePrime]0Q_403MAB175255,[ManageBundle]0Q_402MAB291892,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsAddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[resellerBillVol]0Q_150MAK906265,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote_SOW&EmailSubject='+QuoteName+'&EmailToId='+PrimaryContact+'&templateid='+this.myMap['manualContractID']+sowID+'&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId='+Quoteids+'&SC0=1&DS4=1&DefaultPDF=1&LRTF=1&SC1=SalesforceFile&UF0=1&OFN='+QuoteName+'&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0='+ApprovalStatus+'&&SelectTemplates=1&AWD=1';
      console.log('URL'+url);
      window.location.href = url;
          }
    else if (this.myMap['Opportunity'].Account_Segment__c !='Small Business' && this.myMap['Opportunity'].Account_Segment__c !='Mid Market'  && this.myMap['Opportunity'].Account_Segment__c !='Channel' && this.myMap['Opportunity'].StageName !='Negotiate' && this.myMap['Opportunity'].RecordType.Name == 'Renewal' ){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please move the Opportunity to Negotiate Stage before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }
    else if (this.myMap['Opportunity'].Account_Segment__c !='Small Business' && this.myMap['Opportunity'].Account_Segment__c !='Mid Market' && this.myMap['Opportunity'].Account_Segment__c !='Channel' && this.myMap['Opportunity'].StageName !='Acceptance' && this.myMap['Opportunity'].StageName !='Negotiate'){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please move the Opportunity to Acceptance Stage before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }

     /*else if (this.myMap['Opportunity'].Account_Segment__c !='Small Business' && this.myMap['Opportunity'].Account_Segment__c !='Channel'  && this.myMap['Opportunity'].StageName =='Acceptance' && (!( this.myMap['Opportunity'].Verbal_Confirmation_on_Close_Date__c !=null && this.myMap['Opportunity'].NextStep !=null && this.myMap['Opportunity'].Pilot_Type__c !=null && this.myMap['Opportunity'].Follow_Up_Date__c !=null))){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please fill all the Key Fields on Acceptance Stage',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }*/

      /*else if (this.myMap['Opportunity'].Account_Segment__c !='Small Business' && this.myMap['Opportunity'].Account_Segment__c !='Channel' && this.myMap['Opportunity'].StageName =='Acceptance' && (!(this.myMap['Opportunity'].Vendor_of_Choice__c !=null && this.myMap['Opportunity'].Verbal_Confirmation_on_Close_Date__c !=null && this.myMap['Opportunity'].NextStep !=null && this.myMap['Opportunity'].Pilot_Type__c !=null && this.myMap['Opportunity'].Follow_Up_Date__c !=null))){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please fill all the Key Fields on Acceptance Stage',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }
*/
 else if ( this.myMap['Opportunity'].Account_Segment__c =='Channel' && this.myMap['Opportunity'].StageName !='Negotiate' && this.myMap['Opportunity'].RecordType.Name =='Renewal'){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please move the Opportunity to Negotiate Stage before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }
 else if ( this.myMap['Opportunity'].Account_Segment__c =='Channel' && this.myMap['Opportunity'].StageName !='Acceptance' && this.myMap['Opportunity'].StageName !='Negotiate'){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please move the Opportunity to Acceptance Stage before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }

    else if (this.myMap['Opportunity'].Account_Segment__c == 'Channel' && this.myMap['Opportunity'].StageName == 'Acceptance' && (!( this.myMap['Opportunity'].NextStep != null && this.myMap['Opportunity'].Follow_Up_Date__c != null)) ){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please fill all the Key Fields on Acceptance Stage',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }
            })
            .catch(error => {
                // Handle error response
                console.error('Error sending quote details:', error);
            });
    }
@api
      auraCmpCall(quoteid){
	
     console.log('quoteid',quoteid);
		console.log("Hi, I'm an action.");
        let params = {
            "quoteId": quoteid
        };
          sendProposalforcpq(params)
        
        .then(result => {

                  this.myMap = result;
                // Handle success response

                    console.log('Quote & Opportunity details:', result);
                 let Quoteids =quoteid;
let QuoteName = this.myMap['Opportunity'].Name;

if ( this.myMap['SBQQ__Quote__c'].Pilot__c =='Paid Pilot' ){
QuoteName = 'BirdEye Web Checkout Pilot - ' + QuoteName;
}
else {
QuoteName = 'BirdEye Web Checkout Contract - ' + QuoteName;
}
let OpportunityRecId = this.myMap['SBQQ__Quote__c'].SBQQ__Opportunity2__c;
let PrimaryContact = this.myMap['SBQQ__Quote__c'].SBQQ__PrimaryContact__c;
let TemplateId ='';


if ( this.myMap['SBQQ__Quote__c'].Pilot__c =='Paid Pilot' ){
TemplateId ='0T_043MAK549346';
}
else {
  TemplateId ='0T_042MAK214429';  
  //TemplateId ='0T_037MAK950445';
}

let ApprovalStatus='';
/*if ( this.myMap['SBQQ__Quote__c'].ApprovalStatus__c =='Approved'){
ApprovalStatus  = 'DRAFT';

}
else {
  ApprovalStatus='';  
}*/
 console.log('TemplateId', TemplateId);
  console.log('ApprovalStatus', ApprovalStatus);
    console.log('PrimaryContact', PrimaryContact);
    console.log('QuoteName', QuoteName);

    if (this.myMap['Opportunity'].Opportunity_Sales_Segment__c =='Small Business' ){
//const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id=${quoteids}&QueryId=[lineItems]0Q_090MAK636035,[SoftwareProducts]0Q_092MAK333349,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote&EmailSubject=${QuoteName}&EmailToId=${PrimaryContact}&templateid=${TemplateId}&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId=${quoteids}&FP0=1&SC0=1&DS7=2&SC1=SalesforceFile&UF0=1&OFN=${QuoteName}&CongaEmailTemplateId=a3AO9000000VDiXMAW&DV0=${ApprovalStatus}';
const url ='/apex/APXTConga4__Conga_Composer?SolMgr=1&serverUrl={!API.Partner_Server_URL_520}&Id='+Quoteids+'&QueryId=[MassProductss]0Q_410MAP576636,[BirdeyePrime]0Q_403MAB175255,[ManageBundle]0Q_402MAB291892,[MassProductsNInc]0Q_401MAB586450,[MassProductsInc]0Q_399MAB698050,[QuoteOneTime]0Q_183MAK666029,[SocialPackOneTime]0Q_169MAK548065,[lineItems]0Q_090MAK636035,[lineItemsTableDLC]0Q_134MAK589612,[lineItemsDLC]0Q_132MAK049000,[lineItemsddons]0Q_136MAK000956,[lineItemsTAddons]0Q_137MAK561310,[softwareprodtotal]0Q_144MAK986467,[PilotTableFind]0Q_123MAK714064,[PilotTableFindNew]0Q_125MAK500519,[MassProducts]0Q_153MAK163036,[ResellerQuoteAn]0Q_146MAK109043,[ResellerQuoteMain]0Q_148MAK275160,[resellerBillVol]0Q_150MAK906265,[resellerBillTable]0Q_151MAK402740,[resellerBillCPQ]0Q_145MAK093925,[QuoteLineItemsReader]0Q_127MAK969482,[TableBoolean]0Q_126MAK790847,[QLwithBundleTable]0Q_117MAK048628,[NonSoftwareQLTable]0Q_118MAK036822,[nSoftwareQLTableDLC]0Q_128MAK397995,[nSoftwareQLDLC]0Q_130MAK508105,[SetupFeeTotalTable]0Q_119MAK253011,[SoftwareQLTable]0Q_120MAK256303,[lineItemsTable]0Q_121MAK308761,[quoteCtryNTable]0Q_142MAK819799,[quoteCtryTable]0Q_141MAK852557,[quoteCtryN]0Q_138MAK391807,[quoteCtry]0Q_139MAK109414,[SoftwareProducts]0Q_092MAK333349,[SfProductsT]0Q_116MAK274377,[SfProductsTT]0Q_160MAK353321,[softwareProductsNew]0Q_122MAK598699,[GSRProducts]0Q_094MAK721922,[CarrierProductsCount]0Q_093MAK402080,[ReviewProduct]0Q_095MAK273335,[MassTextProductsCoun]0Q_096MAK921332,[ManagedServiceProduc]0Q_097MAK467233,[QLwithBundle]0Q_099MAK451404,[QLSoftwareTotal]0Q_100MAK211645,[SfBundleQty]0Q_101MAK289645,[SoftwareQL]0Q_102MAK017198,[NonSoftwareQL]0Q_103MAK167922,[SoftwareQty]0Q_101MAK289645,[SfBundleQtyT]0Q_158MAK900207,[IntegrationCount]0Q_104MAK401453,[AgnosticLineItems]0Q_105MAK721830,[RemoveDownsellQL]0Q_107MAK503129,[NeworUpsellQL]0Q_106MAK646505,[PaymentLineItems]0Q_108MAK446314,[SetupFeeTotal]0Q_109MAK348607,[AmendedQL]0Q_110MAK429293,[PaidPilotQL]0Q_111MAK862211,[FreeTrialQL]0Q_112MAK745740,[FreeTrialSetup]0Q_113MAK978485,[YelpProdDiscountCPQ]0Q_153MAK163037,[isSOWRequiredOpp]0Q_172MAK029239,[PaidPilotSetup]0Q_114MAK169474&TemplateGroup=Quote_SOW&EmailSubject='+QuoteName+'&EmailToId='+PrimaryContact+'&templateid='+this.myMap['manualContractID']+sowID+'&EmailCC= quoteemailservice@xvc8ywe72u4iuexzcdy64gigzuo7jil8vvlu6y126nfvn3dn4.36-umz5eae.usa272.apex.salesforce.com&EmailRelatedToId='+Quoteids+'&SC0=1&DefaultPDF=1&LRTF=1&SC1=SalesforceFile&UF0=1&OFN='+QuoteName+'&CongaEmailTemplateId=a3APA000000DnNt2AK&DV0='+ApprovalStatus+'&&SelectTemplates=1&AWD=1';
console.log('URL'+url);

window.location.href = url;
    } 
     /*else if (this.myMap['Opportunity'].Account_Segment__c =='Small Business' && this.myMap['Opportunity'].StageName =='Align' && (!(this.myMap['Opportunity'].Demo_Held__c !=null && this.myMap['Opportunity'].Prioritized_Requirements__c !=null  && this.myMap['Opportunity'].Reason_for_Non_Annual_Billing__c !=null  && this.myMap['Opportunity'].Business_Contact__c !=null && this.myMap['Opportunity'].NextStep !=null && this.myMap['Opportunity'].Follow_Up_Date__c !=null)) ){
      const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Please fill key fields on Align Stage',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    
     }*/
     else if (this.myMap['Opportunity'].Account_Segment__c =='Small Business' &&  this.myMap['Opportunity'].StageName !='Negotiate' && this.myMap['Opportunity'].RecordType.Name =='Renewal'){
        const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Move the Opportunity stage to Negotiate before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    }
    else if (this.myMap['Opportunity'].Account_Segment__c =='Small Business' &&  this.myMap['Opportunity'].StageName !='Align' && this.myMap['Opportunity'].RecordType.Name !='Renewal'){
        const evt = new ShowToastEvent({
                title: 'Error',
                message: 'Move the Opportunity stage to Align before sending the Proposal',
                variant: 'error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
    }
    

     

            })
            .catch(error => {
                // Handle error response
                console.error('Error sending quote details:', error);
            });

      

        

    }
}