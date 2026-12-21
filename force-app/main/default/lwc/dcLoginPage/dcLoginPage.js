import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

/*
 * PLACEHOLDER ONLY — hardcoded credentials.
 * TO REPLACE LATER WITH:
 *   - Salesforce Experience Cloud native login (Site.login())
 *   - OR Apex-based authentication against a custom Doctor__c / User validation
 *   - OR Salesforce Identity / SSO
 *
 * Do NOT ship this hardcoded block to production.
 */
const VALID_USERNAME = 'dr.smith';
const VALID_PASSWORD = 'Doctor@123';

// TODO: replace with actual Experience Cloud page API name for the doctor home page
const DOCTOR_HOME_PAGE_NAME = 'Doctor_Home';

export default class DcLoginPage extends NavigationMixin(LightningElement) {
    username = '';
    password = '';
    errorMessage = '';

    handleUsernameChange(event) {
        this.username = event.target.value.trim();
    }

    handlePasswordChange(event) {
        this.password = event.target.value;
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            this.handleLogin();
        }
    }

    handleLogin() {
        if (!this.username || !this.password) {
            this.errorMessage = 'Please enter both username and password.';
            return;
        }

        // PLACEHOLDER AUTH CHECK — replace with real auth call
        if (this.username === VALID_USERNAME && this.password === VALID_PASSWORD) {
            this.errorMessage = '';
            this.navigateToDoctorHome();
        } else {
            this.errorMessage = 'Invalid credentials. Please try again.';
        }
    }

    navigateToDoctorHome() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: DOCTOR_HOME_PAGE_NAME
            }
        });
    }
}