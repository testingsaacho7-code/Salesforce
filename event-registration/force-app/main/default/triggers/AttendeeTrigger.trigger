trigger AttendeeTrigger on Attendee__c (after insert) {
    AttendeeHandler.updateSessionCounts(Trigger.new);
}