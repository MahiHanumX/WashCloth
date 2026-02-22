const jwt = require('jsonwebtoken');
const UserRepository = require('../repositories/UserRepositoryProxy');
const OTP = require('../models/OTP');
const logger = require('../utils/logger');

class AuthService {
    static JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key';
    static JWT_EXPIRY = '15m';
    static REFRESH_TOKEN_EXPIRY = '7d';

    static async register(data) {
        const { RequiredFieldsHandler, EmailFormatHandler, PasswordStrengthHandler } = require('../utils/ValidationChain');
        const validator = new RequiredFieldsHandler();
        validator.setNext(new EmailFormatHandler()).setNext(new PasswordStrengthHandler());

        await validator.handle(data);

        const existing = await UserRepository.findByEmail(data.email);
        if (existing) throw new Error('Email already registered');

        const Outbox = require('../models/Outbox');
        const mongoose = require('mongoose');

        try {
            // Simplified version without transactions for standalone MongoDB compatibility
            const user = await UserRepository.create({
                ...data,
                isActive: true,
                emailVerificationToken: 'mock-token-' + Math.random().toString(36).substr(2),
                emailVerificationExpires: new Date(Date.now() + 24 * 60 * 60 * 1000)
            });

            await Outbox.create({
                aggregateType: 'USER',
                aggregateId: user._id.toString(),
                type: 'USER_REGISTERED',
                payload: { email: user.email, firstName: user.firstName }
            });

            logger.info(`User registered successfully: ${user.email} (No transaction)`);

            // Abstract Factory: Send all configured notifications for registration
            const { NotificationFactory } = require('../utils/NotificationFactory');
            const factory = new NotificationFactory();
            const channels = [factory.createEmail(), factory.createPush()];
            channels.forEach(ch => ch.send(user, 'Welcome! Your account is ready.'));

            // Observer Pattern: Notify internal listeners (Analytics, Rewards, etc.)
            const eventEmitter = require('../utils/EventEmitter');
            eventEmitter.emit('USER_REGISTERED', { userId: user._id, email: user.email });

            const accessToken = this.generateAccessToken(user._id);
            const refreshToken = this.generateRefreshToken(user._id);

            return {
                success: true,
                message: 'Registration successful',
                customer: user,
                accessToken,
                refreshToken,
                expiresIn: 900
            };
        } catch (error) {
            logger.error(`Registration failed for ${data.email}: ${error.message}`);
            throw error;
        }
    }

    static async login(email, password) {
        const user = await UserRepository.findByEmail(email);

        if (!user || !(await user.comparePassword(password))) {
            throw new Error('Invalid email or password');
        }

        if (!user.isActive) throw new Error('Account is not active');

        const updates = {
            'metadata.loginCount': user.metadata.loginCount + 1,
            'metadata.lastLogin': new Date(),
            'lastLoginAt': new Date()
        };

        const updatedUser = await UserRepository.update(user._id, updates);

        const accessToken = this.generateAccessToken(updatedUser._id);
        const refreshToken = this.generateRefreshToken(updatedUser._id);

        return {
            success: true,
            message: 'Login successful',
            customer: updatedUser,
            accessToken,
            refreshToken,
            expiresIn: 900
        };
    }
    static generateAccessToken(userId) {
        return jwt.sign({ customerId: userId }, this.JWT_SECRET, { expiresIn: this.JWT_EXPIRY });
    }
    static generateRefreshToken(userId) {
        return jwt.sign({ customerId: userId }, this.JWT_SECRET, { expiresIn: this.REFRESH_TOKEN_EXPIRY });
    }
    static async refreshToken(token) {
        try {
            const decoded = jwt.verify(token, this.JWT_SECRET);
            const user = await UserRepository.findById(decoded.customerId);
            if (!user) throw new Error('User not found');

            const accessToken = this.generateAccessToken(user._id);
            const newRefreshToken = this.generateRefreshToken(user._id);

            return {
                success: true,
                accessToken,
                refreshToken: newRefreshToken,
                customer: user,
                expiresIn: 900
            };
        } catch (error) {
            throw new Error('Invalid refresh token');
        }
    }
    // Helper for Facade
    static async generateTokensForUser(user) {
        const accessToken = this.generateAccessToken(user._id);
        const refreshToken = this.generateRefreshToken(user._id);
        return {
            success: true,
            message: 'Authentication successful',
            customer: user,
            accessToken,
            refreshToken,
            expiresIn: 900
        };
    }
    static async sendOTP(phone) {
        // Generate 6 digit code
        const code = Math.floor(100000 + Math.random() * 900000).toString();
        const expiresAt = new Date(Date.now() + 5 * 60 * 1000); // 5 minutes

        await OTP.create({ phone, code, expiresAt });

        // Notification: Send SMS
        const { NotificationFactory } = require('../utils/NotificationFactory');
        const factory = new NotificationFactory();
        const sms = factory.createSMS();

        // Mock user object for notification
        sms.send({ phone }, `Your OTP is: ${code}. Valid for 5 minutes.`);

        return {
            success: true,
            message: 'OTP sent successfully',
            code: code
        };
    }

    static async verifyOTP(phone, code, userData) {
        const otpRecord = await OTP.findOne({ phone, code, isUsed: false });

        if (!otpRecord) {
            throw new Error('Invalid or expired OTP');
        }

        if (otpRecord.expiresAt < new Date()) {
            throw new Error('OTP has expired');
        }

        otpRecord.isUsed = true;
        await otpRecord.save();

        let user = await UserRepository.findByPhone(phone);

        if (!user) {
            const registrationData = userData || {};

            // Validate data if needed - for now simple create
            user = await UserRepository.create({
                ...registrationData,
                phone,
                isPhoneVerified: true,
                isActive: true
            });

            logger.info(`New user registered via OTP: ${phone}`);
        } else {
            // Existing User - Verify Phone
            user = await UserRepository.update(user._id || user.id, {
                isPhoneVerified: true,
                isActive: true
            });
        }

        const accessToken = this.generateAccessToken(user._id || user.id);
        const refreshToken = this.generateRefreshToken(user._id || user.id);

        return {
            success: true,
            message: 'OTP verified successfully',
            customer: user,
            accessToken,
            refreshToken,
            expiresIn: 900
        };
    }

    static async resolveAuthToken(reference) {
        const { accessToken } = reference;
        if (!accessToken) return null;
        try {
            const decoded = jwt.verify(accessToken, this.JWT_SECRET);
            if (decoded.customerId) {
                const user = await UserRepository.findById(decoded.customerId);
                return { customer: user };
            }
        } catch (e) {
            return null;
        }
        return null;
    }
}

module.exports = AuthService;
