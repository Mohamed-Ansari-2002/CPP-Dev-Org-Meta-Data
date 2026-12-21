import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import registerPatient from '@salesforce/apex/CarePointController.registerPatient';
import checkDuplicateEmail from '@salesforce/apex/CarePointController.checkDuplicateEmail';
import checkDuplicatePhone from '@salesforce/apex/CarePointController.checkDuplicatePhone';
import checkDuplicateUsername from '@salesforce/apex/CarePointController.checkDuplicateUsername';
import { _showToast } from 'c/toastUtils';

export default class CarePointSignup extends NavigationMixin(LightningElement) {
    @track errorMsg = '';
    @track successMsg = false;
    @track newPatientId = '';
    @track isLoading = false;
    @track isCheckingEmail = false;

    @track isStepOne = true;
    @track isStepTwo = false;
    @track isStepThree = false;

    @track username = '';
    @track password = '';
    @track confirmPassword = '';
    @track passwordMatchError = '';
    @track passwordStrength = 0;
    @track passwordStrengthText = '';

    @track phoneError = '';
    @track emergencyPhoneError = '';

    @track patientData = {
        sObjectType: 'Patient__c',
        First_Name__c: '',
        Last_Name__c: '',
        Gender__c: '',
        Blood_Group__c: '',
        Emergency_Contact__c: '',
        Date_of_Birth__c: '',
        Email__c: '',
        Phone__c: '',
        Address__c: ''
    };

    get buttonText() {
        return this.isLoading ? 'Creating Account...' : 'Create Account';
    }

    get stepTwoBtnText() {
        return this.isCheckingEmail ? 'Verifying...' : 'Next';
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

    renderedCallback() {
        this.template.querySelectorAll('[data-field]').forEach(input => {
            const field = input.dataset.field;
            if (this.patientData[field] !== undefined) {
                input.value = this.patientData[field];
            }
        });

        const userEl = this.template.querySelector('[data-auth="username"]');
        if (userEl) userEl.value = this.username;

        const passEl = this.template.querySelector('[data-auth="password"]');
        if (passEl) passEl.value = this.password;

        const confirmEl = this.template.querySelector('[data-auth="confirm"]');
        if (confirmEl) confirmEl.value = this.confirmPassword;
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        if (field) {
            this.patientData = { ...this.patientData, [field]: event.target.value };
        }
    }

    handlePhoneChange(event) {
        let rawVal = event.target.value.replace(/\D/g, '');

        if (rawVal.length > 10) {
            rawVal = rawVal.substring(0, 10);
        }

        event.target.value = rawVal;
        this.patientData = { ...this.patientData, Phone__c: rawVal };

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
    }

    handleEmergencyPhoneChange(event) {
        let rawVal = event.target.value.replace(/\D/g, '');

        if (rawVal.length > 10) {
            rawVal = rawVal.substring(0, 10);
        }

        event.target.value = rawVal;
        this.patientData = { ...this.patientData, Emergency_Contact__c: rawVal };

        const indianPhoneRegex = /^[6-9]\d{9}$/;

        if (rawVal.length > 0 && !indianPhoneRegex.test(rawVal)) {
            if (rawVal.length === 10) {
                this.emergencyPhoneError = 'Indian mobile numbers must start with 6, 7, 8, or 9.';
            } else {
                this.emergencyPhoneError = 'Please enter exactly 10 digits.';
            }
        } else {
            this.emergencyPhoneError = '';
        }
    }

    handleUsernameChange(event) {
        this.username = event.target.value;
    }

    handlePasswordCheck(event) {
        this.password = event.target.value;
        this.checkPasswordMatch();

        let score = 0;
        if (!this.password) {
            this.passwordStrength = 0;
            this.passwordStrengthText = '';
            return;
        }

        if (this.password.length >= 8) score += 1;
        if (/[A-Z]/.test(this.password)) score += 1;
        if (/[0-9]/.test(this.password)) score += 1;
        if (/[^A-Za-z0-9]/.test(this.password)) score += 1;

        this.passwordStrength = score;

        if (score <= 2) this.passwordStrengthText = 'Weak (Use 8+ chars, uppercase, and numbers)';
        else if (score === 3) this.passwordStrengthText = 'Moderate';
        else this.passwordStrengthText = 'Strong';
    }

    handleConfirmPasswordCheck(event) {
        this.confirmPassword = event.target.value;
        this.checkPasswordMatch();
    }

    checkPasswordMatch() {
        if (this.confirmPassword && this.password !== this.confirmPassword) {
            this.passwordMatchError = 'Passwords do not match.';
        } else {
            this.passwordMatchError = '';
        }
    }

    goToStepTwo() {
        this.errorMsg = '';

        if (!this.patientData.First_Name__c) {
            this.errorMsg = 'Please provide your First Name to continue.';
            return;
        }

        if (!this.patientData.Last_Name__c) {
            this.errorMsg = 'Please provide your Last Name to continue.';
            return;
        }

        if (!this.patientData.Date_of_Birth__c) {
            this.errorMsg = 'Please provide your Date of Birth to continue.';
            return;
        }

        if (!this.patientData.Gender__c) {
            this.errorMsg = 'Please select your Gender to continue.';
            return;
        }

        if (this.emergencyPhoneError) {
            this.errorMsg = 'Please provide a valid Emergency Contact number or leave it blank.';
            return;
        }

        this.isStepOne = false;
        this.isStepTwo = true;
    }

    goToStepOne() {
        this.errorMsg = '';
        this.isStepOne = true;
        this.isStepTwo = false;
    }

    async goToStepThree() {
        this.errorMsg = '';
        this.phoneError = '';

        if (!this.patientData.Email__c || !this.patientData.Phone__c) {
            this.errorMsg = 'Please provide both Email and Phone Number.';
            return;
        }

        const indianPhoneRegex = /^[6-9]\d{9}$/;

        if (!indianPhoneRegex.test(this.patientData.Phone__c)) {
            this.errorMsg = 'Please provide a valid 10-digit Indian phone number.';
            this.phoneError = 'Invalid phone number format.';
            return;
        }

        this.isCheckingEmail = true;
        this.errorMsg = '';
        this.phoneError = '';

        try {
            const isDuplicateEmail = await checkDuplicateEmail({ email: this.patientData.Email__c });
            if (isDuplicateEmail) {
                this.errorMsg = 'This email is already registered. Please log in or use a different email.';
                this.isCheckingEmail = false;
                return;
            }

            const isDuplicatePhone = await checkDuplicatePhone({ phone: this.patientData.Phone__c });
            if (isDuplicatePhone) {
                this.errorMsg = 'This phone number is already registered. Please use a different one.';
                this.phoneError = 'Phone number already in use.';
                this.isCheckingEmail = false;
                return;
            }

            this.isStepTwo = false;
            this.isStepThree = true;

        } catch (error) {
            this.errorMsg = 'Error verifying details. Please try again.';
            console.error('Validation check error:', error);
        } finally {
            this.isCheckingEmail = false;
        }
    }

    goToStepTwoBack() {
        this.errorMsg = '';
        this.isStepTwo = true;
        this.isStepThree = false;
    }

    async handleSignup() {
        this.errorMsg = '';

        if (!this.username || !this.password) {
            this.errorMsg = 'Please fill out Username and Password.';
            return;
        }
        if (this.password !== this.confirmPassword || this.passwordStrength <= 2) {
            this.errorMsg = 'Please ensure your passwords match and are strong.';
            return;
        }

        this.isLoading = true;

        try {
            const isDuplicateUser = await checkDuplicateUsername({ username: this.username });

            if (isDuplicateUser) {
                this.errorMsg = 'This username is already taken. Please choose another one.';
                this.isLoading = false;
                return;
            }

            this.patientData.Username__c = this.username;

            const result = await registerPatient({
                newPatient: this.patientData,
                rawPassword: this.password
            });

            this.newPatientId = result.Name;
            this.successMsg = true;
            _showToast(this, 'Success!', 'Your account has been created successfully.', 'success', 'dismissable');

        } catch (error) {
            this.errorMsg = 'Error creating account: ' + (error.body ? error.body.message : error.message);
        } finally {
            this.isLoading = false;
        }
    }

    goLogin() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'patient_login__c' }
        });
    }
}