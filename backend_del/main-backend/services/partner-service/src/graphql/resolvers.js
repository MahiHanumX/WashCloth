const Partner = require('../models/Partner');
const { DateTimeResolver, JSONResolver } = require('graphql-scalars');

const resolvers = {
    DateTime: DateTimeResolver,
    JSON: JSONResolver,

    Query: {
        getPartner: async (_, { id }) => await Partner.findById(id),
        getPartners: async (_, { type }) => {
            const filter = type ? { type } : {};
            return await Partner.find(filter);
        },
        searchPartners: async (_, { query }) => {
            return await Partner.find({
                $or: [
                    { name: new RegExp(query, 'i') },
                    { email: new RegExp(query, 'i') }
                ]
            });
        }
    },

    Mutation: {
        createPartner: async (_, { input }) => {
            const partner = new Partner({
                ...input,
                location: {
                    address: input.location?.address,
                    coordinates: {
                        lat: input.location?.lat,
                        lng: input.location?.lng
                    }
                }
            });
            return await partner.save();
        },
        updatePartnerStatus: async (_, { id, status }) => {
            return await Partner.findByIdAndUpdate(id, { status }, { new: true });
        },
        deletePartner: async (_, { id }) => {
            const result = await Partner.findByIdAndDelete(id);
            return !!result;
        }
    }
};

module.exports = resolvers;
