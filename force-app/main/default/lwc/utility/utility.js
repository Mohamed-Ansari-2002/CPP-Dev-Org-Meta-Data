import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const _showToast = (_this, title, message, variant, mode) => {
    const eventRef = new ShowToastEvent({ title, message, variant, mode });
    _this.dispatchEvent(eventRef);
}

export {
    _showToast
}