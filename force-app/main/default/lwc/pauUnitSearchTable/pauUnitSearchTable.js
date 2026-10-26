import { LightningElement, wire, track, api } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// Apex Controller Imports
import getPAUunits from '@salesforce/apex/pauUnitSearchDataTable.getPAUunits';
import getAvailableunits from '@salesforce/apex/pauUnitSearchDataTable.getAvailableunits';
import getunitsforUnblock from '@salesforce/apex/pauUnitSearchDataTable.getunitsforUnblock';
import getunitsforBlock from '@salesforce/apex/pauUnitSearchDataTable.getunitsforBlock';
import createPAU from '@salesforce/apex/batchApexPAU.createPAU';
import isPAUJobPending from '@salesforce/apex/batchApexPAU.isPAUJobPending';

// Datatable columns definition
const COLUMNS = [
    {
        label: 'Unit',
        fieldName: 'linkAccount',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_blank'
        }
    },
    { label: 'Unit Type', fieldName: 'pflexmet__Type__c' },
    { label: 'Unit View', fieldName: 'pflexmet__View__c' },
    { label: 'Status', fieldName: 'pflexmet__Status__c' },
    { label: 'Bedrooms', fieldName: 'pflexmet__Bedrooms__c' },
    { label: 'Unit Price', fieldName: 'pflexmet__Unit_Price__c', type: 'currency' },
    { label: 'Property', fieldName: 'pflexmet__PropertyName__c' },
    { label: 'Total Area', fieldName: 'pflexmet__Total_Area__c' },
    { label: 'Tax Value', fieldName: 'pflexmet__Tax_Value__c', type: 'currency' },
    { label: 'Total Price', fieldName: 'pflexmet__Unit_Price_Including_Tax__c', type: 'currency' }
];

export default class PauUnitSearchTable extends NavigationMixin(LightningElement) {
    col = COLUMNS;

    // Filter properties
    property = null;
    type = null;
    view = null;
    pricemax = null;
    pricemin = null;
    areamax = null;
    areamin = null;
    floor = null;
    bedroom = null;
    furnish = null;
    unit = null;

    visibleProducts = [];
    @api selectedRecordIds = [];
    @api varSelectedRows = [];
    @api varPAUId;
    @api activityType;
    @api objectApiName;

    @track isBatchPending = false;
    @track isLoading = false;
    @track data = [];
    @track error;
    @track items = [];
    @track recordCount = 20;
    @track loadMoreStatus = '';
    @track totalRecountCount = 0;
    @track targetDatatable;
    @track allUnits = [];

    pollingInterval;

    // Extract query parameters from current page reference
    @wire(CurrentPageReference)
    currentPageReferenceHandler(pageRef) {
        if (pageRef && pageRef.state) {
            const { c__varPAUId, c__activityType, c__objectApiName } = pageRef.state;

            if (c__varPAUId) {
                this.varPAUId = c__varPAUId;
            }
            if (c__activityType) {
                this.activityType = c__activityType;
            }
            if (c__objectApiName) {
                this.objectApiName = c__objectApiName;
            }
        }
    }

    // Lifecycle hooks
    connectedCallback() {
        this.loadInitialUnits();
        this.checkPAUJobStatus();
    }

    disconnectedCallback() {
        this.stopPolling();
    }

    /**
     * @description Checks whether a batch job is currently active
     */
    checkPAUJobStatus() {
        isPAUJobPending()
            .then((result) => {
                this.isBatchPending = result;
                if (result) {
                    this.startPolling();
                } else {
                    this.stopPolling();
                }
            })
            .catch((error) => {
                console.error('Error checking PAU Job status:', error);
            });
    }

    startPolling() {
        if (!this.pollingInterval) {
            this.pollingInterval = setInterval(() => {
                this.checkPAUJobStatus();
            }, 4000);
        }
    }

    stopPolling() {
        if (this.pollingInterval) {
            clearInterval(this.pollingInterval);
            this.pollingInterval = null;
        }
    }

    /**
     * @description Fetches units dynamically based on the active activity type
     */
    loadInitialUnits() {
        this.isLoading = true;
        const queryParams = {
            unitType: this.type,
            bedrooms: this.bedroom,
            minPrice: this.pricemin,
            maxPrice: this.pricemax,
            property: this.property,
            view: this.view,
            maxArea: this.areamax,
            minArea: this.areamin,
            floorNumber: this.floor,
            furnishStatus: this.furnish,
            unitStatus: null,
            unitName: this.unit,
            varPAUId: this.varPAUId
        };

        let loadMethod;
        switch (this.activityType) {
            case 'Update':
                loadMethod = getPAUunits(queryParams);
                break;
            case 'Block':
                loadMethod = getunitsforBlock(queryParams);
                break;
            case 'Unblock':
                loadMethod = getunitsforUnblock(queryParams);
                break;
            case 'Release':
                loadMethod = getAvailableunits(queryParams);
                break;
            default:
                loadMethod = getPAUunits(queryParams);
                break;
        }

        if (loadMethod) {
            loadMethod
                .then((result) => {
                    this.isLoading = false;
                    if (result) {
                        this.allUnits = result;
                        this.processData(result);
                    }
                })
                .catch((error) => {
                    this.isLoading = false;
                    this.error = error;
                    this.showToast('Error', 'Failed to retrieve units.', 'error');
                });
        }
    }

    /**
     * @description Formats records for datatable lazy loading
     */
    processData(data) {
        const result = JSON.parse(JSON.stringify(data));
        result.forEach((record) => {
            record.linkAccount = '/' + record.Id;
        });

        this.totalRecountCount = result.length;
        this.items = result;
        this.loadInitialData();
    }

    loadInitialData() {
        this.data = this.items.slice(0, this.recordCount);
        if (this.totalRecountCount > this.recordCount) {
            this.loadMoreStatus = 'Load More';
        }
    }

    handleLoadMore() {
        this.recordCount += 20;
        this.loadMoreStatus = 'Loading';

        if (this.recordCount <= this.totalRecountCount) {
            this.data = this.items.slice(0, this.recordCount);
        } else {
            this.loadMoreStatus = '';
        }
    }

    /**
     * @description Event handler triggered when filter criteria change
     */
    searchfilter(event) {
        const detail = event.detail;

        this.property = detail.property || null;
        this.type = detail.type || null;
        this.view = detail.view || null;
        this.pricemax = detail.pricemax || 987456123;
        this.pricemin = detail.pricemin || 0;
        this.areamax = detail.areamax || 987456123;
        this.areamin = detail.areamin || 0;
        this.floor = detail.floor || null;
        this.bedroom = detail.bedroom || null;
        this.furnish = detail.furnished || null;
        this.unit = detail.name || null;

        this.loadInitialUnits();
    }

    // Row selection handling
    selectedRecordMap = {};

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;

        switch (event.detail.config.action) {
            case 'selectAllRows':
            case 'rowSelect':
                this.selectedRecordMap = {};
                selectedRows.forEach((row) => {
                    this.selectedRecordMap[row.Id] = true;
                });
                break;

            case 'rowDeselect':
            case 'deselectAllRows':
                for (const id in this.selectedRecordMap) {
                    if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
                        delete this.selectedRecordMap[id];
                    }
                }
                break;

            default:
                break;
        }

        this.selectedRecordIds = Object.keys(this.selectedRecordMap);
    }

    /**
     * @description Handler when batch creation button is clicked
     */
    handleInvokeBatchJob() {
        if (!this.selectedRecordIds || this.selectedRecordIds.length === 0) {
            this.showToast('Validation Error', 'Please select at least one Unit record.', 'warning');
            return;
        }

        if (!this.varPAUId) {
            this.showToast('Validation Error', 'PAU Record ID is missing.', 'error');
            return;
        }

        this.callApexMethod(this.selectedRecordIds, this.varPAUId);
    }

    callApexMethod(selectedRecordIds, varPAUId) {
        this.isLoading = true;

        createPAU({
            selectedRecordIds: selectedRecordIds,
            varPAUId: varPAUId
        })
            .then(() => {
                this.isLoading = false;
                this.showToast('Success', 'Batch processing job enqueued.', 'success');

                // Clear selection
                this.selectedRecordMap = {};
                this.selectedRecordIds = [];
                this.varSelectedRows = [];

                // Navigate back to PAU Record Page after enqueuing
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.varPAUId,
                        objectApiName: 'Property_Attribute_Update__c',
                        actionName: 'view'
                    }
                });
                  setTimeout(() => {
                        window.location.reload();
                    }, 1000);
            })
            .catch((error) => {
                this.isLoading = false;
                const message = error?.body?.message || 'An error occurred while launching the batch job.';
                this.showToast('Error Starting Batch', message, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    Refresh() {
        this.loadInitialUnits();
    }
}