import 'package:flutter/material.dart';
import 'package:project/core/theme/theme.dart'; // Assuming your theme file is in core/theme

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() => _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  // Example data for addresses. In a real app, this would come from a backend or state management.
  List<Address> addresses = [
    Address(
      id: '1',
      type: 'Home',
      addressLine1: '2118 Thornridge Cir.',
      city: 'Syracuse',
      state: 'Connecticut',
      zipCode: '35624',
      isDefault: true,
    ),
    Address(
      id: '2',
      type: 'Work',
      addressLine1: '4140 Parker Rd.',
      city: 'Allentown',
      state: 'New Mexico',
      zipCode: '31134',
      isDefault: false,
    ),
  ];

  void _addAddress() {
    // Navigate to an "Add Address" screen or show a dialog
    // For now, let's just add a dummy address to demonstrate
    setState(() {
      addresses.add(
        Address(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // Unique ID
          type: 'New Address',
          addressLine1: '123 Main St.',
          city: 'Anytown',
          state: 'CA',
          zipCode: '90210',
          isDefault: false,
        ),
      );
    });
  }

  void _editAddress(String id) {
    // Implement navigation to an "Edit Address" screen, passing the address ID
    debugPrint('Edit address with ID: $id');
  }

  void _deleteAddress(String id) {
    setState(() {
      addresses.removeWhere((address) => address.id == id);
    });
    // Optionally show a SnackBar confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Address deleted!'),
        duration: AppDurations.medium,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MY ADDRESSES',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600, // SemiBold
            color: appColors.textPrimary,
          ),
        ),
        centerTitle: true,
        backgroundColor: appColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: appColors.background,
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: addresses.length,
        itemBuilder: (context, index) {
          final address = addresses[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.m),
            child: AddressCard(
              address: address,
              onEdit: () => _editAddress(address.id),
              onDelete: () => _deleteAddress(address.id),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addAddress,
        backgroundColor: appColors.primary,
        foregroundColor: appColors.onPrimary,
        shape: theme.floatingActionButtonTheme.shape, // Use the theme's shape
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddressCard extends StatelessWidget {
  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Card(
      color: appColors.surface,
      elevation: theme.cardTheme.elevation,
      shape: theme.cardTheme.shape,
      margin: theme.cardTheme.margin,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: appColors.primary.withOpacity(0.1), // Light primary background
                    borderRadius: AppBorderRadius.medium,
                  ),
                  child: Icon(
                    address.type == 'Home' ? Icons.home_outlined : Icons.work_outline,
                    color: appColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Text(
                  address.type,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500, // Medium
                    color: appColors.textPrimary,
                  ),
                ),
                if (address.isDefault) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Chip(
                    label: Text(
                      'Default',
                      style: textTheme.bodySmall?.copyWith(
                        color: appColors.primary,
                        fontWeight: FontWeight.w600, // SemiBold
                      ),
                    ),
                    backgroundColor: appColors.primary.withOpacity(0.1),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide.none, // No border for default chip
                    shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.small),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              '${address.addressLine1} ${address.city}, ${address.state} ${address.zipCode}',
              style: textTheme.bodyMedium?.copyWith(
                color: appColors.textSecondary,
              ),
            ),
            const Divider(height: AppSpacing.l, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline, color: appColors.error),
                  label: Text(
                    'Delete',
                    style: textTheme.labelLarge?.copyWith(
                      color: appColors.error,
                      fontSize: 14.0, // Match button text style
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
                    minimumSize: Size.zero, // Remove minimum size constraint
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap, // Shrink tap area
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, color: appColors.primary),
                  label: Text(
                    'Edit',
                    style: textTheme.labelLarge?.copyWith(
                      color: appColors.primary,
                      fontSize: 14.0, // Match button text style
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: appColors.primary, width: 1.0),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge), // 12dp radius
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Simple data model for an Address
class Address {
  final String id;
  final String type; // e.g., 'Home', 'Work'
  final String addressLine1;
  final String city;
  final String state;
  final String zipCode;
  final bool isDefault;

  Address({
    required this.id,
    required this.type,
    required this.addressLine1,
    required this.city,
    required this.state,
    required this.zipCode,
    this.isDefault = false,
  });
}