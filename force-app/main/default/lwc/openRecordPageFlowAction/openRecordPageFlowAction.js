/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used for redirection in flow
 * @namespace          :
 * @author             : Bilu Babu
 * @group              : Flow component
 * @last modified on   : 05-30-2024
 * @last modified by   : SREERAM.R
 **/
import { api, LightningElement } from "lwc";
/**
 * Component to forward to a record page from flow.
 * @alias OpenRecordPageFlowAction
 * @extends LightningElement
 * @hideconstructor
 *
 * @example
 * <c-open-record-page-flow-action record-id={recordId} target="_blank"></c-open-record-page-flow-action>
 */

export default class OpenRecordPageFlowAction extends LightningElement {
  /**
   * Record Id of the record page to which the action should forward.
   * @type {string}
   * @default ''
   */
  @api recordId;

  /**
   * Open the page in the same '_self' or in a new tab '_blank '.
   * @type {string}
   * @default ''
   */
  @api target = "_blank";
  /**
   *  Method to open a new browser window or tab with a complete URL formed using window.location.origin and the this.recordId variable.
   * The target of the new window or tab is determined by the this.target variable.
   */

  connectedCallback() {
    const completeURL = `${window.location.origin}/${this.recordId}`;
    window.open(completeURL, this.target);
  }
}