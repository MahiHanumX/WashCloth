const { gql } = require('graphql-tag');

const typeDefs = gql`
  extend schema @link(url: "https://specs.apollo.dev/federation/v2.0", import: ["@key", "@shareable"])

  scalar DateTime
  scalar JSON
  scalar Upload

  enum AdminRole {
    SUPER_ADMIN
    ADMIN
    INVENTORY_MANAGER
    VIEWER
  }

  enum Permission {
    READ_INVENTORY
    CREATE_INVENTORY
    UPDATE_INVENTORY
    DELETE_INVENTORY
    MANAGE_CATEGORIES
    MANAGE_SUPPLIERS
    VIEW_REPORTS
    MANAGE_ADMINS
    MANAGE_ROLES
  }

  enum InventoryStatus {
    ACTIVE
    INACTIVE
    DISCONTINUED
    OUT_OF_STOCK
  }

  type AdminMetadata {
    loginCount: Int!
    lastLogin: DateTime
    lastPasswordChange: DateTime
    failedLoginAttempts: Int!
    accountLockedUntil: DateTime
    createdBy: Admin
    updatedBy: Admin
  }

  type Admin @key(fields: "id") {
    id: ID!
    email: String!
    username: String!
    firstName: String!
    lastName: String!
    role: AdminRole!
    permissions: [Permission!]!
    isActive: Boolean!
    isEmailVerified: Boolean!
    phone: String
    avatar: String
    department: String
    metadata: AdminMetadata!
    lastLoginAt: DateTime
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  type AdminAuthResult @key(fields: "accessToken") @shareable {
    success: Boolean!
    message: String!
    accessToken: String!
    refreshToken: String
    admin: Admin
    expiresIn: Int
  }

  type AdminOTPResult {
    success: Boolean!
    message: String!
    code: String
  }

  type Pricing {
    costPrice: Float!
    sellingPrice: Float!
    currency: String!
  }

  type Stock {
    quantity: Int!
    unit: String!
    minStockLevel: Int!
    maxStockLevel: Int!
    reorderPoint: Int!
  }

  type Warehouse {
    location: String
    aisle: String
    shelf: String
    bin: String
  }

  type Dimensions {
    length: Float
    width: Float
    height: Float
    unit: String!
  }

  type Attributes {
    weight: Float
    dimensions: Dimensions
    color: String
    size: String
    material: String
  }

  type ItemImage {
    url: String!
    alt: String
    isPrimary: Boolean!
  }

  type ItemMetadata {
    createdBy: Admin
    updatedBy: Admin
    lastStockUpdate: DateTime
    totalSold: Int!
    totalPurchased: Int!
  }

  type InventoryItem @key(fields: "id") {
    id: ID!
    sku: String!
    name: String!
    description: String
    category: Category!
    supplier: Supplier
    pricing: Pricing!
    stock: Stock!
    warehouse: Warehouse
    attributes: Attributes
    images: [ItemImage!]
    barcode: String
    qrCode: String
    status: InventoryStatus!
    tags: [String!]
    metadata: ItemMetadata!
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  type Category @key(fields: "id") {
    id: ID!
    name: String!
    slug: String!
    description: String
    parent: Category
    image: String
    isActive: Boolean!
    metadata: CategoryMetadata!
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  type CategoryMetadata {
    createdBy: Admin
    updatedBy: Admin
    itemCount: Int!
  }

  type SupplierContactPerson {
    name: String
    email: String
    phone: String
    designation: String
  }

  type SupplierAddress {
    street: String
    city: String
    state: String
    country: String
    postalCode: String
  }

  type SupplierMetadata {
    createdBy: Admin
    updatedBy: Admin
    totalOrders: Int!
    totalAmount: Float!
  }

  type Supplier @key(fields: "id") {
    id: ID!
    name: String!
    code: String!
    email: String!
    phone: String!
    contactPerson: SupplierContactPerson
    address: SupplierAddress
    paymentTerms: String
    rating: Float!
    isActive: Boolean!
    metadata: SupplierMetadata!
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  # Input Types
  input AdminRegisterInput {
    email: String!
    username: String!
    password: String!
    firstName: String!
    lastName: String!
    role: AdminRole!
    phone: String
    department: String
  }

  input AdminLoginInput {
    email: String!
    password: String!
  }

  input PricingInput {
    costPrice: Float!
    sellingPrice: Float!
    currency: String
  }

  input StockInput {
    quantity: Int!
    unit: String!
    minStockLevel: Int
    maxStockLevel: Int
    reorderPoint: Int
  }

  input WarehouseInput {
    location: String
    aisle: String
    shelf: String
    bin: String
  }

  input DimensionsInput {
    length: Float
    width: Float
    height: Float
    unit: String
  }

  input AttributesInput {
    weight: Float
    dimensions: DimensionsInput
    color: String
    size: String
    material: String
  }

  input ItemImageInput {
    url: String!
    alt: String
    isPrimary: Boolean
  }

  input InventoryItemInput {
    sku: String!
    name: String!
    description: String
    categoryId: ID!
    supplierId: ID
    pricing: PricingInput!
    stock: StockInput!
    warehouse: WarehouseInput
    attributes: AttributesInput
    images: [ItemImageInput!]
    barcode: String
    qrCode: String
    tags: [String!]
  }

  input CategoryInput {
    name: String!
    slug: String!
    description: String
    parentId: ID
    image: Upload
  }

  input SupplierContactPersonInput {
    name: String
    email: String
    phone: String
    designation: String
  }

  input SupplierAddressInput {
    street: String
    city: String
    state: String
    country: String
    postalCode: String
  }

  input SupplierInput {
    name: String!
    code: String!
    email: String!
    phone: String!
    contactPerson: SupplierContactPersonInput
    address: SupplierAddressInput
    paymentTerms: String
  }

  type Query {
    # Admin Queries
    adminMe: Admin
    getAdmin(id: ID!): Admin
    getAllAdmins(role: AdminRole): [Admin!]!
    
    # Inventory Queries
    getInventoryItem(id: ID!): InventoryItem
    getInventoryItemBySKU(sku: String!): InventoryItem
    getAllInventoryItems(
      status: InventoryStatus
      categoryId: ID
      search: String
      limit: Int
      offset: Int
    ): [InventoryItem!]!
    getLowStockItems: [InventoryItem!]!
    
    # Category Queries
    getCategory(id: ID!): Category
    getAllCategories(isActive: Boolean): [Category!]!
    
    # Supplier Queries
    getSupplier(id: ID!): Supplier
    getAllSuppliers(isActive: Boolean): [Supplier!]!
    
    # Health Check
    health: String! @shareable
  }

  type Mutation {
    # Admin Auth Mutations
    adminRegister(input: AdminRegisterInput!): AdminAuthResult!
    adminLogin(input: AdminLoginInput!): AdminAuthResult!
    adminRefreshToken(token: String!): AdminAuthResult!
    sendAdminOTP(email: String!): AdminOTPResult!
    verifyAdminOTP(email: String!, code: String!): AdminAuthResult!
    
    # Admin Management (SUPER_ADMIN only)
    updateAdminRole(adminId: ID!, role: AdminRole!): Admin!
    updateAdminPermissions(adminId: ID!, permissions: [Permission!]!): Admin!
    deactivateAdmin(adminId: ID!): Admin!
    activateAdmin(adminId: ID!): Admin!
    
    # Inventory Mutations
    createInventoryItem(input: InventoryItemInput!): InventoryItem!
    updateInventoryItem(id: ID!, input: InventoryItemInput!): InventoryItem!
    deleteInventoryItem(id: ID!): Boolean!
    updateStock(id: ID!, quantity: Int!): InventoryItem!
    updateInventoryStatus(id: ID!, status: InventoryStatus!): InventoryItem!
    
    # Category Mutations
    createCategory(input: CategoryInput!): Category!
    updateCategory(id: ID!, input: CategoryInput!): Category!
    deleteCategory(id: ID!): Boolean!
    
    # Supplier Mutations
    createSupplier(input: SupplierInput!): Supplier!
    updateSupplier(id: ID!, input: SupplierInput!): Supplier!
    deleteSupplier(id: ID!): Boolean!
    updateSupplierRating(id: ID!, rating: Float!): Supplier!

    # Service Mutations
    createService(input: ServiceInput!): Service!
    updateService(id: ID!, input: ServiceInput!): Service!
    deleteService(id: ID!): Boolean!
  }

  type Service {
    id: ID!
    name: String!
    code: String!
    category: Category!
    description: String
    duration: Int # in minutes
    serviceRunTime: String
    days: Int
    months: Int
    years: Int
    image: String
    isActive: Boolean!
    metadata: ServiceMetadata!
    createdAt: DateTime!
    updatedAt: DateTime!
  }

  type ServiceMetadata {
    createdBy: Admin
    updatedBy: Admin
  }

  input ServiceInput {
    name: String!
    code: String!
    categoryId: ID!
    description: String
    price: Float!
    currency: String
    duration: Int
    serviceRunTime: String
    days: Int
    months: Int
    years: Int
    image: String
    isActive: Boolean
  }

  extend type Query {
    getService(id: ID!): Service
    getAllServices(isActive: Boolean): [Service!]!
  }
`;

module.exports = typeDefs;
