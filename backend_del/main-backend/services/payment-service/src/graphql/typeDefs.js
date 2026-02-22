const { gql } = require('graphql-tag');

const typeDefs = gql`
  scalar DateTime

  enum PaymentMethod {
    CREDIT_CARD
    DEBIT_CARD
    PAYPAL
    GOOGLE_PAY
    APPLE_PAY
    WALLET
    BANK_TRANSFER
  }

  enum PaymentStatus {
    PENDING
    PROCESSING
    COMPLETED
    FAILED
    REFUNDED
    CANCELLED
  }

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
    customerId: ID!
    amount: Float!
    currency: String!
    method: PaymentMethod!
    status: PaymentStatus!
    transactionId: String
    createdAt: DateTime!
  }

  input ProcessPaymentInput {
    orderId: ID!
    amount: Float!
    method: PaymentMethod!
    cardToken: String
  }

  type Query {
    getPayment(id: ID!): Payment
    getPayments(limit: Int): [Payment!]!
    getWallet: Wallet
  }

  type Mutation {
    processPayment(input: ProcessPaymentInput!): Payment!
    topupWallet(amount: Float!): Wallet!
    refundPayment(paymentId: ID!, reason: String!): Payment!
  }
`;

module.exports = typeDefs;
