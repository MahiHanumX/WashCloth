import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart' as app_theme; // Alias for your theme file

class DeliveryAddressScreen extends StatefulWidget {
  const DeliveryAddressScreen({Key? key}) : super(key: key);

  @override
  State<DeliveryAddressScreen> createState() => _DeliveryAddressScreenState();
}

class Address {
  final String type;
  final String streetAddress;
  final String city;
  final String? landmark;

  Address({
    required this.type,
    required this.streetAddress,
    required this.city,
    this.landmark,
  });
}

class _DeliveryAddressScreenState extends State<DeliveryAddressScreen> {
  int? _selectedAddressIndex;

  final List<Address> _addresses = [
    Address(
      type: 'HOME',
      streetAddress: '123 Main Street, Apartment 4B, Sector 5,',
      city: 'Delhi',
      landmark: 'Near City Mall, Gate No. 5',
    ),
    Address(
      type: 'WORK',
      streetAddress: '456 Business Avenue, Suite 789, Sector 12,',
      city: 'Noida',
      landmark: 'Opposite Tech Park',
    ),
    Address(
      type: 'OTHER',
      streetAddress: '789 Park Road, Block C, Phase 3,',
      city: 'Gurgaon',
      landmark: 'Landmark: Green Valley',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text('delivery_address_title'.tr()),
        centerTitle: true,
        backgroundColor: appColors.background,
        foregroundColor: appColors.textPrimary,
        elevation: 0,
        titleTextStyle: textTheme.displayMedium?.copyWith(
          color: appColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: appColors.background,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: app_theme.AppSpacing.m,
              vertical: app_theme.AppSpacing.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'delivery_address_step'.tr(args: ['4', '6']),
                  style: textTheme.bodyMedium?.copyWith(
                    color: appColors.textSecondary,
                  ),
                ),
                const SizedBox(height: app_theme.AppSpacing.xs),
                ClipRRect(
                  borderRadius: app_theme.AppBorderRadius.small,
                  child: LinearProgressIndicator(
                    value: 4 / 6,
                    backgroundColor: appColors.divider,
                    valueColor:
                    AlwaysStoppedAnimation<Color>(appColors.primary),
                    minHeight: 4.0,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(app_theme.AppSpacing.m),
              itemCount: _addresses.length,
              itemBuilder: (context, index) {
                final address = _addresses[index];
                return Padding(
                  padding:
                  const EdgeInsets.only(bottom: app_theme.AppSpacing.m),
                  child: _AddressCard(
                    address: address,
                    index: index,
                    selectedIndex: _selectedAddressIndex,
                    onSelect: (int? value) {
                      setState(() {
                        _selectedAddressIndex = value;
                      });
                    },
                    onEdit: () {
                      // Handle edit action
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'address_edit_action'.tr(args: [address.type]),
                          ),
                        ),
                      );
                    },
                    onDelete: () {
                      // Handle delete action
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'address_delete_action'.tr(args: [address.type]),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: app_theme.AppSpacing.m,
              vertical: app_theme.AppSpacing.s,
            ),
            child: _AddNewAddressButton(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('add_new_address_action'.tr())),
                );
              },
            ),
          ),
          const SizedBox(height: app_theme.AppSpacing.m),
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: app_theme.AppSpacing.m),
            child: ElevatedButton(
              onPressed: _selectedAddressIndex != null
                  ? () {
                final selected = _addresses[_selectedAddressIndex!];
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'continue_with_address'
                          .tr(args: [selected.type]),
                    ),
                  ),

                );
                // Navigate next if needed
                // context.go('/next-route');
                context.go('/schedule-pickup');
              }
                  : null,
              style: theme.elevatedButtonTheme.style?.copyWith(
                minimumSize: MaterialStateProperty.all(
                  const Size(double.infinity, 52),
                ),
              ),
              child: Text('continue_button'.tr()),
            ),
          ),
          const SizedBox(height: app_theme.AppSpacing.l),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;
  final int index;
  final int? selectedIndex;
  final ValueChanged<int?> onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AddressCard({
    Key? key,
    required this.address,
    required this.index,
    required this.selectedIndex,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final bool isSelected = index == selectedIndex;

    return GestureDetector(
      onTap: () => onSelect(index),
      child: Card(
        color:
        isSelected ? appColors.primary.withOpacity(0.1) : appColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: app_theme.AppBorderRadius.extraLarge,
          side: BorderSide(
            color: isSelected ? appColors.primary : appColors.borderDefault,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Padding(
          padding: app_theme.AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: app_theme.AppSpacing.s,
                      vertical: app_theme.AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: appColors.primary,
                      borderRadius: app_theme.AppBorderRadius.medium,
                    ),
                    child: Text(
                      address.type.tr(),
                      style: textTheme.labelSmall?.copyWith(
                        color: appColors.onPrimary,
                        fontSize: 10.0,
                      ),
                    ),
                  ),
                  Radio<int>(
                    value: index,
                    groupValue: selectedIndex,
                    onChanged: onSelect,
                    activeColor: appColors.primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              const SizedBox(height: app_theme.AppSpacing.xs),
              Text(
                address.streetAddress,
                style: textTheme.titleMedium?.copyWith(
                  color: appColors.textPrimary,
                ),
              ),
              Text(
                address.city,
                style: textTheme.titleMedium?.copyWith(
                  color: appColors.textPrimary,
                ),
              ),
              if (address.landmark != null)
                Text(
                  address.landmark!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: appColors.textSecondary,
                  ),
                ),
              const SizedBox(height: app_theme.AppSpacing.m),
              Row(
                children: [
                  _AddressActionButton(
                    icon: Icons.edit,
                    label: 'address_edit'.tr(),
                    onTap: onEdit,
                  ),
                  const SizedBox(width: app_theme.AppSpacing.l),
                  _AddressActionButton(
                    icon: Icons.delete,
                    label: 'address_delete'.tr(),
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AddressActionButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: app_theme.AppBorderRadius.medium,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: app_theme.AppSpacing.xs,
          vertical: app_theme.AppSpacing.xxs,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: appColors.primary),
            const SizedBox(width: app_theme.AppSpacing.xxs),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: appColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddNewAddressButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddNewAddressButton({Key? key, required this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: app_theme.AppBorderRadius.extraLarge,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: app_theme.AppBorderRadius.extraLarge,
          border: Border.all(
            color: appColors.primary,
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_circle_outline,
                color: appColors.primary,
                size: 24,
              ),
              const SizedBox(width: app_theme.AppSpacing.s),
              Text(
                'add_new_address_button'.tr(),
                style: textTheme.labelLarge?.copyWith(
                  color: appColors.primary,
                  fontSize: 16.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
