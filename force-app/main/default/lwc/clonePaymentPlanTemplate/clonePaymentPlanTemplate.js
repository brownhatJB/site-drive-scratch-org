/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         :
 * @author            : Jouhar C
 * @email             : jouhar@metadatacorp.com
 * @last modified on  : 17-07-2026
 * @last modified by  : Jouhar C
 **/

import { LightningElement, api, wire } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { NavigationMixin } from 'lightning/navigation';
import Toast from 'lightning/toast';

import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';

import PAYMENT_PLAN_TEMPLATE_OBJECT from '@salesforce/schema/Payment_Plan_template__c';

import TEMPLATE_TYPE_FIELD from '@salesforce/schema/Payment_Plan_template__c.Template_Type__c';
import STATUS_FIELD from '@salesforce/schema/Payment_Plan_template__c.Status__c';

import getTemplate from '@salesforce/apex/PaymentPlanTemplateCloneController.getTemplate';
import cloneTemplate from '@salesforce/apex/PaymentPlanTemplateCloneController.cloneTemplate';

export default class ClonePaymentPlanTemplate extends NavigationMixin(LightningElement) {


    _recordId;

    @api
    set recordId(value) {

        this._recordId = value;

        if (value) {
            this.loadTemplate();
        }
    }

    get recordId() {
        return this._recordId;
    }


    template = {
        id: null,
        name: '',
        projectId: null,
        propertyId: null,
        validFrom: null,
        validTo: null,
        allDistributed: null,
        templateType: '',
        status: '',
        templateItems: []
    };

    templateTypeOptions = [];
    statusOptions = [];

    isLoading = false;
    showSpinner = false;

    @wire(getObjectInfo, {
        objectApiName: PAYMENT_PLAN_TEMPLATE_OBJECT
    })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: TEMPLATE_TYPE_FIELD
    })
    wiredTemplateType({ data }) {

        if (data) {
            this.templateTypeOptions = data.values;
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: STATUS_FIELD
    })
    wiredStatus({ data }) {

        if (data) {
            this.statusOptions = data.values;
        }
    }

    async loadTemplate() {

        this.isLoading = true;

        try {
            this.template = await getTemplate({
                templateId: this.recordId
            });
            console.log('template JSON: ', JSON.stringify(this.template, null, 2));
            console.log('projectId: ', this.template.projectId);
            console.log('propertyId:', this.template.propertyId);
        } catch (error) {
            console.error(error);
        } finally {
            this.isLoading = false;
        }
    }

    handleParentChange(event) {

        const field = event.target.dataset.field;
        this.template = {
            ...this.template,
            [field]: event.target.value
        };
    }

    handleLookupChange(event) {

        const field = event.target.dataset.field;
        this.template = {
            ...this.template,
            [field]: event.detail.recordId
        };
    }

    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    async handleClone() {
        this.isLoading = true;

        console.log('all distributed? : ', this.template.allDistributed);

        if(!this.template.allDistributed) {
            Toast.show({
                label: 'Error',
                message: 'Sorry, All Items are not distributed',
                variant: 'error',
                mode: 'dismissible'
            });
            return;
        }

        try {
            this.showSpinner = true;
            const request = {
                parent: this.template,
                templateItems: this.template.templateItems
            };

            const newId = await cloneTemplate({
                requestJson: JSON.stringify(request)
            });

            this.dispatchEvent(new CloseActionScreenEvent());

            Toast.show({
                label: 'Success',
                message: 'Clone created successfully',
                variant: 'success',
                mode: 'dismissible'
            });

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: newId,
                    objectApiName: 'Payment_Plan_template__c',
                    actionName: 'view'
                }
            });

        } catch (error) {
            Toast.show({
                label: 'Error',
                message: 'Sorry, Failed to create clone template',
                variant: 'error',
                mode: 'dismissible'
            });
            console.error(error);
        } finally {
            this.isLoading = false;
            this.showSpinner = false;
        }
    }

    get hasTemplateItems() {
        return this.template?.templateItems?.length > 0;
    }

    get templateItemCount() {
        return this.template?.templateItems?.length || 0;
    }
}