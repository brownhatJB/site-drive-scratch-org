import { LightningElement, api, track,wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';

import getReceivableItems from '@salesforce/apex/PaymentPlanTemplateEdit.getReceivableItems';
import getPaymentPlanItems from '@salesforce/apex/PaymentPlanTemplateEdit.getPaymentPlanItems';
import getTemplateItems from '@salesforce/apex/PaymentPlanTemplateEdit.getTemplateItems';
import saveTemplateItem from '@salesforce/apex/PaymentPlanTemplateEdit.saveTemplateItem';
import saveTemplateItems from '@salesforce/apex/PaymentPlanTemplateEdit.saveTemplateItems';
import deleteTemplateItem from '@salesforce/apex/PaymentPlanTemplateEdit.deleteTemplateItem';
import getMilestones from '@salesforce/apex/PaymentPlanTemplateEdit.getMilestones';

import TEMPLATE_ITEM_NAME from '@salesforce/schema/Template_Item__c.Name';
import RECEIVABLE_FIELD from '@salesforce/schema/Template_Item__c.Item_Name__c';
import PAYMENT_ITEM_FIELD from '@salesforce/schema/Template_Item__c.Payment_Item_Master__c';
import PERCENTAGE_FIELD from '@salesforce/schema/Template_Item__c.Percentage__c';
import ORDER_FIELD from '@salesforce/schema/Template_Item__c.Order__c';
import PAYMENT_BASED_ON_FIELD from '@salesforce/schema/Template_Item__c.Payment_Based_On__c';
import DAYS_FIELD from '@salesforce/schema/Template_Item__c.Days__c';
import DUE_DATE_FIELD from '@salesforce/schema/Template_Item__c.Tentative_Due_Date__c';
import MILESTONE_FIELD from '@salesforce/schema/Template_Item__c.Milestone__c';
import TEMPLATE_ITEM_OBJECT from '@salesforce/schema/Template_Item__c';
import ID_FIELD from '@salesforce/schema/Template_Item__c.Id';
import PAYMENT_PLAN_TEMPLATE_FIELD from '@salesforce/schema/Template_Item__c.Payment_Plan_Template__c';



export default class Payment_plan_template_editing extends LightningElement {

    @api recordId;

    @track receivableOptions = [];
    @track paymentPlanOptions = [];
    @track templateItems = [];

    selectedReceivable;
    selectedPaymentItem;
    percentage;
    order;
    paymentBasedOn;
    days;
    tentativeDueDate;
    selectedMilestone;
    draftValues = [];
    milestoneOptions = [];

    remainingPercentage = 100;

    editMode = false;
    editRecordId;

    isSaving = false;

    @wire(getObjectInfo, { objectApiName: TEMPLATE_ITEM_OBJECT })
        templateItemInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$templateItemInfo.data.defaultRecordTypeId',
        fieldApiName: PAYMENT_BASED_ON_FIELD
    })
    paymentBasedOnPicklist({ data, error }) {

        if (data) {
            this.paymentBasedOnOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        }

        if (error) {
            console.error(error);
        }
    }

    columns = [

        {
        label: 'Template Item',
        fieldName: 'recordLink',
        type: 'url',
        typeAttributes: {
            label: {
                fieldName: 'templateItemName'
            },
            target: '_blank'
        }
        },
        {
            label: 'Receivable Item',
            fieldName: 'receivableName'
        },
        {
            label: 'Payment Plan Item',
            fieldName: 'paymentItemName'
        },
        {
            label: 'Percentage',
            fieldName: 'percentage',
            type: 'number',
            editable: true
        },
        {
            label: 'Order',
            fieldName: 'order',
            type: 'number',
            editable: true
        },
        {
            label: 'Payment Based On',
            fieldName: 'paymentBasedOn'
        },
        {
            label: 'Days',
            fieldName: 'days',
            editable: true
        },
        {
            label: 'Due Date',
            fieldName: 'tentativeDueDate',
            type: 'date',
            editable: true
        },
        {
            label: 'Milestone',
            fieldName: 'milestoneName'
        },
        // {
        //     type: 'button',
        //     typeAttributes: {
        //         label: 'Edit',
        //         name: 'edit',
        //         variant: 'brand'
        //     }
        // },
        {
            type: 'button',
            typeAttributes: {
                label: 'Delete',
                name: 'delete',
                variant: 'destructive'
            }
        }
    ];

    connectedCallback() {
        this.loadReceivableItems();
        this.loadPaymentPlanItems();
        this.loadTemplateItems();
        console.log('loaded items:',this.loadReceivableItems);
    }

   @wire(getMilestones, { templateId: '$recordId' })
    wiredMilestones({ data, error }) {
        if (data) {
            this.milestoneOptions = data.map(item => ({
                label: item.Name,
                value: item.Id
            }));
        } else if (error) {
            console.error(error);
        }
    }

    loadReceivableItems() {
        getReceivableItems()
            .then(result => {
                 console.log('Receivable Items Loaded:', result);
                this.receivableOptions = result.map(item => ({
                    label: item.Name,
                    value: item.Id
                }));

            })
            .catch(error => {
                console.error('Receivable Items Error:', error);
                this.showError(error);
            });
    }

    loadPaymentPlanItems() {
        getPaymentPlanItems()
            .then(result => {

                this.paymentPlanOptions = result.map(item => ({
                    label: item.Name,
                    value: item.Id
                }));

            })
            .catch(error => {
                this.showError(error);
            });
    }

   loadTemplateItems() {

    console.log('Template Id:', this.recordId);

    getTemplateItems({
        templateId: this.recordId
    })
    .then(result => {

        console.log('Template Items Loaded:', result);

        this.templateItems = result.map(item => {

            return {
                Id: item.Id,
                recordLink: '/' + item.Id,

                templateItemName: item.Name,

                receivableId: item[RECEIVABLE_FIELD.fieldApiName],
                receivableName: item.pflexmet__Item_Name__r?.Name || '',

                paymentItemId: item[PAYMENT_ITEM_FIELD.fieldApiName],
                paymentItemName: item.pflexmet__Payment_Item_Master__r?.Name || '',
                
                percentage: item[PERCENTAGE_FIELD.fieldApiName],

                order: item[ORDER_FIELD.fieldApiName],

                paymentBasedOn: item[PAYMENT_BASED_ON_FIELD.fieldApiName],

                days: item[DAYS_FIELD.fieldApiName],

                tentativeDueDate: item[DUE_DATE_FIELD.fieldApiName],

                milestone: item[MILESTONE_FIELD.fieldApiName],
                milestoneName: item.pflexmet__Milestone__r?.Name || '',
            };

        });

        console.log('Mapped Template Items:', this.templateItems);

        this.calculateRemaining();

    })
    .catch(error => {

        console.error('Template Items Error:', error);
        this.showError(error);

    });

    }
    
    get buttonLabel() {
    return this.editMode ? 'Update' : 'Add';
    }
    get showDays() {
    return this.paymentBasedOn === 'Due Days' ||
           this.paymentBasedOn === 'Post Date Handover';
    }
    get showDueDate() {
        return this.paymentBasedOn === 'Due date';
    }
    get showMilestone() {
        return this.paymentBasedOn === 'Milestone';
    }
    

    handlePaymentBasedOn(event) {

    this.paymentBasedOn = event.detail.value;
    console.log('Selected Payment Based On:', this.paymentBasedOn);
    this.days = null;
    this.tentativeDueDate = null;
    this.selectedMilestone = null;
    }

    handleDays(event) {
        this.days = event.target.value;
    }
    handleTentativeDueDate(event) {
        this.tentativeDueDate = event.target.value;
    }
    handleMilestone(event) {
        this.selectedMilestone = event.detail.value;
    }

    handleReceivableChange(event) {

        this.selectedReceivable = event.detail.value;
        this.calculateRemaining();

    }

  handleInlineSave(event) {

    console.log('Draft Values', JSON.stringify(event.detail.draftValues));

    const updatedFields = event.detail.draftValues.map(item => ({
        Id: item.Id,
        [PERCENTAGE_FIELD.fieldApiName]: item.percentage,
        [ORDER_FIELD.fieldApiName]: item.order,
        [DUE_DATE_FIELD.fieldApiName]: item.tentativeDueDate,
        [DAYS_FIELD.fieldApiName]: item.days,
        [MILESTONE_FIELD.fieldApiName]: item.milestone
    }));

    console.log('Updated Fields', JSON.stringify(updatedFields));

    console.log('Calling Apex...');

    saveTemplateItems({
    templateItems: updatedFields
})
.then(() => {

    this.showToast(
        'Success',
        'Updated Successfully',
        'success'
    );

    this.draftValues = [];

    setTimeout(() => {
        window.location.reload();
    }, 800);

})
.catch(error => {

    this.draftValues = [];

    this.showError(error);

});
}

    handlePaymentItemChange(event) {
        this.selectedPaymentItem = event.detail.value;
    }

    handlePercentage(event) {
        this.percentage = Number(event.target.value);
    }
    handleOrder(event) {
    this.order = Number(event.target.value);
    }

    calculateRemaining() {

        if (!this.selectedReceivable) {
            this.remainingPercentage = 100;
            return;
        }

        let used = 0;

        this.templateItems.forEach(item => {

            if (
                item.receivableId === this.selectedReceivable &&
                item.Id !== this.editRecordId
            ) {

                used += Number(item.percentage);
            }
        });
        this.remainingPercentage = 100 - used;

    }

    get showRemainingPercentage() {
    return !!this.selectedReceivable;
    }

    handleSave() {

     if (this.isSaving) {
        return;
    }

    this.isSaving = true;

    if (!this.validate()) {
        this.isSaving = false;
        return;
    }


        const templateItem = {};
        templateItem[ID_FIELD.fieldApiName] =
            this.editMode ? this.editRecordId : null;


        templateItem[PAYMENT_PLAN_TEMPLATE_FIELD.fieldApiName] = this.recordId;
        templateItem[RECEIVABLE_FIELD.fieldApiName] = this.selectedReceivable;
        templateItem[PAYMENT_ITEM_FIELD.fieldApiName] = this.selectedPaymentItem;
        templateItem[PERCENTAGE_FIELD.fieldApiName] = this.percentage;
        templateItem[ORDER_FIELD.fieldApiName] = this.order;
        templateItem[PAYMENT_BASED_ON_FIELD.fieldApiName] = this.paymentBasedOn;
        templateItem[DAYS_FIELD.fieldApiName] = this.days;
        templateItem[DUE_DATE_FIELD.fieldApiName] = this.tentativeDueDate;
        templateItem[MILESTONE_FIELD.fieldApiName] = this.selectedMilestone;
        console.log('Before Save:', JSON.stringify(templateItem));

        saveTemplateItem({
            templateItem: templateItem
        })
            .then(() => {

                this.showToast(
                    'Success',
                    this.editMode ? 'Template Item Updated' : 'Template Item Added',
                    'success'
                );      
                // this.clearForm();
                // this.loadTemplateItems()
                setTimeout(() => {
                window.location.reload();
            }, 1000);

            })
            .catch(error => {
                this.isSaving = false;
                this.showError(error);               
            });
    }

    handleRowAction(event) {

        const action = event.detail.action.name;
        const row = event.detail.row;

        if (action === 'edit') {
            this.editRecord(row);
        }
        if (action === 'delete') {
            this.deleteRecord(row.Id);
        }
    }

    // editRecord(row) {

    //     this.editMode = true;
    //     this.editRecordId = row.Id;
    //     this.selectedReceivable = row.receivableId;
    //     this.selectedPaymentItem = row.paymentItemId;
    //     this.percentage = row.percentage;
    //     this.order=row.order;
    //     this.paymentBasedOn = row.paymentBasedOn;
    //     this.days = row.days;
    //     this.tentativeDueDate = row.tentativeDueDate;
    //     this.selectedMilestone = row.milestone;
    //     this.calculateRemaining();

    // }

    deleteRecord(id) {

        deleteTemplateItem({
            templateItemId: id
        })
            .then(() => {

                this.showToast(
                    'Success',
                    'Deleted Successfully',
                    'success'
                );
                // this.loadTemplateItems();
                setTimeout(() => {
                window.location.reload();
            }, 1000);

            })
            .catch(error => {
                this.showError(error);
            });
    }

    validate() {

        if (!this.selectedReceivable) {
            this.showToast(
                'Error',
                'Select Receivable Item',
                'error'
            );
            return false;

        }

        if (!this.selectedPaymentItem) {
            this.showToast(
                'Error',
                'Select Payment Plan Item',
                'error'
            );
            return false;
        }

        if (!this.order) {

        this.showToast(
            'Error',
            'Enter Order',
            'error'
        );
        return false;
        }

        if (!this.percentage) {

            this.showToast(
                'Error',
                'Enter Percentage',
                'error'
            );
            return false;
        }

        if (this.percentage <= 0) {

            this.showToast(
                'Error',
                'Percentage should be greater than zero.',
                'error'
            );
            return false;
        }
        if (this.percentage > this.remainingPercentage) {

            this.showToast(
                'Error',
                'Only ' + this.remainingPercentage + '% remaining.',
                'error'
            );
            return false;
        }
          const duplicateOrder = this.templateItems.some(item =>
            item.order == this.order &&
            item.Id !== this.editRecordId
            );
            if (duplicateOrder) {
                this.showToast(
                    'Error',
                    'Order already exists.',
                    'error'
                );
                return false;
            }
                return true;
    }

    clearForm() {

        this.editMode = false;
        this.editRecordId = null;
        this.selectedReceivable = null;
        this.selectedPaymentItem = null;
        this.percentage = null;
        this.order= null;
        this.remainingPercentage = 100;
        this.editMode = false;
        this.editRecordId = null;
        this.paymentBasedOn = null;
        this.days = null;
        this.tentativeDueDate = null;
        this.selectedMilestone = null;

    }
    showToast(title, message, variant) {

        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

  showError(error) {

    console.log('Error Object:', JSON.stringify(error));

    let message = 'Unknown Error';

    if (error && error.body && error.body.message) {
        message = error.body.message;
    }
    else if (error && error.message) {
        message = error.message;
    }


    this.dispatchEvent(
        new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error',
            mode: 'sticky'
        })
    );
}
}