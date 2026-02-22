const { gql } = require('graphql-tag');

const typeDefs = gql`
  scalar DateTime
  scalar JSON

  # --- SHARED ENUMS ---
  enum CustomerTier { STANDARD PREMIUM VIP }
  enum AddressType { HOME WORK OTHER }
  enum OrderStatus { PENDING CONFIRMED PROCESSING SHIPPED IN_TRANSIT DELIVERED CANCELLED REFUNDED }
  enum PaymentMethod { CREDIT_CARD DEBIT_CARD PAYPAL GOOGLE_PAY APPLE_PAY WALLET BANK_TRANSFER }
  enum PaymentStatus { PENDING PROCESSING COMPLETED FAILED REFUNDED CANCELLED }

  # --- USER SERVICE TYPES ---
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

  type Customer {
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
    # Cross-service relations
    orders: [Order!]!
    wallet: Wallet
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

  # --- ORDER SERVICE TYPES ---
  type OrderItem {
    id: ID!
    productId: ID!
    productName: String!
    productImage: String
    quantity: Int!
    unitPrice: Float!
    discount: Float
    subtotal: Float!
    selectedOptions: JSON
  }

  type OrderStatusUpdate {
    status: OrderStatus!
    timestamp: DateTime!
    message: String!
    location: String
  }

  type Order {
    id: ID!
    orderNumber: String!
    customerId: ID!
    customer: Customer!
    items: [OrderItem!]!
    subtotal: Float!
    taxAmount: Float!
    shippingAmount: Float!
    discountAmount: Float!
    totalAmount: Float!
    status: OrderStatus!
    statusHistory: [OrderStatusUpdate!]!
    deliveryAddressId: ID!
    billingAddressId: ID
    expectedDeliveryDate: DateTime
    actualDeliveryDate: DateTime
    paymentId: ID
    paymentMethod: String
    notes: String
    customerNotes: String
    trackingNumber: String
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  # --- PAYMENT SERVICE TYPES ---
  type WalletTransaction {
    id: ID!
    type: String!
    amount: Float!
    reason: String!
    relatedOrderId: ID
    balanceBefore: Float!
    balanceAfter: Float!
    timestamp: DateTime!
  }

  type Wallet {
    id: ID!
    customerId: ID!
    balance: Float!
    currency: String!
    transactions: [WalletTransaction!]!
  }

  type Payment {
    id: ID!
    orderId: ID!
    order: Order!
    customerId: ID!
    amount: Float!
    currency: String!
    method: PaymentMethod!
    status: PaymentStatus!
    transactionId: String
    createdAt: DateTime!
  }

  # --- INPUTS ---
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

  input CreateOrderItemInput {
    productId: ID!
    quantity: Int!
    unitPrice: Float!
    productName: String!
  }

  input CreateOrderInput {
    items: [CreateOrderItemInput!]!
    deliveryAddressId: ID!
    billingAddressId: ID
    paymentMethod: String!
    notes: String
  }

  input ProcessPaymentInput {
    orderId: ID!
    amount: Float!
    method: PaymentMethod!
    cardToken: String
  }

  # --- ROOT QUERIES ---
  type Query {
    # User Service
    me: Customer
    getCustomer(id: ID!): Customer
    getAddresses(type: AddressType): [Address!]!
    
    # Order Service
    getOrder(id: ID!): Order
    getOrders(status: OrderStatus, limit: Int): [Order!]!
    
    # Payment Service
    getPayment(id: ID!): Payment
    getPayments(limit: Int): [Payment!]!
    getWallet: Wallet
    
    # Partner Queries
    getPartner(id: ID!): Partner
    getPartners(type: PartnerType): [Partner]
    searchPartners(query: String!): [Partner]

    health: String!
  }

  # --- ROOT MUTATIONS ---
  type Mutation {
    # Auth & Profile
    register(input: RegisterInput!): AuthResult!
    login(input: LoginInput!): AuthResult!
    refreshToken(token: String!): AuthResult!

    # OTP Mutations
    sendOTP(phone: String!): OTPResult!
    verifyOTP(phone: String!, code: String!, input: RegisterInput): AuthResult!

    updateProfile(firstName: String, lastName: String, bio: String): Customer!
    
    # Address
    createAddress(input: AddressInput!): Address!
    updateAddress(id: ID!, input: AddressInput!): Address!
    deleteAddress(id: ID!): Boolean!
    setDefaultAddress(id: ID!): Address!
    
    # Order
    createOrder(input: CreateOrderInput!): Order!
    updateOrderStatus(id: ID!, status: OrderStatus!, message: String): Order!
    cancelOrder(id: ID!, reason: String): Order!
    
    # Payment
    processPayment(input: ProcessPaymentInput!): Payment!
    topupWallet(amount: Float!): Wallet!
    refundPayment(paymentId: ID!, reason: String!): Payment!

    # Partner Mutations
    createPartner(input: CreatePartnerInput!): Partner @auth(requires: ADMIN)
    updatePartnerStatus(id: ID!, status: PartnerStatus!): Partner @auth(requires: ADMIN)
    deletePartner(id: ID!): Boolean @auth(requires: ADMIN)
  }
`;

module.exports = typeDefs;

