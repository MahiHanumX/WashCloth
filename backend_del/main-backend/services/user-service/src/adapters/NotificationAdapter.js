// Target Interface
class INotificationProvider {
    async send(to, message) { throw new Error('Method not implemented'); }
}

// Adaptee: Console
class ConsoleProvider {
    logMessage(target, msg) {
        console.log(`[Console] To: ${target}, Msg: ${msg}`);
        return true;
    }
}

// Adaptee: Email Service (Mock)
class EmailService {
    sendEmail(email, content) {
        console.log(`[EmailService] Sending to ${email}: ${content}`);
        return 'sent_id_123';
    }
}

// Adapters
class ConsoleAdapter extends INotificationProvider {
    constructor() {
        super();
        this.provider = new ConsoleProvider();
    }

    async send(to, message) {
        return this.provider.logMessage(to, message);
    }
}

class EmailProviderAdapter extends INotificationProvider {
    constructor() {
        super();
        this.provider = new EmailService();
    }

    async send(to, message) {
        // Adapt the interface
        return this.provider.sendEmail(to, message);
    }
}

module.exports = { ConsoleAdapter, EmailProviderAdapter };
