import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart'; // Assuming your theme.dart is here
import 'package:go_router/go_router.dart';

// --- Model for an item ---
class ServiceItem {
  final String id;
  final String name;
  final String iconPath; // Path to your SVG or PNG icon
  final List<String> categories;
  int quantity;
  double pricePerUnit; // Assuming a price per unit for calculation

  ServiceItem({
    required this.id,
    required this.name,
    required this.iconPath,
    required this.categories,
    this.quantity = 0,
    this.pricePerUnit = 0.0,
  });

  ServiceItem copyWith({
    String? id,
    String? name,
    String? iconPath,
    List<String>? categories,
    int? quantity,
    double? pricePerUnit,
  }) {
    return ServiceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      iconPath: iconPath ?? this.iconPath,
      categories: categories ?? this.categories,
      quantity: quantity ?? this.quantity,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
    );
  }
}

// --- Category Chip Widget ---
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    Key? key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s - 2, // Adjust vertical padding for visual balance
        ),
        decoration: BoxDecoration(
          color: isSelected ? appColors.primary : appColors.background,
          borderRadius: AppBorderRadius.extraLarge, // Rounded corners for chip
          border: isSelected
              ? null
              : Border.all(color: appColors.borderDefault, width: 1.0),
        ),
        child: Text(
          label.tr(),
          style: textTheme.bodyMedium?.copyWith(
            color: isSelected ? appColors.onPrimary : appColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// --- Item Counter Widget ---
class ItemCounter extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final Color primaryColor;
  final Color onPrimaryColor;

  const ItemCounter({
    Key? key,
    required this.quantity,
    required this.onQuantityChanged,
    required this.primaryColor,
    required this.onPrimaryColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 36, // Fixed width for button
          height: 36, // Fixed height for button
          child: ElevatedButton(
            onPressed: quantity > 0 ? () => onQuantityChanged(quantity - 1) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor.withOpacity(0.1), // Light background for minus
              foregroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: AppBorderRadius.medium, // 8dp
              ),
              padding: EdgeInsets.zero,
              elevation: 0,
              minimumSize: Size.zero, // Remove default min size constraints
            ),
            child: Icon(Icons.remove, size: 20, color: quantity > 0 ? primaryColor : primaryColor.withOpacity(0.4)),
          ),
        ),
        SizedBox(
          width: 36, // Fixed width for quantity text
          child: Text(
            quantity.toString(),
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          width: 36, // Fixed width for button
          height: 36, // Fixed height for button
          child: ElevatedButton(
            onPressed: () => onQuantityChanged(quantity + 1),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: onPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: AppBorderRadius.medium, // 8dp
              ),
              padding: EdgeInsets.zero,
              elevation: 0,
              minimumSize: Size.zero, // Remove default min size constraints
            ),
            child: const Icon(Icons.add, size: 20),
          ),
        ),
      ],
    );
  }
}

// --- Select Items Screen ---
class SelectItemsScreen extends StatefulWidget {
  const SelectItemsScreen({Key? key}) : super(key: key);

  @override
  State<SelectItemsScreen> createState() => _SelectItemsScreenState();
}

class _SelectItemsScreenState extends State<SelectItemsScreen> {
  String _selectedCategory = 'All'; // Default selected category
  List<ServiceItem> _items = [
    ServiceItem(
      id: 'tshirt',
      name: 'T-Shirt',
      iconPath: 'assets/icons/t_shirt.png', // Placeholder path
      categories: ['All', 'Shirts'],
      quantity: 1,
      pricePerUnit: 25.0,
    ),
    ServiceItem(
      id: 'jeans',
      name: 'Jeans',
      iconPath: 'assets/icons/jeans.png', // Placeholder path
      categories: ['All', 'Pants'],
      quantity: 2,
      pricePerUnit: 50.0,
    ),
    ServiceItem(
      id: 'formal_shirt',
      name: 'Formal Shirt',
      iconPath: 'assets/icons/formal_shirt.png', // Placeholder path
      categories: ['All', 'Shirts'],
      quantity: 0,
      pricePerUnit: 40.0,
    ),
    ServiceItem(
      id: 'dress',
      name: 'Dress',
      iconPath: 'assets/icons/dress.png', // Placeholder path
      categories: ['All', 'Dresses'],
      quantity: 0,
      pricePerUnit: 75.0,
    ),
    // Add more items here
  ];

  List<String> _categories = [
    'All',
    'Shirts',
    'Pants',
    'Dresses',
    'Undergarments',
    'Towels',
    'Socks',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    double subtotal = _items.fold(0.0, (sum, item) => sum + (item.quantity * item.pricePerUnit));
    double taxRate = 0.09; // 9% tax
    double tax = subtotal * taxRate;
    double total = subtotal + tax;

    List<ServiceItem> filteredItems = _items.where((item) {
      if (_selectedCategory == 'All') {
        return true;
      }
      return item.categories.contains(_selectedCategory);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'select_items'.tr(),
          style: textTheme.titleMedium?.copyWith(color: appColors.textPrimary),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.m),
            child: Center(
              child: Text(
                'step_of_total'.tr(args: ['1', '6']), // e.g., "Step 1 of 6"
                style: textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Chips
          Container(
            height: 60, // Fixed height for category chips
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return CategoryChip(
                  label: category,
                  isSelected: _selectedCategory == category,
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          // List of Items
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              itemCount: filteredItems.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.s),
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                return _buildItemCard(context, item, (newQuantity) {
                  setState(() {
                    final itemIndex = _items.indexWhere((element) => element.id == item.id);
                    if (itemIndex != -1) {
                      _items[itemIndex] = _items[itemIndex].copyWith(quantity: newQuantity);
                    }
                  });
                });
              },
            ),
          ),
          // Summary Section
          _buildSummaryCard(context, subtotal, tax, total),
          // Proceed Button
          _buildProceedButton(context),
        ],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, ServiceItem item, ValueChanged<int> onQuantityChanged) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Card(
      color: appColors.surface,
      elevation: 0, // Cards usually have a subtle elevation, but 0 matches image
      shape: RoundedRectangleBorder(
        borderRadius: AppBorderRadius.large, // 10dp radius
        side: BorderSide(color: appColors.borderDefault, width: 1.0),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: appColors.primary.withOpacity(0.1),
                borderRadius: AppBorderRadius.medium, // 8dp
              ),
              child: Image.asset(
                item.iconPath,
                width: 32,
                height: 32,
                errorBuilder: (context, error, stackTrace) => Icon(Icons.category, color: appColors.primary, size: 32),
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Text(
                item.name.tr(),
                style: textTheme.titleSmall?.copyWith(color: appColors.textPrimary),
              ),
            ),
            ItemCounter(
              quantity: item.quantity,
              onQuantityChanged: onQuantityChanged,
              primaryColor: appColors.primary,
              onPrimaryColor: appColors.onPrimary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, double subtotal, double tax, double total) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.l, AppSpacing.m, AppSpacing.s),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: AppBorderRadius.large,
        border: Border.all(color: appColors.borderDefault, width: 1.0),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'subtotal'.tr(),
                style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
              ),
              Text(
                '₹${subtotal.toStringAsFixed(2)}',
                style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'tax'.tr(),
                style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
              ),
              Text(
                '₹${tax.toStringAsFixed(2)}',
                style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Divider(color: appColors.divider, thickness: 1.0, height: AppSpacing.s),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total'.tr().toUpperCase(),
                style: textTheme.titleMedium?.copyWith(
                  color: appColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '₹${total.toStringAsFixed(2)}',
                style: textTheme.titleMedium?.copyWith(
                  color: appColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProceedButton(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        boxShadow: [
          BoxShadow(
            color: appColors.overlay.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          print('Proceed tapped!');
          context.go('/customize-order-screen');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: appColors.primary,
          foregroundColor: appColors.onPrimary,
          minimumSize: const Size(double.infinity, 52), // Full width, fixed height
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.large, // 10dp radius
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        ),
        child: Text(
          'proceed'.tr().toUpperCase(),
          style: textTheme.labelLarge?.copyWith(
            color: appColors.onPrimary,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}