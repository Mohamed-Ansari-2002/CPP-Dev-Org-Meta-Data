import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = [
    'Emergency_Request__c.Dispatch_Coordinates__Latitude__s',
    'Emergency_Request__c.Dispatch_Coordinates__Longitude__s'
];

export default class DispatcherMap extends LightningElement {
    @api recordId;
    @track mapMarkers = [];
    @track hasLocation = false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            const lat = data.fields.Dispatch_Coordinates__Latitude__s.value;
            const lon = data.fields.Dispatch_Coordinates__Longitude__s.value;

            if (lat && lon) {
                this.mapMarkers = [{
                    location: { Latitude: lat, Longitude: lon },
                    title: 'Patient Location',
                    icon: 'standard:location'
                }];
                this.hasLocation = true;
            }
        } else if (error) {
            console.error('Error loading location data', error);
        }
    }
}