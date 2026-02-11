import { LightningElement, track, wire } from 'lwc';
import getEvents from '@salesforce/apex/EventRegistrationController.getEvents';
import getSessions from '@salesforce/apex/EventRegistrationController.getSessions';
import registerAttendee from '@salesforce/apex/EventRegistrationController.registerAttendee';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EventRegistration extends LightningElement {

    @track attendeeName = '';
    @track attendeeEmail = '';
    @track eventId = '';
    @track sessionId = '';

    @track eventOptions = [];
    @track sessionOptions = [];

    // Load Events
    @wire(getEvents)
    wiredEvents({ error, data }) {
        if (data) {
            this.eventOptions = data.map(event => ({
                label: event.Name,
                value: event.Id
            }));
        }
    }

    // Load Sessions based on selected Event
    @wire(getSessions, { eventId: '$eventId' })
    wiredSessions({ error, data }) {
        if (data) {
            this.sessionOptions = data.map(session => ({
                label: session.Name,
                value: session.Id
            }));
        }
    }

    handleNameChange(event) {
        this.attendeeName = event.target.value;
    }

    handleEmailChange(event) {
        this.attendeeEmail = event.target.value;
    }

    handleEventChange(event) {
        this.eventId = event.detail.value;
        this.sessionId = '';
    }

    handleSessionChange(event) {
        this.sessionId = event.detail.value;
    }

    handleRegister() {

        if (!this.attendeeName || !this.attendeeEmail || !this.eventId || !this.sessionId) {
            this.showToast('Error', 'Please fill all fields', 'error');
            return;
        }

        registerAttendee({
                attendeeName: this.attendeeName,
                attendeeEmail: this.attendeeEmail,
                eventId: this.eventId,
                sessionId: this.sessionId
            })
            .then(result => {
                if (result === 'SUCCESS') {
                    this.showToast('Success', 'Registration Successful!', 'success');
                    this.resetForm();
                } else {
                    this.showToast('Error', result, 'error');
                }
            })
            .catch(error => {
                this.showToast('Error', 'Something went wrong', 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    resetForm() {
        this.attendeeName = '';
        this.attendeeEmail = '';
        this.eventId = '';
        this.sessionId = '';
    }
}