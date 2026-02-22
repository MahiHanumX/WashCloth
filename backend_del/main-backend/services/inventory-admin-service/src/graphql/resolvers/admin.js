const Admin = require('../../models/Admin');
const AdminOTP = require('../../models/OTP');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { GraphQLError } = require('graphql');

const generateToken = (admin) => {
    return jwt.sign(
        {
            id: admin.id,
            role: admin.role,
            permissions: admin.permissions
        },
        process.env.JWT_SECRET,
        { expiresIn: '1d' }
    );
};

const generateRefreshToken = (admin) => {
    return jwt.sign(
        { id: admin.id },
        process.env.JWT_SECRET,
        { expiresIn: '7d' }
    );
};

const adminResolvers = {
    AdminAuthResult: {
        __resolveReference: async (reference) => {
            const { accessToken } = reference;
            if (!accessToken) return null;
            try {
                const decoded = jwt.verify(accessToken, process.env.JWT_SECRET);
                if (decoded.id && decoded.role) {
                    const admin = await Admin.findById(decoded.id);
                    if (admin) return { admin };
                }
            } catch (e) {
                return null;
            }
            return null;
        }
    },
    Query: {
        adminMe: async (_, __, { user }) => {
            if (!user) return null;
            return await Admin.findById(user.id);
        },
        getAdmin: async (_, { id }, { user }) => {
            if (!user || user.role !== 'SUPER_ADMIN') {
                throw new GraphQLError('Not authorized', {
                    extensions: { code: 'FORBIDDEN' },
                });
            }
            return await Admin.findById(id);
        },
        getAllAdmins: async (_, { role }, { user }) => {
            if (!user || user.role !== 'SUPER_ADMIN') {
                throw new GraphQLError('Not authorized', {
                    extensions: { code: 'FORBIDDEN' },
                });
            }
            const query = role ? { role } : {};
            return await Admin.find(query);
        }
    },
    Mutation: {
        adminRegister: async (_, { input }) => {
            const { email, username, password } = input;

            const existingAdmin = await Admin.findOne({
                $or: [{ email }, { username }]
            });

            if (existingAdmin) {
                throw new GraphQLError('Email or Username already exists', {
                    extensions: { code: 'BAD_USER_INPUT' },
                });
            }

            // If it's the first admin, make them SUPER_ADMIN
            const isFirstAdmin = (await Admin.countDocuments()) === 0;
            const role = isFirstAdmin ? 'SUPER_ADMIN' : (input.role || 'VIEWER');

            const permissions = Admin.getDefaultPermissions(role);

            const newAdmin = new Admin({
                ...input,
                role,
                permissions,
                isActive: true
            });

            await newAdmin.save();

            const token = generateToken(newAdmin);
            const refreshToken = generateRefreshToken(newAdmin);

            return {
                success: true,
                message: 'Admin registered successfully',
                accessToken: token,
                refreshToken,
                admin: newAdmin,
                expiresIn: 86400 // 1 day
            };
        },

        adminLogin: async (_, { input }) => {
            const { email, password } = input;
            const admin = await Admin.findOne({ email }).select('+password');

            if (!admin || !(await admin.comparePassword(password))) {
                throw new GraphQLError('Invalid credentials', {
                    extensions: { code: 'UNAUTHENTICATED' },
                });
            }

            if (!admin.isActive) {
                throw new GraphQLError('Account is disabled', {
                    extensions: { code: 'FORBIDDEN' },
                });
            }

            // Update login metadata
            admin.metadata.lastLogin = new Date();
            admin.metadata.loginCount += 1;
            admin.lastLoginAt = new Date();
            await admin.save();

            const token = generateToken(admin);
            const refreshToken = generateRefreshToken(admin);

            return {
                success: true,
                message: 'Login successful',
                accessToken: token,
                refreshToken,
                admin,
                expiresIn: 86400
            };
        },

        adminRefreshToken: async (_, { token }) => {
            try {
                const decoded = jwt.verify(token, process.env.JWT_SECRET);
                const admin = await Admin.findById(decoded.id);
                if (!admin) throw new GraphQLError('Admin not found', { extensions: { code: 'UNAUTHENTICATED' } });

                const newAccessToken = generateToken(admin);
                const newRefreshToken = generateRefreshToken(admin);

                return {
                    success: true,
                    message: 'Token refreshed',
                    accessToken: newAccessToken,
                    refreshToken: newRefreshToken,
                    admin,
                    expiresIn: 86400
                };
            } catch (error) {
                throw new GraphQLError('Invalid refresh token', { extensions: { code: 'UNAUTHENTICATED' } });
            }
        },

        sendAdminOTP: async (_, { email }) => {
            const admin = await Admin.findOne({ email });
            if (!admin) {
                throw new GraphQLError('Admin not found', {
                    extensions: { code: 'NOT_FOUND' },
                });
            }

            // Generate 6-digit code
            const code = Math.floor(100000 + Math.random() * 900000).toString();

            // Delete any existing OTPs
            await AdminOTP.deleteMany({ email });

            await AdminOTP.create({
                email,
                code,
                expiresAt: new Date(Date.now() + 10 * 60 * 1000) // 10 mins
            });

            // TODO: Integrate with Email Service
            console.log(`OTP for ${email}: ${code}`);

            return {
                success: true,
                message: 'OTP sent to email',
                code // Returned for testing purposes
            };
        },

        verifyAdminOTP: async (_, { email, code }) => {
            const otpRecord = await AdminOTP.findOne({ email, code, isUsed: false });

            if (!otpRecord) {
                throw new GraphQLError('Invalid or expired OTP', {
                    extensions: { code: 'BAD_USER_INPUT' },
                });
            }

            if (otpRecord.expiresAt < new Date()) {
                throw new GraphQLError('OTP expired', {
                    extensions: { code: 'BAD_USER_INPUT' },
                });
            }

            otpRecord.isUsed = true;
            await otpRecord.save();

            const admin = await Admin.findOne({ email });
            const token = generateToken(admin);
            const refreshToken = generateRefreshToken(admin);

            return {
                success: true,
                message: 'OTP verified successfully',
                accessToken: token,
                refreshToken,
                admin,
                expiresIn: 86400
            };
        },

        updateAdminRole: async (_, { adminId, role }, { user }) => {
            if (!user || user.role !== 'SUPER_ADMIN') {
                throw new GraphQLError('Not authorized', {
                    extensions: { code: 'FORBIDDEN' },
                });
            }

            const adminToUpdate = await Admin.findById(adminId);
            if (!adminToUpdate) {
                throw new GraphQLError('Admin not found', {
                    extensions: { code: 'NOT_FOUND' },
                });
            }

            adminToUpdate.role = role;
            adminToUpdate.permissions = Admin.getDefaultPermissions(role);
            adminToUpdate.metadata.updatedBy = user.id;

            await adminToUpdate.save();
            return adminToUpdate;
        }
    }
};

module.exports = adminResolvers;
