import { LightningElement, api, wire } from 'lwc';

//Aware of MetaData and Check Compile time error.
import CITY from '@salesforce/schema/Contact.MailingCity';
import COUNTRY from '@salesforce/schema/Contact.MailingCountry';

//LDS Adapter
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

export default class ContactMap extends LightningElement {

    @api contactId;
    contactMarkers;

    @wire(getRecord, { recordId: '$contactId', fields: [CITY, COUNTRY] })   //fields need a static schema field
    wiredData({ error, data }) {
      if(data) {
        console.log('Data' + JSON.stringify(data));

        this.contactMarkers = [
            {
                title: getFieldValue(data, CITY) + ", " + getFieldValue(data, COUNTRY),
                location: {
                    City: getFieldValue(data, CITY),
                    Country: getFieldValue(data, COUNTRY)
                },
                description: "Showing Demo Location"
            }
        ];
      }else if (error) {
         console.error('Error: ' + error);
      }
    }

    // constructor(){
    //     super();
    //     this.contactMarkers = [
    //         {
    //             title: 'RIS',
    //             location: {
    //                 City: 'Chennai',
    //                 Country: 'India'
    //             },
    //             description: "Showing Demo Location"
    //         }
    //     ];
    // }

}