class EmailAdapter {
    async sendEmail(to, subject, body) {
        throw new Error('Method not implemented');
    }
}

class ConsoleEmailAdapter extends EmailAdapter {
    async sendEmail(to, subject, body) {
        console.log(`[EMAIL ADAPTER] Sending email to ${to}`);
        console.log(`Subject: ${subject}`);
        console.log(`Body: ${body}`);
        return true;
    }
}

class MailgunEmailAdapter extends EmailAdapter {
    async sendEmail(to, subject, body) {
        // Implementation for Mailgun
        console.log('[MAILGUN] Mock implementation');
        return true;
    }
}

// Factory to get the configured adapter
function getEmailAdapter() {
    const provider = process.env.EMAIL_PROVIDER || 'console';
    switch (provider) {
        case 'mailgun': return new MailgunEmailAdapter();
        default: return new ConsoleEmailAdapter();
    }
}

module.exports = getEmailAdapter();
