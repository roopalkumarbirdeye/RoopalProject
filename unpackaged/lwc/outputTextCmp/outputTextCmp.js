import { LightningElement, api } from 'lwc';
import TIME_ZONE from '@salesforce/i18n/timeZone';
export default class outputTextCmp extends LightningElement {
@api labelname='';
@api fieldtype='';
@api dvalue='';
@api currcode='';

@api timeZone = TIME_ZONE;

get textfield(){    	
    	return this.fieldtype=='text';
    }
    get datefield(){    	
    	return this.fieldtype=='date';
    }
    get datetimefield(){    	
    	return this.fieldtype=='datetime';
    }
    get checkboxfield(){    	
    	return this.fieldtype=='checkbox';
    }
    get timefield(){    	
    	return this.fieldtype=='time';
    }
    get currencyfield(){    	
    	return this.fieldtype=='currency';
    }
    get decimalfield(){    	
    	return this.fieldtype=='decimal';
    }
    get percentfield(){    	
    	return this.fieldtype=='percent';
    }
    get richtextfield(){    	
    	return this.fieldtype=='rich text';
    }
    
}