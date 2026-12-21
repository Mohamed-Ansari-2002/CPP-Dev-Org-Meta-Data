import { LightningElement } from 'lwc';
import AI_TECH_IMG from '@salesforce/resourceUrl/CarePoint_AITech';
import SECURE_DATA_IMG from '@salesforce/resourceUrl/CarePoint_SecureData';
import EMERGENCY_IMG from '@salesforce/resourceUrl/CarePoint_Emergency';
import FHIR_DB from '@salesforce/resourceUrl/CarePoint_FHIR_DB';

export default class CarePointAboutUs extends LightningElement {
    imgAiTech = AI_TECH_IMG;
    imgSecureData = SECURE_DATA_IMG;
    imgEmergency = EMERGENCY_IMG;
    fhirDBImage = FHIR_DB;
}