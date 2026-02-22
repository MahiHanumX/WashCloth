const EventEmitter = require('events');
const logger = require('../../utils/logger');

// Mediator using Event Bus style
class UserLifecycleMediator extends EventEmitter {
    constructor() {
        super();
        this.services = {};
    }

    registerService(name, service) {
        this.services[name] = service;
        logger.info(`Mediator: Registered ${name}`);
    }

    notify(event, data) {
        logger.info(`Mediator: Received event ${event}`);
        this.emit(event, data);
    }
}

const mediator = new UserLifecycleMediator();

// Setup subscribers (in a real app, services would subscribe themselves)
mediator.on('USER_CREATED', async (user) => {
    // Notify Notification Service
    logger.info(`Mediator: Routing USER_CREATED to NotificationService for ${user.email}`);
    // this.services['NotificationService'].sendWelcomeEmail(user);

    // Notify Analytics
    logger.info(`Mediator: Routing USER_CREATED to Analytics to track signup`);
});

mediator.on('USER_OAUTH_LINKED', (data) => {
    logger.info(`Mediator: User linked OAuth provider ${data.provider}`);
});

module.exports = mediator;
