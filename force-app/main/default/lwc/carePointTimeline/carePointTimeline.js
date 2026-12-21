import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getPatientTimeline from '@salesforce/apex/CarePointController.getPatientTimeline';
import getPrescriptionPDFBase64 from '@salesforce/apex/CarePointPDFDownloadController.getPrescriptionPDFBase64';

export default class CarePointTimeline extends NavigationMixin(LightningElement) {
    @track timelineRecords = [];
    @track hasData = true;

    @track downloadingId = null;

    _retried = false;

    connectedCallback() {
        const patientId = sessionStorage.getItem('patientRecordId');
        if (!patientId) {
            this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'patient_login__c' } });
            return;
        }
        this.loadHistory(patientId);
    }

    // loadHistory(patientId) {
    //     getPatientTimeline({ patientId: patientId })
    //         .then(result => {
    //             console.log('Result: ' + JSON.stringify(result));
    //             if (result && result.length > 0) {
    //                 this.timelineRecords = result.map((item, index) => {
    //                     let formattedDate = 'Date Unavailable';
    //                     if (item.record.Visit_Date__c) {
    //                         const dateObj = new Date(item.record.Visit_Date__c);
    //                         formattedDate = dateObj.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
    //                     }

    //                     let formattedTime = 'Time Unavailable';
    //                     if (item.record.Appointment__r && item.record.Appointment__r.Appointment_Time__c != null) {
    //                         let ms = item.record.Appointment__r.Appointment_Time__c;
    //                         let totalMins = Math.floor(ms / 60000);
    //                         let hours = Math.floor(totalMins / 60);
    //                         let mins = totalMins % 60;

    //                         let ampm = hours >= 12 ? 'PM' : 'AM';
    //                         hours = hours % 12;
    //                         hours = hours ? hours : 12;
    //                         let minsStr = mins < 10 ? '0' + mins : mins;

    //                         formattedTime = `${hours}:${minsStr} ${ampm}`;
    //                     }

    //                     let processedMedications = (item.medications || []).map(med => ({
    //                         ...med,
    //                         medicineName: med.Medicine__r?.Name || 'Unknown Medicine'
    //                     }));

    //                     return {
    //                         ...item,
    //                         formattedDate: formattedDate,
    //                         formattedTime: formattedTime,
    //                         imageUrls: item.imageUrls,

    //                         medications: processedMedications,
    //                         hasMedications: item.medications && item.medications.length > 0,

    //                         downloadLabel: '📥 Download PDF',
    //                         isDownloading: false,

    //                         isExpanded: false,
    //                         toggleIconName: 'utility:chevronright',

    //                         isDermOpen: false, dermIconName: 'utility:chevronright',
    //                         isApptOpen: false, apptIconName: 'utility:chevronright',
    //                         isPrescOpen: false, prescIconName: 'utility:chevronright',
    //                         isImagesOpen: false, imagesIconName: 'utility:chevronright',
    //                         isHumanOpen: false, humanIconName: 'utility:chevronright',
    //                         isAiOpen: false, aiIconName: 'utility:chevronright',

    //                         dermRef: item.record.Dermatologist__r || {},
    //                         apptRef: item.record.Appointment__r || {},
    //                         prescRef: item.record.Prescription__r || {},
    //                         analysisRef: item.record.Image_Analysis__r || {}
    //                     };
    //                 });
    //                 this.hasData = true;
    //             } else {
    //                 this.hasData = false;
    //             }
    //         })
    //         .catch(error => {
    //             console.error('Error fetching timeline:', error);
    //             this.hasData = false;
    //         });
    // }

    loadHistory(patientId) {
        getPatientTimeline({ patientId: patientId })
            .then(result => {
                console.log('Result: ' + JSON.stringify(result));
                //Newly Added
                const hasRecordsWithAnalysis = result.some(item =>
                    item.record && item.record.Image_Analysis__c
                );
                const hasMissingImages = result.some(item =>
                    item.record && item.record.Image_Analysis__c &&
                    (!item.imageUrls || item.imageUrls.length === 0)
                );

                if (hasRecordsWithAnalysis && hasMissingImages && !this._retried) {
                    this._retried = true;
                    setTimeout(() => this.loadHistory(patientId), 30000); // 30 seconds
                    return;
                }

                //-----END

                if (result && result.length > 0) {
                    this.timelineRecords = result.map((item, index) => {
                        let formattedDate = 'Date Unavailable';
                        if (item.record.Visit_Date__c) {
                            const dateObj = new Date(item.record.Visit_Date__c);
                            console.log('Visit_Date__c: ' + item.record.Visit_Date__c);
                            console.log('dateObject: ' + dateObj);
                            formattedDate = dateObj.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
                        }

                        let formattedTime = 'Time Unavailable';
                        if (item.record.Appointment__r && item.record.Appointment__r.Appointment_Time__c != null) {
                            let ms = item.record.Appointment__r.Appointment_Time__c;
                            let totalMins = Math.floor(ms / 60000);
                            let hours = Math.floor(totalMins / 60);
                            let mins = totalMins % 60;

                            let ampm = hours >= 12 ? 'PM' : 'AM';
                            hours = hours % 12;
                            hours = hours ? hours : 12;
                            let minsStr = mins < 10 ? '0' + mins : mins;

                            formattedTime = `${hours}:${minsStr} ${ampm}`;
                        }

                        let processedMedications = (item.medications || []).map(med => ({
                            ...med,
                            medicineName: med.Medicine__r?.Name || 'Unknown Medicine'
                        }));

                        // NEW: Process Bill Details and Formatting safely
                        const bill = item.bill || null;
                        let billStatusClass = 'timing-badge';
                        let formattedBillDate = 'N/A';
                        let grossTotal = '0.00';
                        let hasDiscount = false;

                        if (bill) {
                            billStatusClass = bill.Payment_Status__c === 'Paid' ? 'timing-badge badge-paid' : 'timing-badge badge-pending';

                            if (bill.Bill_Date__c) {
                                const bDateObj = new Date(bill.Bill_Date__c);
                                formattedBillDate = bDateObj.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
                            }

                            bill.Net_Payable__c = bill.Net_Payable__c || 0;
                            bill.Consultation_Fee__c = bill.Consultation_Fee__c || 0;
                            bill.Pharmacy_Total__c = bill.Pharmacy_Total__c || 0;
                            bill.Discount_Amount_Percentage__c = bill.Discount_Amount_Percentage__c || 0;
                            bill.Payment_Mode__c = bill.Payment_Mode__c || 'N/A';

                            // Calculate UI Helpers
                            grossTotal = (bill.Consultation_Fee__c + bill.Pharmacy_Total__c).toFixed(2);
                            hasDiscount = bill.Discount_Amount_Percentage__c > 0;
                        }

                        let processedBillLines = (item.billLines || []).map(line => ({
                            ...line,
                            // Safely extract the lookup name
                            medicineName: line.Medicine__r?.Name || 'Unknown Item'
                        }));

                        let totalTax = item.totalTax ? item.totalTax.toFixed(2) : '0.00';

                        return {
                            ...item,
                            formattedDate: formattedDate,
                            formattedTime: formattedTime,

                            imageUrls: item.imageUrls,
                            singleImageUrl: (item.imageUrls && item.imageUrls.length > 0) ? item.imageUrls[0] : null,
                            hasImage: item.imageUrls && item.imageUrls.length > 0,

                            medications: processedMedications,
                            hasMedications: item.medications && item.medications.length > 0,

                            // NEW: Bill mappings
                            hasBill: bill !== null,
                            billRef: bill || {},
                            billLines: processedBillLines,            // NEW
                            hasBillLines: processedBillLines.length > 0, // NEW
                            totalTax: totalTax,                       // NEW
                            isBillOpen: false,
                            billIconName: 'utility:chevronright',
                            billStatusClass: billStatusClass,
                            formattedBillDate: formattedBillDate,
                            grossTotal: grossTotal,
                            hasDiscount: hasDiscount,

                            downloadLabel: '📥 Download PDF',
                            isDownloading: false,

                            isExpanded: false,
                            toggleIconName: 'utility:chevronright',

                            isDermOpen: false, dermIconName: 'utility:chevronright',
                            isApptOpen: false, apptIconName: 'utility:chevronright',
                            isPrescOpen: false, prescIconName: 'utility:chevronright',
                            isImagesOpen: false, imagesIconName: 'utility:chevronright',
                            isHumanOpen: false, humanIconName: 'utility:chevronright',
                            isAiOpen: false, aiIconName: 'utility:chevronright',

                            dermRef: item.record.Dermatologist__r || {},
                            apptRef: item.record.Appointment__r || {},
                            prescRef: item.record.Prescription__r || {},
                            analysisRef: item.record.Image_Analysis__r || {}
                        };
                    });
                    this.hasData = true;
                } else {
                    this.hasData = false;
                }
            })
            .catch(error => {
                console.error('Error fetching timeline:', error);
                this.hasData = false;
            });
    }

    toggleDetails(event) {
        const recordId = event.currentTarget.dataset.id;
        this.timelineRecords = this.timelineRecords.map(item => {
            if (item.record.Id === recordId) {
                const expanded = !item.isExpanded;
                return {
                    ...item,
                    isExpanded: expanded,
                    toggleIconName: expanded ? 'utility:chevrondown' : 'utility:chevronright'
                };
            }
            return item;
        });
    }

    toggleInner(event) {
        const recordId = event.currentTarget.dataset.id;
        const section = event.currentTarget.dataset.section;

        this.timelineRecords = this.timelineRecords.map(item => {
            if (item.record.Id === recordId) {
                const isCurrentlyOpen = item[section];

                let baseName = section.replace('is', '').replace('Open', '');
                let iconProp = baseName.charAt(0).toLowerCase() + baseName.slice(1) + 'IconName';

                return {
                    ...item,
                    [section]: !isCurrentlyOpen,
                    [iconProp]: !isCurrentlyOpen ? 'utility:chevrondown' : 'utility:chevronright'
                };
            }
            return item;
        });
    }

    get isDownloading() {
        return this.downloadingId !== null;
    }

    async handleDownloadPDF(event) {
        const prescriptionId = event.currentTarget.dataset.prescId;

        this.timelineRecords = this.timelineRecords.map(item => {
            if (item.record.Prescription__c === prescriptionId) {
                return { ...item, downloadLabel: '⏳ Generating...', isDownloading: true };
            }
            return item;
        });

        try {
            const base64 = await getPrescriptionPDFBase64({ prescriptionId });

            const byteCharacters = atob(base64);
            const byteNumbers = new Array(byteCharacters.length);
            for (let i = 0; i < byteCharacters.length; i++) {
                byteNumbers[i] = byteCharacters.charCodeAt(i);
            }
            const byteArray = new Uint8Array(byteNumbers);
            const blob = new Blob([byteArray], { type: 'application/pdf' });

            const url = URL.createObjectURL(blob);
            const link = document.createElement('a');
            link.href = url;
            link.download = `CarePoint_Prescription.pdf`;
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            URL.revokeObjectURL(url);

        } catch (error) {
            console.error('PDF Download Error:', error);
        } finally {
            this.timelineRecords = this.timelineRecords.map(item => {
                if (item.record.Prescription__c === prescriptionId) {
                    return { ...item, downloadLabel: '📥 Download PDF', isDownloading: false };
                }
                return item;
            });
        }
    }
}