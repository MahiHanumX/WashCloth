const { gql } = require('graphql-tag');

const typeDefs = gql`
  scalar DateTime
  scalar JSON

  enum OrderStatus {
    PENDING
    CONFIRMED
    PROCESSING
    SHIPPED
    IN_TRANSIT
    DELIVERED
    CANCELLED
    REFUNDED
  }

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

  type Query {
    getOrder(id: ID!): Order
    getOrders(status: OrderStatus, limit: Int, skip: Int): [Order!]!
  }

  type Mutation {
    createOrder(input: CreateOrderInput!): Order!
    updateOrderStatus(id: ID!, status: OrderStatus!, message: String): Order!
    cancelOrder(id: ID!, reason: String): Order!
  }
`;

module.exports = typeDefs;
