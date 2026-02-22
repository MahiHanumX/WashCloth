/**
 * Abstract Factory Pattern: Creates families of related notification objects.
 */

class Notification {
    send(user, message) { throw new Error('Not implemented'); }
}

class EmailNotification extends Notification {
    send(user, message) { console.log(`Sending Email to ${user.email}: ${message}`); }
}

class SMSNotification extends Notification {
    send(user, message) { console.log(`Sending SMS to ${user.phone}: ${message}`); }
}

class PushNotification extends Notification {
    send(user, message) { console.log(`Sending Push to device ${user.deviceId}: ${message}`); }
}

class NotificationFactory {
    createEmail() { return new EmailNotification(); }
    createSMS() { return new SMSNotification(); }
    createPush() { return new PushNotification(); }
}

// Concrete Factory for high-priority alerts
class AlertNotificationFactory extends NotificationFactory {
    createEmail() { /* return special urgent email */ return new EmailNotification(); }
}

module.exports = { NotificationFactory, AlertNotificationFactory };
