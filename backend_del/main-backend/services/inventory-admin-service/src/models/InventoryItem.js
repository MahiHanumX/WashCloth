const mongoose = require('mongoose');

const inventoryItemSchema = new mongoose.Schema({
    sku: {
        type: String,
        required: true,
        unique: true,
        uppercase: true,
        trim: true
    },
    name: {
        type: String,
        required: true,
        trim: true
    },
    description: {
        type: String,
        trim: true
    },
    category: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Category',
        required: true
    },
    supplier: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Supplier'
    },
    pricing: {
        costPrice: { type: Number, required: true, min: 0 },
        sellingPrice: { type: Number, required: true, min: 0 },
        currency: { type: String, default: 'USD' }
    },
    stock: {
        quantity: { type: Number, required: true, default: 0, min: 0 },
        unit: { type: String, required: true, default: 'piece' },
        minStockLevel: { type: Number, default: 10 },
        maxStockLevel: { type: Number, default: 1000 },
        reorderPoint: { type: Number, default: 20 }
    },
    warehouse: {
        location: { type: String },
        aisle: { type: String },
        shelf: { type: String },
        bin: { type: String }
    },
    attributes: {
        weight: { type: Number },
        dimensions: {
            length: { type: Number },
            width: { type: Number },
            height: { type: Number },
            unit: { type: String, default: 'cm' }
        },
        color: { type: String },
        size: { type: String },
        material: { type: String }
    },
    images: [{
        url: { type: String },
        alt: { type: String },
        isPrimary: { type: Boolean, default: false }
    }],
    barcode: {
        type: String,
        unique: true,
        sparse: true
    },
    qrCode: {
        type: String
    },
    status: {
        type: String,
        enum: ['ACTIVE', 'INACTIVE', 'DISCONTINUED', 'OUT_OF_STOCK'],
        default: 'ACTIVE'
    },
    tags: [String],
    metadata: {
        createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'Admin' },
        updatedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'Admin' },
        lastStockUpdate: { type: Date },
        totalSold: { type: Number, default: 0 },
        totalPurchased: { type: Number, default: 0 }
    }
}, {
    timestamps: true
});

// Indexes for better query performance
inventoryItemSchema.index({ sku: 1 });
inventoryItemSchema.index({ name: 'text', description: 'text' });
inventoryItemSchema.index({ category: 1 });
inventoryItemSchema.index({ status: 1 });
inventoryItemSchema.index({ 'stock.quantity': 1 });

module.exports = mongoose.model('InventoryItem', inventoryItemSchema);
