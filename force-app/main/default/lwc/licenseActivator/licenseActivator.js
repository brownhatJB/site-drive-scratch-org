/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 01-22-2026
 * @last modified by  : SREERAM.R
**/
import { LightningElement, track } from 'lwc';
import activate from '@salesforce/apex/LicenseKeyConsumer.activate';

export default class LicenseActivator extends LightningElement {

    @track activationKey = '';
    @track message;
    @track messageClass;
    @track isLoading = false;

    handleChange(event) {
        this.activationKey = event.target.value;
    }

    activateLicense() {
        if (!this.activationKey) {
            this.showError('Activation key is required.');
            return;
        }

        this.isLoading = true;
        this.message = null;

        activate({ activationKey: this.activationKey })
            .then(result => {
                if (result.success) {
                    this.showSuccess(result.message || 'License activated successfully.');
                    this.activationKey = '';
                } else {
                    this.showError(result.message || 'License activation failed.');
                }
            })
            .catch(error => {
                let msg = 'Unexpected error occurred.';
                if (error && error.body && error.body.message) {
                    msg = error.body.message;
                }
                this.showError(msg);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    showSuccess(msg) {
        this.message = msg;
        this.messageClass = 'slds-text-color_success';
    }

    showError(msg) {
        this.message = msg;
        this.messageClass = 'slds-text-color_error';
    }
}