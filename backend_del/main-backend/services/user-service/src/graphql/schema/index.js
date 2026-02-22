const { gql } = require('graphql-tag');

const typeDefs = gql`
  scalar DateTime
  scalar JSON

  enum CustomerTier {
    STANDARD
    PREMIUM
    VIP
  }

  enum AddressType {
    HOME
    WORK
    OTHER
  }

  type NotificationPreferences {
    emailNotifications: Boolean!
    smsNotifications: Boolean!
    pushNotifications: Boolean!
    orderUpdates: Boolean!
    promotionalEmails: Boolean!
    weeklyNewsletter: Boolean!
  }

  type UserMetadata {
    loginCount: Int!
    lastLogin: DateTime
    preferredLanguage: String!
    timezone: String!
    totalOrdersCount: Int!
    totalSpentAmount: Float!
    averageOrderValue: Float!
    lastOrderDate: DateTime
    accountStatus: String!
    notificationPreferences: NotificationPreferences!
  }

  type Customer @key(fields: "id") {
    id: ID!
    email: String!
    phone: String
    firstName: String!
    lastName: String!
    avatar: String
    bio: String
    isEmailVerified: Boolean!
    isPhoneVerified: Boolean!
    isActive: Boolean!
    tier: CustomerTier!
    metadata: UserMetadata!
    addresses(type: AddressType): [Address!]!
    createdAt: DateTime!
    updatedAt: DateTime!
    lastLoginAt: DateTime
  }

  type Address {
    id: ID!
    customerId: ID!
    type: AddressType!
    name: String
    street: String!
    building: String
    floor: String
    city: String!
    state: String!
    postalCode: String!
    country: String!
    latitude: Float
    longitude: Float
    isDefault: Boolean!
    isActive: Boolean!
    instructions: String
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  type AuthResult {
    success: Boolean!
    message: String!
    accessToken: String
    refreshToken: String
    customer: Customer
    expiresIn: Int
  }

  type OTPResult {
    success: Boolean!
    message: String!
    code: String
  }

  input RegisterInput {
    email: String
    password: String
    firstName: String
    lastName: String
    phone: String
  }

  input LoginInput {
    email: String!
    password: String!
  }

  input AddressInput {
    type: AddressType!
    name: String
    street: String!
    building: String
    floor: String
    city: String!
    state: String!
    postalCode: String!
    country: String!
    isDefault: Boolean
    instructions: String
  }

  type Query {
    me: Customer
    getCustomer(id: ID!): Customer
    getAddresses(type: AddressType): [Address!]!
    health: String!
  }

  type Mutation {
    register(input: RegisterInput!): AuthResult!
    login(input: LoginInput!): AuthResult!
    refreshToken(token: String!): AuthResult!
    
    # OTP Mutations
    sendOTP(phone: String!): OTPResult!
    verifyOTP(phone: String!, code: String!, input: RegisterInput): AuthResult!

    updateProfile(firstName: String, lastName: String, bio: String): Customer!
    
    createAddress(input: AddressInput!): Address!
    updateAddress(id: ID!, input: AddressInput!): Address!
    deleteAddress(id: ID!): Boolean!
    setDefaultAddress(id: ID!): Address!
  }
`;

module.exports = typeDefs;
