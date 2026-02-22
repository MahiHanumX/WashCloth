const Service = require('../../models/Service');
const { GraphQLError } = require('graphql');

const serviceResolvers = {
    Query: {
        getService: async (_, { id }) => Service.findById(id).populate('category'),
        getAllServices: async (_, { isActive }) => {
            const query = isActive !== undefined ? { isActive } : {};
            return await Service.find(query).populate('category');
        }
    },
    Mutation: {
        createService: async (_, { input }, { user }) => {
            if (!user) {
                throw new GraphQLError('Not authorized', { extensions: { code: 'UNAUTHENTICATED' } });
            }

            // Optional: Check specific permission like 'MANAGE_SERVICES' or reuse 'MANAGE_INVENTORY'
            const hasPermission = user.role === 'SUPER_ADMIN' ||
                user.permissions.includes('CREATE_INVENTORY') || // repurpose existing
                user.permissions.includes('MANAGE_CATEGORIES');

            if (!hasPermission) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            const existingService = await Service.findOne({ code: input.code });
            if (existingService) {
                throw new GraphQLError('Service code already exists', { extensions: { code: 'BAD_USER_INPUT' } });
            }

            // Handle File Upload
            if (input.image) {
                try {
                    const resolvedImage = await input.image;

                    // Check if it's a string (already a URL)
                    if (typeof resolvedImage === 'string') {
                        input.image = resolvedImage;
                    } else if (resolvedImage && resolvedImage.createReadStream) {
                        const fs = require('fs');
                        const path = require('path');

                        // Await the upload promise keys
                        const { createReadStream, filename, mimetype } = resolvedImage;

                        // Validate mime type
                        const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
                        if (!allowedTypes.includes(mimetype)) {
                            throw new GraphQLError('Invalid file type', { extensions: { code: 'BAD_USER_INPUT' } });
                        }

                        // Create stream
                        const stream = createReadStream();

                        // Ensure upload directory
                        const uploadDir = path.join(process.cwd(), 'public', 'uploads');
                        if (!fs.existsSync(uploadDir)) {
                            fs.mkdirSync(uploadDir, { recursive: true });
                        }

                        // Generate unique filename
                        const ext = path.extname(filename);
                        const uniqueFilename = `service-${Date.now()}-${Math.round(Math.random() * 1E9)}${ext}`;
                        const filepath = path.join(uploadDir, uniqueFilename);

                        // Save file
                        await new Promise((resolve, reject) => {
                            const writeStream = fs.createWriteStream(filepath);
                            stream.pipe(writeStream)
                                .on('finish', resolve)
                                .on('error', reject);
                        });

                        // Set URL
                        const baseUrl = process.env.BASE_URL || 'http://localhost:4005';
                        input.image = `${baseUrl}/public/uploads/${uniqueFilename}`;
                    }

                } catch (error) {
                    throw new GraphQLError(`Image upload failed: ${error.message}`, { extensions: { code: 'INTERNAL_SERVER_ERROR' } });
                }
            }

            const service = new Service({
                ...input,
                category: input.categoryId,
                metadata: { createdBy: user.id, updatedBy: user.id }
            });
            await service.save();
            return await service.populate('category');
        },
        updateService: async (_, { id, input }, { user }) => {
            if (!user) {
                throw new GraphQLError('Not authorized', { extensions: { code: 'UNAUTHENTICATED' } });
            }
            // Check permissions...
            const hasPermission = user.role === 'SUPER_ADMIN' ||
                user.permissions.includes('UPDATE_INVENTORY');

            if (!hasPermission) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            return await Service.findByIdAndUpdate(
                id,
                { ...input, category: input.categoryId, 'metadata.updatedBy': user.id },
                { new: true }
            ).populate('category');
        },
        deleteService: async (_, { id }, { user }) => {
            if (!user) {
                throw new GraphQLError('Not authorized', { extensions: { code: 'UNAUTHENTICATED' } });
            }
            // Check permissions...
            const hasPermission = user.role === 'SUPER_ADMIN' ||
                user.permissions.includes('DELETE_INVENTORY');
            if (!hasPermission) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            await Service.findByIdAndDelete(id);
            return true;
        }
    }
};

module.exports = serviceResolvers;
