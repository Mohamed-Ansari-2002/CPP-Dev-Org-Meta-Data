import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { _showToast } from 'c/utility';

import validateResetToken from '@salesforce/apex/CarePointController.validateResetToken';
import updatePassword from '@salesforce/apex/CarePointController.updatePassword';

export default class CarePointResetPassword extends NavigationMixin(LightningElement) {
    @track isVerifying = true;
    @track isValidToken = false;
    @track isInvalidToken = false;
    @track isLoading = false;
    @track errorMsg = '';
    
    @track passwordStrength = 0; 
    @track passwordStrengthText = '';
    
    token = '';

    get buttonText() {
        return this.isLoading ? 'Updating Password...' : 'Save New Password';
    }

    connectedCallback() {
        const urlParams = new URLSearchParams(window.location.search);
        this.token = urlParams.get('token');

        if (!this.token) {
            this.isVerifying = false;
            this.isInvalidToken = true;
            return;
        }

        validateResetToken({ token: this.token })
            .then(isValid => {
                this.isVerifying = false;
                if (isValid) {
                    this.isValidToken = true;
                } else {
                    this.isInvalidToken = true;
                }
            })
            .catch(error => {
                this.isVerifying = false;
                this.isInvalidToken = true;
            });
    }

    get strengthBarClass() {
        if (this.passwordStrength === 0) return 'strength-bar';
        if (this.passwordStrength <= 2) return 'strength-bar weak';
        if (this.passwordStrength === 3) return 'strength-bar moderate';
        return 'strength-bar strong';
    }
    get strengthTextClass() {
        if (this.passwordStrength <= 2) return 'strength-text text-weak';
        if (this.passwordStrength === 3) return 'strength-text text-moderate';
        return 'strength-text text-strong';
    }

    handlePasswordCheck(event) {
        const pwd = event.target.value;
        let score = 0;
        if (!pwd) { this.passwordStrength = 0; this.passwordStrengthText = ''; return; }
        
        if (pwd.length >= 8) score += 1;
        if (/[A-Z]/.test(pwd)) score += 1;
        if (/[0-9]/.test(pwd)) score += 1;
        if (/[^A-Za-z0-9]/.test(pwd)) score += 1;
        
        this.passwordStrength = score;
        
        if (score <= 2) this.passwordStrengthText = 'Weak (Use 8+ chars, uppercase, and numbers)';
        else if (score === 3) this.passwordStrengthText = 'Moderate';
        else this.passwordStrengthText = 'Strong';
    }

    handleResetSubmit() {
        this.errorMsg = '';
        const pwd = this.template.querySelector('[data-id="newPassword"]').value;
        const confirmPwd = this.template.querySelector('[data-id="confirmPassword"]').value;

        if (!pwd || !confirmPwd) {
            this.errorMsg = 'Please enter and confirm your new password.';
            return;
        }

        if (pwd !== confirmPwd) {
            this.errorMsg = 'Passwords do not match. Please try again.';
            return;
        }

        if (this.passwordStrength <= 2) {
            this.errorMsg = 'Please choose a stronger password.';
            return;
        }

        this.isLoading = true;

        updatePassword({ token: this.token, newRawPassword: pwd })
            .then(() => {
                _showToast(this, 'Success', 'Your password has been successfully updated.', 'success', 'dismissable');
                
                setTimeout(() => {
                    this.goLogin();
                }, 2000);
            })
            .catch(error => {
                this.errorMsg = (error.body && error.body.message) ? error.body.message : 'An error occurred. Please try again.';
                _showToast(this, 'Error', this.errorMsg, 'error', 'dismissable');
                this.isLoading = false;
            });
    }

    goLogin() {
        this[NavigationMixin.Navigate]({ 
            type: 'comm__namedPage', 
            attributes: { name: 'patient_login__c' }
        });
    }
}