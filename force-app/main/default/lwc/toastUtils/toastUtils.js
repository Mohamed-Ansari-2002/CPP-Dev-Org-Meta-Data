import Toast from 'lightning/toast';

const _showToast = (_this, label, message, variant, mode) => {
    Toast.show({label: label, message: message, variant: variant, mode: mode}, _this);
}

export {
    _showToast
}