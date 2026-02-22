const Category = require('../../models/Category');
const { GraphQLError } = require('graphql');

const categoryResolvers = {
    Query: {
        getCategory: async (_, { id }) => Category.findById(id).populate('parent'),
        getAllCategories: async (_, { isActive }) => {
            const query = isActive !== undefined ? { isActive } : {};
            return await Category.find(query).populate('parent');
        }
    },
    Mutation: {
        createCategory: async (_, { input }, { user }) => {
            if (!user || !user.permissions.includes('MANAGE_CATEGORIES')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            // Handle File Upload
            if (input.image) {
                try {
                    const resolvedImage = await input.image;

                    // Check if it's a string (already a URL)
                    if (typeof resolvedImage === 'string') {
                        input.image = resolvedImage;
                    } else if (resolvedImage && resolvedImage.createReadStream) {
                        // It represents a file upload
                        const fs = require('fs');
                        const path = require('path');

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
                        const uniqueFilename = `category-${Date.now()}-${Math.round(Math.random() * 1E9)}${ext}`;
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

            const category = new Category({
                ...input,
                parent: input.parentId,
                metadata: { createdBy: user.id, updatedBy: user.id }
            });
            await category.save();
            return await category.populate('parent');
        },
        updateCategory: async (_, { id, input }, { user }) => {
            if (!user || !user.permissions.includes('MANAGE_CATEGORIES')) {
                throw new GraphQLError('Insufficient permissions', { extensions: { code: 'FORBIDDEN' } });
            }

            return await Category.findByIdAndUpdate(
                id,
                { ...input, parent: input.parentId, 'metadata.updatedBy': user.id },
                { new: true }
            ).populate('parent');
        }
    }
};

module.exports = categoryResolvers;
