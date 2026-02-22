const { gql } = require('graphql-tag');

const typeDefs = gql`
    scalar DateTime
    scalar JSON

    enum PartnerType {
        RESTAURANT
        DELIVERY
    }

    enum PartnerStatus {
        ACTIVE
        INACTIVE
        PENDING
    }

    type Location {
        address: String
        coordinates: Coordinates
    }

    type Coordinates {
        lat: Float
        lng: Float
    }

    type Partner {
        id: ID!
        name: String!
        email: String!
        type: PartnerType!
        status: PartnerStatus!
        rating: Float
        location: Location
        contactPhone: String
        joinedAt: DateTime
    }

    input LocationInput {
        address: String
        lat: Float
        lng: Float
    }

    input CreatePartnerInput {
        name: String!
        email: String!
        type: PartnerType!
        location: LocationInput
        contactPhone: String
    }

    type Query {
        getPartner(id: ID!): Partner
        getPartners(type: PartnerType): [Partner]
        searchPartners(query: String!): [Partner]
    }

    type Mutation {
        createPartner(input: CreatePartnerInput!): Partner
        updatePartnerStatus(id: ID!, status: PartnerStatus!): Partner
        deletePartner(id: ID!): Boolean
    }
`;

module.exports = typeDefs;
