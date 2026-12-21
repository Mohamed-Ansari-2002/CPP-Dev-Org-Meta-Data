import { LightningElement, track } from 'lwc';

export default class LoanApplication extends LightningElement {

    @track currentStep = 1;
    @track formData = {
        name: 'Alex Rivera',
        email: 'alex@example.com',
        amount: 15000
    };

    get isStepOne() { return this.currentStep === 1; }
    get isStepTwo() { return this.currentStep === 2; }
    get isStepThree() { return this.currentStep === 3; }
    get isFirstStep() { return this.currentStep === 1; }
    
    get progressStyle() {
        return `width: ${(this.currentStep / 3) * 100}%`;
    }

    get buttonLabel() {
        if (this.currentStep === 1) return 'Get Started';
        if (this.currentStep === 2) return 'Apply Now';
        return 'Close';
    }

    handleAmountChange(event) {
        this.formData.amount = event.target.value;
    }

    handleNext() {
        if (this.currentStep < 3) {
            this.currentStep += 1;
        } else {
            // Logic to close or reset
            this.currentStep = 1;
        }
    }

    handleBack() {
        if (this.currentStep > 1) {
            this.currentStep -= 1;
        }
    }
}