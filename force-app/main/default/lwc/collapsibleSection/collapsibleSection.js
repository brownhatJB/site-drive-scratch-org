/**
 * @module             : Real_Estate_Module
 * @description        : LWC component which functions as an collapsible section
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Search Page(Collapsible Section)
 * @last modified on   : 05-30-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, api, track } from "lwc";

export default class CollapsibleSection extends LightningElement {
  //Variables
  @api iconName;
  @track contentVisible = false;

  //Events
  //to open and close collapsible section
  toggleSection() {
    this.contentVisible = !this.contentVisible;
  }

  //getter methods
  //o get value for collapsible section visibility
  get contentClass() {
    return this.contentVisible ? "content-visible" : "content-hidden";
  }
}