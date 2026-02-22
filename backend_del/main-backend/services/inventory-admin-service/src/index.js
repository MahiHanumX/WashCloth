require('dotenv').config();
const express = require('express');
const { ApolloServer } = require('@apollo/server');
const { expressMiddleware } = require('@as-integrations/express5');
const mongoose = require('mongoose');
const { buildSubgraphSchema } = require('@apollo/subgraph');
const cors = require('cors');

const { typeDefs, resolvers } = require('./graphql');
const logger = require('./utils/logger');
const { setupSecurityMiddleware } = require('./middleware/security');
const BaseService = require('./services/BaseService');
const Admin = require('./models/Admin');

const { graphqlUploadExpress } = require('graphql-upload-minimal');

class InventoryAdminService extends BaseService {
    constructor() {
        super('inventory-admin-service', process.env.PORT || 4005);
        this.app = express();
    }

    async setupGraphQL() {
        this.server = new ApolloServer({
            schema: buildSubgraphSchema({ typeDefs, resolvers }),
            formatError: (formattedError, error) => {
                logger.error('GraphQL Error:', error);
                return formattedError;
            }
        });
        await this.server.start();
    }

    async initializeMiddleware() {
        this.app.use(cors({ origin: true, credentials: true }));
        setupSecurityMiddleware(this.app);
        this.app.use(express.json());
    }

    async seedDefaultAdmin() {
        try {
            const email = '0@mm.in';
            const existingAdmin = await Admin.findOne({ email });
            if (!existingAdmin) {
                const defaultAdmin = new Admin({
                    email,
                    username: 'default_admin',
                    password: 'Admin@1234',
                    firstName: 'Default',
                    lastName: 'Admin',
                    role: 'SUPER_ADMIN',
                    permissions: Admin.getDefaultPermissions('SUPER_ADMIN'),
                    isActive: true,
                    isEmailVerified: true
                });
                await defaultAdmin.save();
                logger.info('Default admin seeded: 0@mm.in / Admin@1234');
            } else {
                logger.info('Default admin already exists');
            }
        } catch (error) {
            logger.error('Error seeding default admin:', error);
        }
    }

    async startServer() {
        await this.seedDefaultAdmin();

        this.app.use(graphqlUploadExpress({ maxFileSize: 10000000, maxFiles: 10 }));

        this.app.use('/graphql', expressMiddleware(this.server, {
            context: async ({ req }) => {
                return {
                    user: req.user, // Populated by security middleware
                    headers: req.headers
                };
            },
        }));

        // --- File Upload Setup ---
        // 1. Serve static files (uploaded images)
        const path = require('path');
        const fs = require('fs');
        const upload = require('./utils/upload');

        // Make sure public folder exists
        const publicDir = path.join(process.cwd(), 'public');
        if (!fs.existsSync(publicDir)) fs.mkdirSync(publicDir, { recursive: true });

        this.app.use('/public', express.static(path.join(process.cwd(), 'public')));

        // 2. Upload Endpoint
        this.app.post('/upload', (req, res) => {
            // Wrap multer middleware to handle errors
            const uploadSingle = upload.single('image');

            uploadSingle(req, res, (err) => {
                if (err) {
                    return res.status(400).json({ success: false, message: err.message });
                }
                if (!req.file) {
                    return res.status(400).json({ success: false, message: 'No file uploaded' });
                }

                // Construct full URL
                // Note: In production, configure BASE_URL env var
                const protocol = req.protocol;
                const host = req.get('host');
                const fileUrl = `${protocol}://${host}/public/uploads/${req.file.filename}`;

                res.status(200).json({
                    success: true,
                    message: 'File uploaded successfully',
                    url: fileUrl
                });
            });
        });

        this.app.get('/health', (req, res) => {
            res.status(200).json({ status: 'UP', service: this.serviceName, timestamp: new Date() });
        });

        this.serverInstance = this.app.listen(this.port, () => {
            logger.info(`${this.serviceName} running at http://localhost:${this.port}/graphql`);
            this.registerDiscovery();
        });
    }
}

const service = new InventoryAdminService();
service.start();

// Graceful shutdown
process.on('SIGTERM', () => {
    logger.info('SIGTERM signal received');
    if (service.serverInstance) {
        service.serverInstance.close(() => {
            mongoose.connection.close(false, () => {
                logger.info('MongoDB connection closed');
                process.exit(0);
            });
        });
    } else {
        process.exit(0);
    }
});
