import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import uploadPatientImage from '@salesforce/apex/CarePointController.uploadImage';
import checkPatientHistory from '@salesforce/apex/CarePointController.checkPatientHistory';
import getLatestAnalysis from '@salesforce/apex/CarePointController.getLatestAnalysis';
import updateDoctorNeeded from '@salesforce/apex/CarePointController.updateDoctorNeeded';

import { _showToast } from 'c/toastUtils';

import BG_AI_TECH from '@salesforce/resourceUrl/Derm_AI_Continuum';
import BG_SECURE from '@salesforce/resourceUrl/Trusted_Care_Grid';
import BG_EMERGENCY from '@salesforce/resourceUrl/Emergency_Response_Pulse';
import BG_COMMUNITY from '@salesforce/resourceUrl/Holistic_Ecosystem';

import Human_Touch_And_Empathy from '@salesforce/resourceUrl/Human_Touch_And_Empathy';
import Scientific_Foundation from '@salesforce/resourceUrl/Scientific_Foundation';
import AI_Assisted_Dermatology from '@salesforce/resourceUrl/AI_Assisted_Dermatology';
import FHIR_DATABASE_ABDM from '@salesforce/resourceUrl/FHIR_DATABASE_ABDM'

const MAX_FILE_SIZE = 3000000;
const ALLOWED_MIME_TYPES = ['image/jpeg', 'image/jpg', 'image/png'];

const PROVERBS = [
    { text: "Wherever the art of Medicine is loved, there is also a love of Humanity.", author: "Hippocrates" },
    { text: "The good physician treats the disease; the great physician treats the patient who has the disease.", author: "William Osler" },
    { text: "Healing is a matter of time, but it is sometimes also a matter of opportunity.", author: "Hippocrates" },
    { text: "Medicine is a science of uncertainty and an art of probability.", author: "William Osler" },
    { text: "The art of healing comes from nature, not from the physician.", author: "Paracelsus" }
];

export default class CarePointHome extends NavigationMixin(LightningElement) {
    @track isLoggedIn = false;
    @track hasHistory = false;
    @track isModalOpen = false;
    @track currentProverb = {};
    observerInitialized = false;

    @track fileName = '';
    @track errorMsg = '';
    @track isUploading = false;
    @track uploadStatus = 'Submit for AI Analysis';
    base64Data = null;
    @track previewImageSrc = null;

    @track isCameraMode = false;
    @track isVideoActive = false;
    @track currentFacingMode = 'environment';
    @track capturedImageSrc = null;
    videoStream = null;

    @track isAnalyzing = false;
    @track analysisResult = null;
    pollInterval;

    get riskLevelClass() {
        if (!this.analysisResult) return 'badge-gray';
        const risk = this.analysisResult.Risk_Level__c ? this.analysisResult.Risk_Level__c.toLowerCase() : '';
        if (risk.includes('severe')) return 'badge-red';
        if (risk.includes('intermediate')) return 'badge-yellow';
        return 'badge-green';
    }

    get videoClass() {
        return this.currentFacingMode === 'user' ? 'camera-video mirrored' : 'camera-video';
    }

    get fileTabClass() {
        return this.isCameraMode ? 'toggle-tab' : 'toggle-tab active-tab';
    }

    get camTabClass() {
        return this.isCameraMode ? 'toggle-tab active-tab' : 'toggle-tab';
    }

    get bgStyle1() { return `background-image: linear-gradient(rgba(15,23,42,0.1), rgba(15,23,42,0.3)), url(${BG_AI_TECH});`; }
    get bgStyle2() { return `background-image: linear-gradient(rgba(15,23,42,0.75), rgba(15,23,42,0.85)), url(${BG_SECURE});`; }
    get bgStyle3() { return `background-image: linear-gradient(rgba(15,23,42,0.75), rgba(15,23,42,0.85)), url(${BG_EMERGENCY});`; }
    get bgStyle4() { return `background-image: linear-gradient(rgba(15,23,42,0.75), rgba(15,23,42,0.85)), url(${BG_COMMUNITY});`; }
    get featureStyle1() { return `background-image: url(${Human_Touch_And_Empathy});`; }
    get featureStyle2() { return `background-image: url(${AI_Assisted_Dermatology});`; }
    get featureStyle3() { return `background-image: url(${Scientific_Foundation});`; }
    get featureStyle4() { return `background-image: url(${FHIR_DATABASE_ABDM});`; }

    async connectedCallback() {
        const randomIndex = Math.floor(Math.random() * PROVERBS.length);
        this.currentProverb = PROVERBS[randomIndex];

        const patientId = sessionStorage.getItem('patientRecordId');
        this.isLoggedIn = !!patientId;

        if (this.isLoggedIn) {
            try {
                this.hasHistory = await checkPatientHistory({ patientId: patientId });
            } catch (error) {
                console.error('Error checking history:', error);
            }
        }
    }

    renderedCallback() {
        if (this.observerInitialized) return;
        const elements = this.template.querySelectorAll('.scroll-reveal');
        if (elements.length > 0) {
            this.observerInitialized = true;
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.classList.add('is-visible');
                    }
                });
            }, { threshold: 0.15 });
            elements.forEach(el => observer.observe(el));
        }
    }

    goLogin() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'patient_login__c' } });
    }

    goTimeline() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'clinical_timeline__c' } });
    }

    openModal() {
        this.isModalOpen = true;
        this.resetModalState();
    }

    closeModal() {
        this.isModalOpen = false;
        this.stopCamera();
        this.resetModalState();
    }

    resetModalState() {
        this.fileName = '';
        this.base64Data = null;
        this.previewImageSrc = null;
        this.errorMsg = '';
        this.isUploading = false;
        this.uploadStatus = 'Submit for AI Analysis';
        this.isCameraMode = false;
        this.isVideoActive = false;
        this.capturedImageSrc = null;
    }

    switchToDevice() {
        this.isCameraMode = false;
        this.stopCamera();
        this.fileName = '';
        this.base64Data = null;
        this.previewImageSrc = null;
    }

    async switchToCamera() {
        this.isCameraMode = true;
        this.isVideoActive = true;
        this.fileName = '';
        this.base64Data = null;
        this.previewImageSrc = null;
        this.errorMsg = '';
        this.capturedImageSrc = null;

        try {
            const constraints = { video: { facingMode: this.currentFacingMode }, audio: false };
            this.videoStream = await navigator.mediaDevices.getUserMedia(constraints);

            setTimeout(() => {
                const videoEl = this.template.querySelector('video');
                if (videoEl) {
                    videoEl.srcObject = this.videoStream;
                }
            }, 100);
        } catch (error) {
            this.errorMsg = 'Camera access denied or not available on this device.';
            this.isVideoActive = false;
        }
    }

    flipCamera() {
        this.currentFacingMode = this.currentFacingMode === 'user' ? 'environment' : 'user';
        this.stopCamera();
        this.switchToCamera();
    }

    capturePhoto() {
        const video = this.template.querySelector('video');
        const canvas = this.template.querySelector('.camera-canvas');
        const context = canvas.getContext('2d');

        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;

        if (this.currentFacingMode === 'user') {
            context.translate(canvas.width, 0);
            context.scale(-1, 1);
        }

        context.drawImage(video, 0, 0, canvas.width, canvas.height);
        const dataUrl = canvas.toDataURL('image/jpeg', 0.8);

        this.capturedImageSrc = dataUrl;
        this.isVideoActive = false;
        this.stopCamera();

        this.base64Data = dataUrl.split(',')[1];
        this.fileName = `Live_Capture_${Date.now()}.jpg`;
    }

    retakePhoto() {
        this.capturedImageSrc = null;
        this.fileName = '';
        this.base64Data = null;
        this.switchToCamera();
    }

    stopCamera() {
        if (this.videoStream) {
            this.videoStream.getTracks().forEach(track => track.stop());
            this.videoStream = null;
        }
    }

    handleFileChange(event) {
        this.errorMsg = '';
        const file = event.target.files[0];
        if (!file) return;

        if (!ALLOWED_MIME_TYPES.includes(file.type)) {
            this.setErrorState('Invalid file format. Please upload a JPG or PNG image.');
            return;
        }

        if (file.size > MAX_FILE_SIZE) {
            this.setErrorState('File is too large. Please select an image under 3MB.');
            return;
        }

        this.fileName = file.name;

        const reader = new FileReader();
        reader.onload = () => {
            this.previewImageSrc = reader.result;
            this.base64Data = reader.result.split(',')[1];
        };
        reader.readAsDataURL(file);
    }

    removeFile() {
        this.fileName = '';
        this.base64Data = null;
        this.previewImageSrc = null;
        const fileInput = this.template.querySelector('#modalFileInput');
        if (fileInput) fileInput.value = '';
    }

    setErrorState(message) {
        this.errorMsg = message;
        this.fileName = '';
        this.base64Data = null;
        this.previewImageSrc = null;
    }

    async uploadToSalesforce() {
        if (!this.base64Data || !this.fileName) {
            this.errorMsg = 'Please select a file or capture a photo first.';
            return;
        }

        this.isUploading = true;
        this.uploadStatus = 'Uploading securely...';
        const recordId = sessionStorage.getItem('patientRecordId');

        try {
            await uploadPatientImage({
                base64Data: this.base64Data,
                fileName: this.fileName,
                recordId: recordId
            });

            this.uploadStatus = 'Success!';
            setTimeout(() => { this.closeModal(); }, 1500);

            this.isAnalyzing = true;
            this.startPollingForResults();
        } catch (error) {
            this.errorMsg = JSON.stringify(error) + ' Upload failed. Please try again.';
            this.isUploading = false;
            this.uploadStatus = 'Submit for AI Analysis';
        }
    }

    startPollingForResults() {
        const currentSessionPatientId = sessionStorage.getItem('patientRecordId');
        if (!currentSessionPatientId) {
            this.isAnalyzing = false;
            return;
        }

        this.pollInterval = setInterval(() => {
            getLatestAnalysis({ patientId: currentSessionPatientId })
                .then(result => {
                    if (result) {
                        clearInterval(this.pollInterval);
                        this.isAnalyzing = false;
                        this.analysisResult = result;
                    }
                })
                .catch(error => {
                    clearInterval(this.pollInterval);
                    this.isAnalyzing = false;
                });
        }, 3000);
    }

    handleAppointment(event) {
        const isNeeded = event.target.dataset.value === 'yes';
        updateDoctorNeeded({ analysisId: this.analysisResult.Id, isNeeded: isNeeded })
            .then(() => {
                _showToast(this, isNeeded ? 'Appointment Requested' : 'Analysis Saved', 
                    isNeeded ? 'Our team will contact you shortly to schedule an appointment.' : 'Your record has been securely updated.', 
                    'success', 'dismissible');
                this.analysisResult = null; 
            })
            .catch(error => {
                _showToast(this, 'Error', error.body ? error.body.message : 'An error occurred.', 'error', 'dismissible');
            });
    }

    closeAnalysisModal() {
        this.analysisResult = null;
    }
}