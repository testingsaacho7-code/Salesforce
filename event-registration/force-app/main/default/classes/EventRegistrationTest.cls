@isTest
public class EventRegistrationTest {

    @testSetup
    static void setupData() {

        Event__c eventRec = new Event__c(
            Name = 'Test Event',
            Event_Date__c = Date.today(),
            Total_Seats__c = 100,
            Available_Seats__c = 100,
            Event_Status__c = 'Planned'
        );
        insert eventRec;

        Session__c sessionRec = new Session__c(
            Name = 'Test Session',
            Event__c = eventRec.Id,
            Capacity__c = 2,
            Number_of_Attendees__c = 0,
            Status__c = 'Registered',
            Email__c = 'session@test.com'
        );
        insert sessionRec;
    }

    @isTest
    static void testSuccessfulRegistration() {

        Event__c eventRec = [SELECT Id FROM Event__c LIMIT 1];
        Session__c sessionRec = [SELECT Id FROM Session__c LIMIT 1];

        Test.startTest();

        String result = EventRegistrationController.registerAttendee(
            'John Doe',
            'john@test.com',
            eventRec.Id,
            sessionRec.Id
        );

        Test.stopTest();

        System.assertEquals('SUCCESS', result);

        List<Attendee__c> attendees = [
            SELECT Id FROM Attendee__c
            WHERE Attendee_Email__c = 'john@test.com'
        ];
        System.assertEquals(1, attendees.size());
    }

  @isTest
static void testSessionFullError() {

    Event__c eventRec = [SELECT Id FROM Event__c LIMIT 1];
    Session__c sessionRec = [SELECT Id FROM Session__c LIMIT 1];

    // Fill session using controller (capacity = 2)
    EventRegistrationController.registerAttendee(
        'User 1',
        'u1@test.com',
        eventRec.Id,
        sessionRec.Id
    );

    EventRegistrationController.registerAttendee(
        'User 2',
        'u2@test.com',
        eventRec.Id,
        sessionRec.Id
    );

    Test.startTest();

    String result = EventRegistrationController.registerAttendee(
        'User 3',
        'u3@test.com',
        eventRec.Id,
        sessionRec.Id
    );

    Test.stopTest();

    System.assertEquals('Session is full', result);
}
}