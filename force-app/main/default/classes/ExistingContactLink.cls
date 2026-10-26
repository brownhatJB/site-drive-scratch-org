/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
**/
public with sharing class ExistingContactLink implements TriggerAction.BeforeInsert{
    public static void beforeInsert(List<Lead> newLeads) {
        // Set to store emails and mobile numbers for matching contacts
        Set<String> leadEmails = new Set<String>();
        Set<String> leadMobiles = new Set<String>();
        
        // Collect email addresses and mobile numbers from leads
        for (Lead ld : newLeads) {
            if (ld.Email != null) {
                leadEmails.add(ld.Email);
            }
            if (ld.MobilePhone != null) {
                leadMobiles.add(ld.MobilePhone);
            }
        }
        
        // If no emails or mobile numbers are available, skip the logic
        if (leadEmails.isEmpty() && leadMobiles.isEmpty()) {
            return;
        }
        
        // Query contacts with matching emails or mobile numbers
        Map<String, Contact> emailToContactMap = new Map<String, Contact>();
        Map<String, Contact> mobileToContactMap = new Map<String, Contact>();
        
        List<Contact> matchingContacts = [
            SELECT Id, Email, MobilePhone
            FROM Contact
            WHERE Email IN :leadEmails OR MobilePhone IN :leadMobiles
        ];
        
        // Populate the email and mobile maps for quick lookup
        for (Contact ct : matchingContacts) {
            if (ct.Email != null) {
                emailToContactMap.put(ct.Email, ct);
            }
            if (ct.MobilePhone != null) {
                mobileToContactMap.put(ct.MobilePhone, ct);
            }
        }
        
        // Iterate through the leads and link to contacts where applicable
        for (Lead lead : newLeads) {
            if (lead.Email != null && emailToContactMap.containsKey(lead.Email)) {
                // Link the contact to the lead's Parent_Contact__c field based on email match
                lead.Parent_Contact__c = emailToContactMap.get(lead.Email).Id;
                System.debug('Linked Lead ' + lead.Id + ' to Contact ' + lead.Parent_Contact__c + ' by Email');
            } else if (lead.MobilePhone != null && mobileToContactMap.containsKey(lead.MobilePhone)) {
                // Link the contact to the lead's Parent_Contact__c field based on mobile match
                lead.Parent_Contact__c = mobileToContactMap.get(lead.MobilePhone).Id;
                System.debug('Linked Lead ' + lead.Id + ' to Contact ' + lead.Parent_Contact__c + ' by Mobile');
            }
        }
    }
}