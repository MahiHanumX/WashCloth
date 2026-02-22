const UserRepository = require('../../repositories/UserRepositoryProxy');
const OTP = require('../../models/OTP');

// Interface for Login Strategies
class LoginStrategy {
    async authenticate(credentials) {
        throw new Error('authenticate() must be implemented');
    }
}

class EmailPasswordStrategy extends LoginStrategy {
    async authenticate({ email, password }) {
        const user = await UserRepository.findByEmail(email);

        if (!user || !(await user.comparePassword(password))) {
            throw new Error('Invalid email or password');
        }

        if (!user.isActive) throw new Error('Account is not active');
        return user;
    }
}

class OTPStrategy extends LoginStrategy {
    async authenticate({ phone, code, userData }) {
        const otpRecord = await OTP.findOne({ phone, code, isUsed: false });

        if (!otpRecord) throw new Error('Invalid or expired OTP');
        if (otpRecord.expiresAt < new Date()) throw new Error('OTP has expired');

        otpRecord.isUsed = true;
        await otpRecord.save();

        let user = await UserRepository.findByPhone(phone);

        if (!user) {
            const registrationData = userData || {};

            user = await UserRepository.create({
                ...registrationData,
                phone,
                isPhoneVerified: true,
                isActive: true
            });
        } else {
            // Side effect: Verifying OTP verifies the phone
            if (!user.isPhoneVerified) {
                user = await UserRepository.update(user._id || user.id, {
                    isPhoneVerified: true,
                    isActive: true
                });
            }
        }

        return user;
    }
}

class AuthStrategyContext {
    constructor() {
        this.strategies = {
            'PASSWORD': new EmailPasswordStrategy(),
            'OTP': new OTPStrategy()
        };
    }

    getStrategy(type) {
        const strategy = this.strategies[type];
        if (!strategy) throw new Error(`Login strategy ${type} not found`);
        return strategy;
    }
}

module.exports = { AuthStrategyContext, EmailPasswordStrategy, OTPStrategy };
