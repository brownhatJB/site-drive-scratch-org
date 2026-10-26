public without sharing class createDocument implements TriggerAction.AfterInsert, TriggerAction.AfterUpdate {
    public static final String namespacePrefix = 'pflexmet';
    // AFTER INSERT
    public static void afterInsert(List<SObject> parentRecords) {
        processDocuments(parentRecords, 'INSERT');
    }

    // AFTER UPDATE
    public static void afterUpdate(List<SObject> newRecords, List<SObject> oldRecords) {
        processDocuments(newRecords, 'UPDATE');
    }

    // Main processing logic
    private static void processDocuments(List<SObject> parentRecords, String operationType) {
		System.debug('Inside createDocument.processDocument');
        if (parentRecords == null || parentRecords.isEmpty()) {
            return;
        }

        // Get parent object type dynamically
        String objectType = parentRecords[0]
            .getSObjectType()
            .getDescribe()
            .getName();
        
        String fullObjectName = objectType;

        if (String.isNotBlank(namespacePrefix) &&
            objectType.startsWith(namespacePrefix + '__')) {
            objectType = objectType.substring((namespacePrefix + '__').length());
        }
		
        System.debug('namespacePrefix' + namespacePrefix);
        System.debug('Trigger is on ' + objectType + ' (' + operationType + ')');

        // Find lookup field dynamically on Document__c
        String parentLookupField = getParentLookupField(fullObjectName);
        if (parentLookupField == null) {
            System.debug('No lookup field on Document__c for ' + objectType);
            return;
        }

        // Query Event Master
        List<Event_Master__c> eventMasters = [
            SELECT Id, Name, Object__c, Document_Master__c, Required__c,
                   Attachment_Required__c, Required_Document__c,Condition__c,Trigger_Event__c,
                   Document_Master__r.Is_Customer_Related__c,
                   Document_Master__r.Validate_expiry_date__c,Append_Field_API_Name__c,Extend_Lookup_Field_API_Name__c,
                   Document_Master__r.Document_Type__c,Document_Master__r.Digital_Sign__c
            FROM Event_Master__c
            WHERE Object__c = :objectType
            
        ];

         List<Event_Master__c> filteredEventMasters = new List<Event_Master__c>();

        for (Event_Master__c em : eventMasters) {
            if (isTriggerEventAllowed(em.Trigger_Event__c, operationType)) {
                filteredEventMasters.add(em);
            }
        }

        eventMasters = filteredEventMasters;

        if (eventMasters.isEmpty()) {
            return;
        }

        Map<Id, Event_Master__c> withConditions = new Map<Id, Event_Master__c>();
        Map<Id, Event_Master__c> withoutConditions = new Map<Id, Event_Master__c>();

        for (Event_Master__c em : eventMasters) {
            if (String.isNotBlank(em.Condition__c)) {
                withConditions.put(em.Id, em);
            } else {
                withoutConditions.put(em.Id, em);
            }
        }

        Set<Event_Master__c> eventMastersToProcess = new Set<Event_Master__c>();
        List<SObject> qualifyingParents = new List<SObject>();

        // Evaluate conditional events
        for (Event_Master__c em : withConditions.values()) {
            List<String> conditions = em.Condition__c.split(';');

            for (SObject parent : parentRecords) {
                Boolean satisfies = true;

                for (String c : conditions) {
                    List<String> parts = c.split(' = ');
                    if (parts.size() != 2) {
                        satisfies = false;
                        break;
                    }

                    Object actual = parent.get(parts[0].trim());
                    if (actual == null ||
                        String.valueOf(actual)
                            .equalsIgnoreCase(parts[1].trim()) == false) {
                        satisfies = false;
                        break;
                    }
                }

                if (satisfies) {
                    qualifyingParents.add(parent);
                    eventMastersToProcess.add(em);
                }
            }
        }

        // Non-conditional events
        for (Event_Master__c em : withoutConditions.values()) {
            eventMastersToProcess.add(em);
            qualifyingParents.addAll(parentRecords);
        }

        // Deduplication
        Map<String, Document__c> uniqueDocs = new Map<String, Document__c>();

        for (Event_Master__c em : eventMastersToProcess) {
            if (!em.Required__c || em.Document_Master__c == null) continue;

            for (SObject parent : qualifyingParents) {
                String key = parent.Id + '-' + em.Id;
                if (uniqueDocs.containsKey(key)) continue;

                Document__c doc = new Document__c();
                doc.put(parentLookupField, parent.Id);
                doc.Event_Master__c = em.Id;
                doc.Document_Master__c = em.Document_Master__c;
                doc.Name__c = em.Name;
                //append document name with related object field value
                if (String.isNotBlank(em.Append_Field_API_Name__c)) {

                        Object value = parent.get(em.Append_Field_API_Name__c);

                        if (value != null) {
                            doc.Name__c += ' - ' + String.valueOf(value);
                        }
                    }
                // extended lookup to Document if configured
                    if (String.isNotBlank(em.Extend_Lookup_Field_API_Name__c)) {

                        Object lookupValue = parent.get(em.Extend_Lookup_Field_API_Name__c);

                        if (lookupValue != null) {

                            Schema.DescribeFieldResult parentLookupDescribe =
                                parent.getSObjectType()
                                    .getDescribe()
                                    .fields.getMap()
                                    .get(em.Extend_Lookup_Field_API_Name__c)
                                    .getDescribe();

                            String targetObject =
                                parentLookupDescribe.getReferenceTo()[0].getDescribe().getName();

                            String documentLookupField = getParentLookupField(targetObject);

                            if (documentLookupField != null) {
                                doc.put(documentLookupField, lookupValue);
                            }
                        }
                    }
                doc.Status__c = 'Document Not Uploaded';
                doc.Is_Customer_Related__c =
                    em.Document_Master__r.Is_Customer_Related__c;
                doc.Attachment_Required__c =
                    em.Attachment_Required__c;
                doc.Expiry_Date_Required__c =
                    em.Document_Master__r.Validate_expiry_date__c;
                doc.Required_Document__c =
                    em.Required_Document__c;
                doc.Document_Type__c = em.Document_Master__r.Document_Type__c;
                doc.Digital_Sign__c = em.Document_Master__r.Digital_Sign__c;

                uniqueDocs.put(key, doc);
            }
        }

        if (!uniqueDocs.isEmpty()) {
            insert uniqueDocs.values();
        }
    }

    // Dynamically find parent lookup field on Document__c
    private static String getParentLookupField(String parentObjectApiName) {

        Map<String, Schema.SObjectField> fields =
            Document__c.SObjectType.getDescribe().fields.getMap();

        for (String fieldName : fields.keySet()) {
            Schema.DescribeFieldResult dfr =
                fields.get(fieldName).getDescribe();

            if (dfr.getType() == Schema.DisplayType.Reference) {
                for (Schema.SObjectType ref : dfr.getReferenceTo()) {
                    if (ref != null &&
                        ref.getDescribe().getName() == parentObjectApiName) {
                        return fieldName;
                    }
                }
            }
        }
        return null;
    }

    private static Boolean isTriggerEventAllowed(
    String configuredEvent,
    String currentOperation
    ) {

        if (String.isBlank(configuredEvent)) {
            return false;
        }

        configuredEvent = configuredEvent.toLowerCase();
        currentOperation = currentOperation.toLowerCase();

        return configuredEvent.contains(currentOperation);
    }
}