/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Jouhar C
 * @email             : jouhar@metadatacorp.com
 * @last modified on  : 17-07-2026
 * @last modified by  : Jouhar C
**/

public with sharing class PaymentPlanTemplateCloneController {

    public class CloneRequest {

        @AuraEnabled
        public ParentWrapper parent;

        @AuraEnabled
        public List<TemplateItemWrapper> templateItems;

    }

    public class ParentWrapper {

        @AuraEnabled
        public Id id;

        @AuraEnabled
        public String name;

        @AuraEnabled
        public Id projectId;

        @AuraEnabled
        public Id propertyId;

        @AuraEnabled
        public Date validFrom;

        @AuraEnabled
        public Date validTo;

        @AuraEnabled
        public String templateType;

        @AuraEnabled
        public String status;

        @AuraEnabled
        public Boolean allDistributed;

        @AuraEnabled
        public List<TemplateItemWrapper> templateItems = new List<TemplateItemWrapper>();

    }

    public class TemplateItemWrapper {

        @AuraEnabled
        public Id id;

        @AuraEnabled
        public String itemId;

        @AuraEnabled
        public String itemName;

        @AuraEnabled
        public String type;

        @AuraEnabled
        public Id paymentItemMasterId;

        @AuraEnabled
        public String paymentItemMasterName;

        @AuraEnabled
        public Integer order;

        @AuraEnabled
        public Decimal percentage;

        @AuraEnabled
        public String paymentBasedOn;

        @AuraEnabled
        public Integer days;

        @AuraEnabled
        public Date tentativeDueDate;

        @AuraEnabled
        public Id milestoneId;

    }

    @AuraEnabled(cacheable=true)
    public static ParentWrapper getTemplate(Id templateId) {

        Payment_Plan_template__c planTemplate = [
            SELECT
                Id,
                Name,
                Project__c,
                Properties__c,
                Valid_From__c,
                Valid_to__c,
                Template_Type__c,
                Status__c,
                All_Receivable_Items_Distributed__c,	
                (
                    SELECT
                        Id,
                        Item_Name__r.Name,
                        Type__c,
                        Payment_Item_Master__r.Name,
                        Order__c,
                        Percentage__c,
                        Payment_Based_On__c,
                        Tentative_Due_Date__c,
                        Milestone__c,
                        Days__c
                    FROM Template_Items1__r
                    ORDER BY Order__c
                )
            FROM Payment_Plan_template__c
            WHERE Id = :templateId
            LIMIT 1
        ];

        ParentWrapper template = new ParentWrapper();

        template.id = planTemplate.Id;
        template.name = planTemplate.Name;
        template.projectId = planTemplate.Project__c;
        template.propertyId = planTemplate.Properties__c;
        template.validFrom = planTemplate.Valid_From__c;
        template.validTo = planTemplate.Valid_to__c;
        template.templateType = planTemplate.Template_Type__c;
        template.status = planTemplate.Status__c;
        template.allDistributed = planTemplate.All_Receivable_Items_Distributed__c;

        for (Template_Item__c item : planTemplate.Template_Items1__r) {

            TemplateItemWrapper wrapper = new TemplateItemWrapper();

            wrapper.id = item.Id;
            wrapper.itemName = item.Item_Name__r.Name;
            wrapper.itemId = item.Item_Name__c;
            wrapper.type = item.Type__c;
            wrapper.paymentItemMasterName = item.Payment_Item_Master__r.Name;
            wrapper.paymentItemMasterId = item.Payment_Item_Master__c;
            wrapper.order = Integer.valueOf(item.Order__c);
            wrapper.percentage = item.Percentage__c;
            wrapper.paymentBasedOn = item.Payment_Based_On__c;
            wrapper.days = Integer.valueOf(item.Days__c);
            wrapper.tentativeDueDate = item.Tentative_Due_Date__c;
            wrapper.milestoneId = item.Milestone__c;

            template.templateItems.add(wrapper);
        }

        return template;
    }

    @AuraEnabled
    public static Id cloneTemplate(String requestJson) {

        CloneRequest request =
            (CloneRequest) JSON.deserialize(requestJson, CloneRequest.class);

        if (request == null || request.parent == null) {
            throw new AuraHandledException('Invalid clone request.');
        }

        Savepoint sp = Database.setSavepoint();

        try {

            Payment_Plan_template__c newTemplate = new Payment_Plan_template__c();

            newTemplate.Name = request.parent.name;
            newTemplate.Project__c = request.parent.projectId;
            newTemplate.Properties__c = request.parent.propertyId;
            newTemplate.Valid_From__c = request.parent.validFrom;
            newTemplate.Valid_to__c = request.parent.validTo;
            newTemplate.Template_Type__c = request.parent.templateType;
            newTemplate.Status__c = 'Inactive';
            newTemplate.All_Receivable_Items_Distributed__c = request.parent.allDistributed;

            insert newTemplate;

            List<Template_Item__c> templateItemsToInsert = new List<Template_Item__c>();

            if (request.templateItems != null) {

                for (TemplateItemWrapper item : request.templateItems) {

                    Template_Item__c newItem = new Template_Item__c();

                    newItem.Payment_Plan_Template__c = newTemplate.Id;
                    newItem.Item_Name__c = item.itemId;
                    newItem.Type__c = item.type;
                    newItem.Payment_Item_Master__c = item.paymentItemMasterId;
                    newItem.Order__c = item.order;
                    newItem.Percentage__c = item.percentage;
                    newItem.Payment_Based_On__c = item.paymentBasedOn;
                    newItem.Days__c = item.days;
                    newItem.Tentative_Due_Date__c = item.tentativeDueDate;
                    newItem.Milestone__c = item.milestoneId;

                    templateItemsToInsert.add(newItem);
                }
            }

            if (!templateItemsToInsert.isEmpty()) {
                insert templateItemsToInsert;
            }

            return newTemplate.Id;

        } catch (Exception ex) {

            Database.rollback(sp);

            throw new AuraHandledException(ex.getMessage());

        }
    }
}