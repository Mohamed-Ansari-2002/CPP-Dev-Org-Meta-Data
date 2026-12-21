import { LightningElement, track } from 'lwc';
import requestAmbulance from '@salesforce/apex/CarePointController.requestAmbulance';
import reverseGeocode from '@salesforce/apex/CarePointController.reverseGeocode';

export default class CarePointEmergencyModal extends LightningElement {
    @track isEmergencySubmitted = false;
    @track isSubmitting = false;

    @track emgError = '';
    @track phoneError = '';
    @track emgRequestId = '';

    @track emgPhone = '';
    @track emgLocation = '';

    @track isLocating = false;
    @track showMap = false;
    @track isManualMode = true;

    @track mapMarkers = [];
    @track mapCenter = {};
    @track zoomLevel = 16;
    @track mapOptions = {
        disableDefaultUI: false,
        draggable: true
    };

    @track exactLat;
    @track exactLon;

    connectedCallback() {
        this.emgName = sessionStorage.getItem('patientName') || '';
    }

    get dispatchBtnText() {
        return this.isSubmitting ? 'Dispatching...' : 'Dispatch Ambulance Now';
    }

    get isSubmitDisabled() {
        return this.isSubmitting || !this.emgLocation || !this.emgPhone || (this.phoneError && this.phoneError.length > 0);
    }

    closeModal() {
        this.dispatchEvent(new CustomEvent('close'));
    }

    switchToManual() {
        this.isManualMode = true;
        this.showMap = false;
        this.emgLocation = '';
        this.exactLat = null;
        this.exactLon = null;
    }

    handleEmgChange(event) {
        this.emgLocation = event.target.value;
        this.emgError = '';
    }

    handlePhoneChange(event) {
        let rawVal = event.target.value.replace(/\D/g, '');

        if (rawVal.length > 10) {
            rawVal = rawVal.substring(0, 10);
        }

        event.target.value = rawVal;
        this.emgPhone = rawVal;

        const indianPhoneRegex = /^[6-9]\d{9}$/;

        if (rawVal.length > 0 && !indianPhoneRegex.test(rawVal)) {
            if (rawVal.length === 10) {
                this.phoneError = 'Indian mobile numbers must start with 6, 7, 8, or 9.';
            } else {
                this.phoneError = 'Please enter exactly 10 digits.';
            }
        } else {
            this.phoneError = '';
        }

        this.emgError = '';
    }

    detectLocation() {
        this.isLocating = true;
        this.isManualMode = false;
        this.showMap = false;
        this.emgError = '';
        this.emgLocation = '';

        if (!navigator.geolocation) {
            this.emgError = 'Geolocation is not supported by your browser.';
            this.isLocating = false;
            this.isManualMode = true;
            return;
        }

        navigator.geolocation.getCurrentPosition(
            (position) => {
                const lat = position.coords.latitude;
                const lon = position.coords.longitude;

                this.exactLat = lat;
                this.exactLon = lon;

                this.mapCenter = {
                    location: { Latitude: lat, Longitude: lon }
                };

                this.mapMarkers = [{
                    location: { Latitude: lat, Longitude: lon },
                    title: 'Current Location',
                    icon: 'utility:pin'
                }];

                this.fetchAddressViaApex(lat, lon);
            },
            (error) => {
                this.isLocating = false;
                this.isManualMode = true;

                switch (error.code) {
                    case error.PERMISSION_DENIED:
                        this.emgError = 'Location permission denied. Please enter address manually.';
                        break;
                    case error.POSITION_UNAVAILABLE:
                        this.emgError = 'Location information is unavailable.';
                        break;
                    case error.TIMEOUT:
                        this.emgError = 'Location request timed out.';
                        break;
                    default:
                        this.emgError = 'An unknown error occurred while detecting location.';
                        break;
                }
            },
            {
                enableHighAccuracy: true,
                timeout: 10000,
                maximumAge: 0
            }
        );
    }

    fetchAddressViaApex(lat, lon) {
        reverseGeocode({ lat: lat, lon: lon })
            .then(address => {
                if (address && address.trim().length > 0) {
                    this.emgLocation = address;

                    this.mapMarkers = [{
                        location: { Latitude: lat, Longitude: lon },
                        title: 'Current Location',
                        description: address,
                        icon: 'utility:pin'
                    }];

                    this.showMap = true;
                } else {
                    this.emgLocation = lat.toFixed(6) + ', ' + lon.toFixed(6);
                    this.showMap = true;
                }
            })
            .catch(() => {
                this.emgLocation = lat.toFixed(6) + ', ' + lon.toFixed(6);
                this.showMap = true;
                this.emgError = 'Could not fetch address. Coordinates saved instead.';
            })
            .finally(() => {
                this.isLocating = false;
            });
    }

    submitEmergency() {
        this.emgError = '';

        if (!this.emgLocation || !this.emgPhone) {
            this.emgError = 'Please provide Phone and Location.';
            return;
        }

        if (this.phoneError) {
            return;
        }

        this.isSubmitting = true;

        requestAmbulance({
            patientId: sessionStorage.getItem('patientRecordId'),
            location: this.emgLocation,
            phone: this.emgPhone,
            lat: this.exactLat,
            lon: this.exactLon
        })
            .then(result => {
                this.emgRequestId = result;
                this.isEmergencySubmitted = true;
            })
            .catch(error => {
                this.emgError = 'Dispatch Error: ' + (error.body ? error.body.message : error.message);
            })
            .finally(() => {
                this.isSubmitting = false;
            });
    }
}