import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getPatientProfile from '@salesforce/apex/CarePointController.getPatientProfile';
import updatePatientProfile from '@salesforce/apex/CarePointController.updatePatientProfile';
import deletePatientProfile from '@salesforce/apex/CarePointController.deletePatientProfile';

export default class CarePointProfile extends NavigationMixin(LightningElement) {
    @track patient = {};
    originalPatient = {};

    @track isEditing = false;
    @track isSaving = false;

    @track showDeleteModal = false;
    @track isDeleting = false;

    @track toast = { show: false, message: '', type: 'success' };

    patientId;

    connectedCallback() {
        this.patientId = sessionStorage.getItem('patientRecordId');
        if (!this.patientId) {
            this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'patient_login__c' } });
        } else {
            this.loadProfile();
        }
    }

    loadProfile() {
        getPatientProfile({ recordId: this.patientId })
            .then(result => {
                this.patient = { ...result };
                this.originalPatient = { ...result };

                sessionStorage.setItem('patientName', this.patient.First_Name__c);
            })
            .catch(error => {
                this.showToast('Error loading profile data.' + error);
            });
    }

    get genderOptions() {
        const currentGender = this.patient ? this.patient.Gender__c : '';

        return [
            { label: 'Select Gender', value: '', selected: !currentGender, disabled: true },
            { label: 'Male', value: 'Male', selected: currentGender === 'Male' },
            { label: 'Female', value: 'Female', selected: currentGender === 'Female' },
            { label: 'Other', value: 'Other', selected: currentGender === 'Other' }
        ];
    }

    get bloodGroupOptions() {
        const currentBG = this.patient ? this.patient.Blood_Group__c : '';

        return [
            { label: 'Select Blood Group', value: '', selected: !currentBG, disabled: true },
            { label: 'A+', value: 'A+', selected: currentBG === 'A+' },
            { label: 'A-', value: 'A-', selected: currentBG === 'A-' },
            { label: 'B+', value: 'B+', selected: currentBG === 'B+' },
            { label: 'B-', value: 'B-', selected: currentBG === 'B-' },
            { label: 'AB+', value: 'AB+', selected: currentBG === 'AB+' },
            { label: 'AB-', value: 'AB-', selected: currentBG === 'AB-' },
            { label: 'O+', value: 'O+', selected: currentBG === 'O+' },
            { label: 'O-', value: 'O-', selected: currentBG === 'O-' },
            { label: 'Unknown', value: 'Unknown', selected: currentBG === 'Unknown' }
        ];
    }

    get isNotEditing() { return !this.isEditing; }
    get saveBtnText() { return this.isSaving ? 'Saving...' : 'Save Changes'; }

    get userInitials() {
        let first = this.patient.First_Name__c ? this.patient.First_Name__c.charAt(0) : '';
        let last = this.patient.Last_Name__c ? this.patient.Last_Name__c.charAt(0) : '';
        return (first + last).toUpperCase();
    }

    get inputClass() {
        return this.isEditing ? 'custom-input editable-input' : 'custom-input read-only-input';
    }
    get textAreaClass() {
        return this.isEditing ? 'custom-input address-input editable-input' : 'custom-input address-input read-only-input';
    }

    toggleEdit() {
        this.isEditing = true;
    }

    cancelEdit() {
        this.isEditing = false;
        this.patient = { ...this.originalPatient };
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        let val = event.target.value;

        if (field === 'Phone__c' || field === 'Emergency_Contact__c') {
            val = val.replace(/\D/g, '').substring(0, 10);
            event.target.value = val;
        }

        this.patient[field] = val;
    }

    saveProfile() {
        this.isSaving = true;

        updatePatientProfile({ patientData: this.patient })
            .then(() => {
                this.isEditing = false;
                this.originalPatient = { ...this.patient };
                this.showToast('Profile updated successfully!', 'success');

                sessionStorage.setItem('patientName', this.patient.First_Name__c);
            })
            .catch(error => {
                this.showToast('Failed to update profile.' + error);
            })
            .finally(() => {
                this.isSaving = false;
            });
    }

    openDeleteModal() {
        this.showDeleteModal = true;
    }

    closeDeleteModal() {
        this.showDeleteModal = false;
    }

    confirmDelete() {
        this.isDeleting = true;

        deletePatientProfile({ recordId: this.patientId })
            .then(() => {
                sessionStorage.removeItem('patientRecordId');
                sessionStorage.removeItem('patientName');
                sessionStorage.clear();

                window.dispatchEvent(new CustomEvent('authstatechange'));

                this.showToast('Profile Deleted successfully!', 'success');

                this.redirectToLogin();
            })
            .catch(error => {
                this.isDeleting = false;
                this.closeDeleteModal();
                this.showToast('Failed to delete profile.', 'error');
                console.error(error);
            });
    }

    redirectToLogin() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'patient_login__c' }
        });
    }

    get toastClass() {
        return `custom-toast toast-slide-down ${this.toast.type}`;
    }
    get toastIcon() {
        return this.toast.type === 'success' ? '✅' : '⚠️';
    }

    showToast(message, type) {
        this.toast = { show: true, message, type };
        setTimeout(() => {
            this.toast.show = false;
        }, 3000);
    }
}