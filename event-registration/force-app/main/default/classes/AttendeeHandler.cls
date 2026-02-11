public with sharing class AttendeeHandler {

    public static void updateSessionCounts(List<Attendee__c> newAttendees) {

        Set<Id> sessionIds = new Set<Id>();

        for (Attendee__c att : newAttendees) {
            if (att.Session__c != null) {
                sessionIds.add(att.Session__c);
            }
        }

        List<Session__c> sessions = [
            SELECT Id, Capacity__c, Number_of_Attendees__c
            FROM Session__c
            WHERE Id IN :sessionIds
        ];

        for (Session__c session : sessions) {

            Decimal currentCount = session.Number_of_Attendees__c == null 
                ? 0 
                : session.Number_of_Attendees__c;

            session.Number_of_Attendees__c = currentCount + 1;

            // Optional: If you have Status__c picklist including "Full"
            if (session.Number_of_Attendees__c >= session.Capacity__c) {
                session.Status__c = 'Full';
            }
        }

        update sessions;
    }
}