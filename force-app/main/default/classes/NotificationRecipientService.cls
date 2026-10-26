public with sharing class NotificationRecipientService {
    public static Map<Id,User> loadUsers(
        List<SObject> records,
        List<Notification_Channel__c> channels
    ) {

        Set<Id> userIds = new Set<Id>();

        for(Notification_Channel__c channel : channels){

            if(channel.Recepient_Type__c == 'Record Owner'){

                for(SObject record : records){

                    Id ownerId = (Id)record.get('OwnerId');

                    if(ownerId != null &&
                       ownerId.getSObjectType() == User.SObjectType){

                        userIds.add(ownerId);
                    }
                }
            }

        }

        if(userIds.isEmpty()){
            return new Map<Id,User>();
        }

        return new Map<Id,User>([
            SELECT Id,
                   Name,
                   Email
            FROM User
            WHERE Id IN :userIds
        ]);
    }

    /*
     * Returns recipients for a single record.
     */
    public static List<String> resolveRecipients(
        SObject record,
        Notification_Channel__c channel,
        Map<Id,User> users
    ) {

        List<String> recipients =
            new List<String>();

        switch on channel.Recepient_Type__c{

           when 'Record Owner'{

            Id ownerId = (Id)record.get('OwnerId');

            if(users.containsKey(ownerId)){

                if(channel.Channel__c == 'Salesforce Notification'){

                    recipients.add(String.valueOf(ownerId));

                }
                else if(String.isNotBlank(users.get(ownerId).Email)){

                    recipients.add(users.get(ownerId).Email);
                }
            }
        }

          

            when 'Email Field'{

                String email =
                    (String)record.get(channel.Recipient_Field__c);

                if(String.isNotBlank(email)){
                    recipients.add(email);
                }
            }

            when 'Static Email'{

                if(String.isNotBlank(channel.Static_Email__c)){
                    recipients.add(channel.Static_Email__c);
                }
            }

            when 'Group' {
            String groupDeveloperName = channel.Public_Group_API_Name__c;

            Set<Id> userIds = new Set<Id>();

            for (GroupMember gm : [
                SELECT UserOrGroupId
                FROM GroupMember
                WHERE Group.DeveloperName = :groupDeveloperName
            ]) {
                if (gm.UserOrGroupId.getSObjectType() == User.SObjectType) {
                    userIds.add((Id)gm.UserOrGroupId);
                }
            }

            for (User u : [
                SELECT Email
                FROM User
                WHERE Id IN :userIds
                AND IsActive = true
            ]) {
                if (String.isNotBlank(u.Email)) {
                    recipients.add(u.Email);
                }
            }
        }

            when else{
                // Unsupported recipient type
            }
        }

        return recipients;
    }

    

}