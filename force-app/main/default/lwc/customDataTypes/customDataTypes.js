/**
 * @module             : Real_Estate_Module
 * @description        : For creating custom data type to display image inside table
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : Search Page (Custom Datatype Component)
 * @last modified on   : 05-30-2024
 * @last modified by   : Nisha Tony
 **/
import LightningDatatable from "lightning/datatable";
//import HTML file to LWC
import customPicture from "./customPicture.html";

export default class CustomDataTypes extends LightningDatatable {
  static customTypes = {
    customPictureType: {
      template: customPicture,
      standardCellLayout: true,
      typeAttributes: ["pictureUrl"]
    }
  };
}