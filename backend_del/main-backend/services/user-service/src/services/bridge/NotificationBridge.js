// Implementor Interface
class MessageSender {
    async sendMessage(to, subject, body) { throw new Error('Not implemented'); }
}

// Concrete Implementors
class EmailSender extends MessageSender {
    async sendMessage(to, subject, body) {
        console.log(`[Bridge-Email] Sending '${subject}' to ${to}`);
    }
}

class SMSSender extends MessageSender {
    async sendMessage(to, subject, body) {
        console.log(`[Bridge-SMS] Sending SMS to ${to}: ${subject} - ${body}`);
    }
}

// Abstraction
class Notification {
    constructor(sender) {
        this.sender = sender;
    }

    async send(to, message) { throw new Error('Not implemented'); }
}

// Refined Abstractions
class UrgentNotification extends Notification {
    async send(to, message) {
        console.log('!!! URGENT !!!');
        await this.sender.sendMessage(to, 'URGENT ALERT', message);
    }
}

class PromotionalNotification extends Notification {
    async send(to, message) {
        await this.sender.sendMessage(to, 'Special Offer', message);
    }
}

module.exports = { EmailSender, SMSSender, UrgentNotification, PromotionalNotification };
