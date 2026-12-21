import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';

import CAREPOINT_LOGO from '@salesforce/resourceUrl/CarePointLogo';

import { _showToast } from 'c/toastUtils';

export default class CarePointHeader extends NavigationMixin(LightningElement) {
    @track isLoggedIn = false;
    @track currentPageName = '';

    logoUrl = CAREPOINT_LOGO;

    @track isEmergencyModalOpen = false;

    @track isMobileMenuOpen = false;

    get navMenuClasses() {
        return this.isMobileMenuOpen ? 'nav-links open' : 'nav-links';
    }

    toggleMobileMenu() {
        this.isMobileMenuOpen = !this.isMobileMenuOpen;
    }

    openEmergencyModal() {
        this.isEmergencyModalOpen = true;
    }

    closeEmergencyModal() {
        this.isEmergencyModalOpen = false;
    }

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        if (pageRef && pageRef.attributes) {
            this.currentPageName = pageRef.attributes.name;
        }
    }

    connectedCallback() {
        this.checkAuthStatus();
        window.addEventListener('authstatechange', this.handleAuthChange.bind(this));
    }

    disconnectedCallback() {
        window.removeEventListener('authstatechange', this.handleAuthChange.bind(this));
    }

    handleAuthChange() {
        this.checkAuthStatus();
    }

    checkAuthStatus() {
        if (sessionStorage.getItem('patientRecordId')) {
            this.isLoggedIn = true;
        } else {
            this.isLoggedIn = false;
        }
    }

    get homeClass() {
        return this.currentPageName === 'Home' ? 'nav-item active' : 'nav-item';
    }
    get loginClass() {
        return this.currentPageName === 'patient_login__c' ? 'nav-item active' : 'nav-item';
    }
    get signupClass() {
        return this.currentPageName === 'sign_up__c' ? 'nav-item active' : 'nav-item';
    }
    get profileClass() {
        return this.currentPageName === 'my_profile__c' ? 'nav-item active' : 'nav-item';
    }

    goHome() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'Home' } });
    }

    goLogin() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'patient_login__c' } });
    }

    goSignup() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'sign_up__c' } });
    }

    goProfile() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'my_profile__c' } });
    }

    handleLogout() {
        sessionStorage.removeItem('patientRecordId');
        sessionStorage.removeItem('patientName');

        _showToast(this, 'Success', 'Logged out successfully.', 'success', 'dismissible');

        this.isLoggedIn = false;

        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'patient_login__c' } });

        setTimeout(() => {
            window.location.reload();
        }, 100);
    }
}