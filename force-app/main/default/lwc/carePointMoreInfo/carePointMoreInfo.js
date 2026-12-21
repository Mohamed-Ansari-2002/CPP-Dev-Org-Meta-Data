import { LightningElement, track } from 'lwc';

const CLINICS = [
    {
        value:       'loc1',
        location: {
            Street:     '21 Greams Lane, Off Greams Road',
            City:       'Chennai',
            State:      'Tamil Nadu',
            PostalCode: '600006',
            Country:    'India'
        },
        title:       'CarePoint Central Hospital - Chennai',
        description: 'Main Headquarters & AI Research Lab',
        icon:        'standard:account'
    },
    {
        value:       'loc2',
        location: {
            Street:     'Dr E Borges Road, Parel',
            City:       'Mumbai',
            State:      'Maharashtra',
            PostalCode: '400012',
            Country:    'India'
        },
        title:       'CarePoint West Hub - Mumbai',
        description: 'Advanced Dermatology & Outpatient Clinic',
        icon:        'standard:account'
    },
    {
        value:       'loc3',
        location: {
            Street:     '98 HAL Old Airport Road, Kodihalli',
            City:       'Bengaluru',
            State:      'Karnataka',
            PostalCode: '560017',
            Country:    'India'
        },
        title:       'CarePoint Tech Hub - Bengaluru',
        description: 'Telemedicine Dispatch & Surgical Center',
        icon:        'standard:account'
    },
    {
        value:       'loc4',
        location: {
            Street:     'Arilova Health City, Chinagadila',
            City:       'Visakhapatnam',
            State:      'Andhra Pradesh',
            PostalCode: '530040',
            Country:    'India'
        },
        title:       'CarePoint Coastal Hub - Visakhapatnam',
        description: 'AI Diagnostics & Specialized Dermatological Care',
        icon:        'standard:account'
    }
];

export default class CarePointMoreInfo extends LightningElement {

    @track mapMarkers = [{ ...CLINICS[0] }];
    @track selectedMarkerValue = 'loc1';

    zoomLevel = 14;

    get selectedClinic() {
        return CLINICS.find(c => c.value === this.selectedMarkerValue) || CLINICS[0];
    }

    get locationsList() {
        return CLINICS.map(c => ({
            ...c,
            cardClass: c.value === this.selectedMarkerValue
                ? 'cp-tab cp-tab--active'
                : 'cp-tab'
        }));
    }

    handleLocationSelect(event) {
        const val = event.currentTarget.dataset.value;
        if (!val || val === this.selectedMarkerValue) return;

        const target = CLINICS.find(c => c.value === val);
        if (!target) return;

        this.selectedMarkerValue = val;

        this.mapMarkers = [{ ...target }];
    }
}