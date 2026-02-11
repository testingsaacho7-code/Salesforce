public with sharing class EventRegistrationController {

    @AuraEnabled(cacheable=true)
    public static List<Event__c> getEvents() {
        return [
            SELECT Id, Name
            FROM Event__c
            ORDER BY Name
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Session__c> getSessions(Id eventId) {

        if (eventId == null) {
            return new List<Session__c>();
        }

        return [
            SELECT Id, Name, Capacity__c, Number_of_Attendees__c
            FROM Session__c
            WHERE Event__c = :eventId
            ORDER BY Name
        ];
    }

    @AuraEnabled
    public static String registerAttendee(
        String attendeeName,
        String attendeeEmail,
        Id eventId,
        Id sessionId
    ) {

        try {

            Session__c sessionRecord = [
                SELECT Id, Capacity__c, Number_of_Attendees__c
                FROM Session__c
                WHERE Id = :sessionId
                LIMIT 1
            ];

            Decimal currentCount = sessionRecord.Number_of_Attendees__c == null
                ? 0
                : sessionRecord.Number_of_Attendees__c;

            if (currentCount >= sessionRecord.Capacity__c) {
                return 'Session is full';
            }

            Attendee__c newAttendee = new Attendee__c(
                Name = attendeeName,
                Attendee_Email__c = attendeeEmail,
                Event__c = eventId,
                Session__c = sessionId
            );

            insert newAttendee;

            return 'SUCCESS';

        } catch (Exception e) {
            return e.getMessage();
        }
    }
}