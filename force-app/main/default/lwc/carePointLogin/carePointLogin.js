import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import loginPatient from '@salesforce/apex/CarePointController.loginPatient';
import initiatePasswordReset from '@salesforce/apex/CarePointController.initiatePasswordReset';

import { _showToast } from 'c/toastUtils';

export default class CarePointLogin extends NavigationMixin(LightningElement) {
    @track errorMsg = '';
    @track isLoading = false;
    @track isForgotMode = false;
    
    @track passwordInputType = 'password';
    @track isPasswordVisible = false;

    get buttonText() { 
        return this.isLoading ? 'Verifying...' : 'Login'; 
    }
    get resetButtonText() {
        return this.isLoading ? 'Sending...' : 'Send Reset Link';
    }

    togglePasswordVisibility(isRevealed) {
        const inputField = this.template.querySelector('[data-id="loginPassword"]');
        
        let cursorStart = 0;
        let cursorEnd = 0;
        
        if (inputField) {
            cursorStart = inputField.selectionStart;
            cursorEnd = inputField.selectionEnd;
        }

        this.passwordInputType = isRevealed ? 'text' : 'password';
        this.isPasswordVisible = isRevealed;

        if (inputField) {
            Promise.resolve().then(() => {
                inputField.focus();
                inputField.setSelectionRange(cursorStart, cursorEnd);
            });
        }
    }

    showPassword(event) {
        event.preventDefault();
        this.togglePasswordVisibility(true);
    }

    hidePassword(event) {
        event.preventDefault();
        this.togglePasswordVisibility(false);
    }

    toggleForgotMode() {
        this.isForgotMode = !this.isForgotMode;
        this.errorMsg = '';
    }

    handleKeyPress(event) {
        if (event.keyCode === 13 || event.key === 'Enter') {
            this.handleLogin();
        }
    }
    handleResetKeyPress(event) {
        if (event.keyCode === 13 || event.key === 'Enter') {
            this.handleSendReset();
        }
    }

    handleLogin() {
        const usernameInput = this.template.querySelector('[data-id="loginUsername"]').value.trim();
        const passwordInput = this.template.querySelector('[data-id="loginPassword"]').value;

        if (!usernameInput || !passwordInput) {
            this.errorMsg = 'Please enter both Username and Password.';
            return;
        }

        this.isLoading = true;
        this.errorMsg = '';
        
        loginPatient({ username: usernameInput, rawPassword: passwordInput })
            .then(result => {
                sessionStorage.setItem('patientRecordId', result.Id); 
                sessionStorage.setItem('patientName', result.First_Name__c); 
                
                _showToast(this, 'Success', 'Logged in successfully. Welcome back!', 'success', 'dismissible');
                
                setTimeout(() => {
                    this[NavigationMixin.Navigate]({ 
                        type: 'comm__namedPage', 
                        attributes: { name: 'Home' } 
                    });

                    setTimeout(() => {
                        window.location.reload();
                    }, 100);
                }, 1500);
            })
            .catch(error => {
                this.errorMsg = (error.body && error.body.message) ? error.body.message : 'Invalid Username or Password.';
                _showToast(this, 'Login Failed', this.errorMsg, 'error', 'dismissable');
                this.isLoading = false;
            });
    }

    handleSendReset() {
        const resetInput = this.template.querySelector('[data-id="resetInput"]').value.trim();

        if (!resetInput) {
            this.errorMsg = 'Please enter your Username or Email.';
            return;
        }

        this.isLoading = true;
        this.errorMsg = '';

        initiatePasswordReset({ usernameOrEmail: resetInput })
            .then(() => {
                _showToast(this, 'Email Sent', 'A secure reset link has been sent to your email address.', 'success', 'dismissable');
                this.toggleForgotMode();
            })
            .catch(error => {
                this.errorMsg = (error.body && error.body.message) ? error.body.message : 'An error occurred. Please try again.';
                
                _showToast(this, 'Account Not Found', this.errorMsg, 'error', 'dismissable');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    goSignup() {
        this[NavigationMixin.Navigate]({ 
            type: 'comm__namedPage', 
            attributes: { name: 'sign_up__c' } 
        });
    }
}