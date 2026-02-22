class PipelineStep {
    setNext(step) {
        this.nextStep = step;
        return step;
    }

    async execute(context) {
        if (this.nextStep) {
            return await this.nextStep.execute(context);
        }
    }
}

class AuthHeaderStep extends PipelineStep {
    async execute(context) {
        // Example: Check if Authorization header exists if config requires it
        // For now, simple pass-through log
        // console.log('Pipeline: Checking Auth Header');
        return super.execute(context);
    }
}

class RateLimitStep extends PipelineStep {
    async execute(context) {
        // Placeholder for fine-grained link rate limiting
        // console.log('Pipeline: Checking Rate Limit');
        return super.execute(context);
    }
}

class RequestPipeline {
    constructor() {
        this.head = new AuthHeaderStep();
        this.head.setNext(new RateLimitStep());
    }

    async run(context) {
        return await this.head.execute(context);
    }
}

module.exports = RequestPipeline;
