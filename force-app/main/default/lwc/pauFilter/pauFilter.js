import { LightningElement, wire, track } from "lwc";

// Salesforce functions
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";

import { refreshApex } from "@salesforce/apex";

// Apex class
import getproperties from "@salesforce/apex/GetPropertyRecords.getproperties";

// Salesforce object schema API names
import UnitObject from "@salesforce/schema/Units__c";
import UnitTypeField from "@salesforce/schema/Units__c.Type__c";
import UnitViewField from "@salesforce/schema/Units__c.View__c";
import FurnishingStatusField from "@salesforce/schema/Units__c.Furnishing_Status__c";


export default class PauFilter extends LightningElement {

    
    // Variables
    @track FloorNumber;
    @track UnitName;
    @track NumberOfBedrooms;
    @track miniarea;
    @track maxiarea;
    @track maxiprice;
    @track miniprice;

    @track picklistValues1 = [];
    @track picklistValues2 = [];
    @track picklistValues3 = [];
    @track picklistValues4 = [];

    @track property;
    @track type;
    @track view;
    @track pricemax;
    @track pricemin;
    @track areamax;
    @track areamin;
    @track floor;
    @track bedroom;
    @track furnished;
    @track name;

    // Wires

    // Get unit object details
    @wire(getObjectInfo, { objectApiName: UnitObject })
    objectInfo;

    // Get Unit Type field values
    @wire(getPicklistValues, {
        recordTypeId: "$objectInfo.data.defaultRecordTypeId",
        fieldApiName: UnitTypeField
    })
    picklistValuesResult1({ data, error }) {
        if (data) {
            this.picklistValues1 = data.values;
        } else if (error) {
            console.error("Error retrieving Unit Type picklist values:", error);
        }
    }

    // Get Unit View field values
    @wire(getPicklistValues, {
        recordTypeId: "$objectInfo.data.defaultRecordTypeId",
        fieldApiName: UnitViewField
    })
    picklistValuesResult2({ data, error }) {
        if (data) {
            this.picklistValues2 = data.values;
        } else if (error) {
            console.error("Error retrieving Unit View picklist values:", error);
        }
    }

    // Get Furnishing Status field values
    @wire(getPicklistValues, {
        recordTypeId: "$objectInfo.data.defaultRecordTypeId",
        fieldApiName: FurnishingStatusField
    })
    picklistValuesResult3({ data, error }) {
        if (data) {
            this.picklistValues3 = data.values;
        } else if (error) {
            console.error("Error retrieving Furnishing Status picklist values:", error);
        }
    }

    // Get properties
    @wire(getproperties)
    picklistValuesResult4({ data, error }) {
        if (data) {
            this.picklistValues4 = data.map((item) => ({
                label: item.Name,
                value: item.Name
            }));

            console.log(this.picklistValues4);
        } else if (error) {
            console.error("Error retrieving properties:", error);
        }
    }

    // Events

    // Property variable onchange event
    Propertyonchange(event) {
        this.property = event.target.value;
    }

    // Type variable onchange event
    Typeonchange(event) {
        this.type = event.target.value;
    }

    // View variable onchange event
    Viewonchange(event) {
        this.view = event.target.value;
    }

    // Pricemax variable onchange event
    Pricemaxonchange(event) {
        this.pricemax = event.target.value;
    }

    // Pricemin variable onchange event
    Priceminonchange(event) {
        this.pricemin = event.target.value;
    }

    // Areamax variable onchange event
    Areamaxonchange(event) {
        this.areamax = event.target.value;
    }

    // Areamin variable onchange event
    Areaminonchange(event) {
        this.areamin = event.target.value;
    }

    // Floor variable onchange event
    Floornoonchange(event) {
        this.floor = event.target.value;
    }

    // Bedroom variable onchange event
    Bedroomsonchange(event) {
        this.bedroom = event.target.value;
    }

    // Furnished variable onchange event
    Furnishstatusonchange(event) {
        this.furnished = event.target.value;
    }

    // Name variable onchange event
    Unitnameonchange(event) {
        this.name = event.target.value;
    }

    // Custom event to pass value to parent component
    search() {
        this.dispatchEvent(
            new CustomEvent("search", {
                detail: {
                    property: this.property,
                    type: this.type,
                    view: this.view,
                    pricemax: this.pricemax,
                    pricemin: this.pricemin,
                    areamax: this.areamax,
                    areamin: this.areamin,
                    floor: this.floor,
                    bedroom: this.bedroom,
                    furnished: this.furnished,
                    name: this.name
                }
            })
        );
    }

    // Clear filter variable values
    clear() {
        this.name = "";
        this.UnitName = "";

        this.bedroom = "";
        this.NumberOfBedrooms = "";

        this.furnished = "";

        this.floor = "";
        this.FloorNumber = "";

        this.areamin = "";
        this.miniarea = "";

        this.areamax = "";
        this.maxiarea = "";

        this.pricemin = "";
        this.miniprice = "";

        this.pricemax = "";
        this.maxiprice = "";

        this.view = "";
        this.type = "";
        this.property = "";

        this.search();
    }

    // Salesforce function calls

    // Unit type values refresh
    refreshwire1() {
        return refreshApex(this.picklistValues1);
    }

    // Unit view values refresh
    refreshwire2() {
        return refreshApex(this.picklistValues2);
    }

    // Furnishing status values refresh
    refreshwire3() {
        return refreshApex(this.picklistValues3);
    }

    // Property values refresh
    refreshwire4() {
        return refreshApex(this.picklistValues4);
    }
}