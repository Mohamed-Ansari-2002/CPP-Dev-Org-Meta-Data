import { LightningElement, api } from 'lwc';
export default class ChatImageUploader extends LightningElement {

    @api value; 
    isUploaded = false;

    handleUploadFinished(event) {
        this.isUploaded = true;
    }
}