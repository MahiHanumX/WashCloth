import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart' as AppTheme; // Assuming theme.dart is in project/core/theme

// Dummy data for addresses
class Address {
  final String id;
  final String titleKey; // Key for translation
  final String addressLine1Key; // Key for translation
  final String zipCodeKey; // Key for translation
  final IconData icon;

  Address({
    required this.id,
    required this.titleKey,
    required this.addressLine1Key,
    required this.zipCodeKey,
    required this.icon,
  });
}

class SelectPickupAddressScreen extends StatefulWidget {
  const SelectPickupAddressScreen({Key? key}) : super(key: key);

  @override
  State<SelectPickupAddressScreen> createState() =>
      _SelectPickupAddressScreenState();
}

class _SelectPickupAddressScreenState extends State<SelectPickupAddressScreen> {
  String? _selectedAddressId;
  int _selectedTabIndex = 0; // 0 = My Addresses, 1 = New Address

  final List<Address> _addresses = [
    Address(
      id: 'home',
      titleKey: 'home',
      addressLine1Key: 'address1Home',
      zipCodeKey: 'zip1Home',
      icon: Icons.home,
    ),
    Address(
      id: 'work',
      titleKey: 'work',
      addressLine1Key: 'address2Work',
      zipCodeKey: 'zip2Work',
      icon: Icons.work,
    ),
    Address(
      id: 'momsHouse',
      titleKey: 'momsHouse',
      addressLine1Key: 'address3MomsHouse',
      zipCodeKey: 'zip3MomsHouse',
      icon: Icons.favorite_border,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Pre-select the first address as per the image
    if (_addresses.isNotEmpty) {
      _selectedAddressId = _addresses.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final Address? selectedAddress =
    _addresses.firstWhereOrNull((addr) => addr.id == _selectedAddressId);

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textTheme.displaySmall?.color),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'selectPickupAddress'.tr(),
          style: textTheme.displaySmall,
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.AppSpacing.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppTheme.AppSpacing.m),
                Container(
                  padding: const EdgeInsets.all(AppTheme.AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: appColors.surface,
                    borderRadius: AppTheme.AppBorderRadius.large,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        spreadRadius: 0,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildAddressTab(
                          context,
                          'myAddresses'.tr(),
                          isSelected: _selectedTabIndex == 0,
                          onTap: () {
                            setState(() {
                              _selectedTabIndex = 0;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildAddressTab(
                          context,
                          'newAddress'.tr(),
                          isSelected: _selectedTabIndex == 1,
                          onTap: () {
                            setState(() {
                              _selectedTabIndex = 1;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),
                Expanded(
                  child: _selectedTabIndex == 0
                      ? ListView.separated(
                    itemCount: _addresses.length,
                    separatorBuilder: (context, index) =>
                    const SizedBox(height: AppTheme.AppSpacing.s),
                    itemBuilder: (context, index) {
                      final address = _addresses[index];
                      return _AddressCard(
                        address: address,
                        groupValue: _selectedAddressId,
                        onChanged: (String? value) {
                          setState(() {
                            _selectedAddressId = value;
                          });
                        },
                      );
                    },
                  )
                      : Center(
                    // You can replace this with your New Address form
                    child: Text(
                      'newAddressFormComingSoon'.tr(
                        args: [],
                        namedArgs: const {},
                      ),
                      style: textTheme.bodyMedium?.copyWith(
                        color: appColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: AppTheme.AppSpacing.xl,
            right: AppTheme.AppSpacing.xl,
            child: FloatingActionButton(
              onPressed: () {
                // Handle add new address
                // e.g. open add address form
              },
              backgroundColor: appColors.primary,
              foregroundColor: appColors.onPrimary,
              elevation: 6.0,
              shape: theme.floatingActionButtonTheme.shape,
              child: const Icon(Icons.add, size: 28),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomBar(context, selectedAddress),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressTab(
      BuildContext context,
      String title, {
        required bool isSelected,
        required VoidCallback onTap,
      }) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          vertical: AppTheme.AppSpacing.s,
        ),
        decoration: BoxDecoration(
          color: isSelected ? appColors.primary : Colors.transparent,
          borderRadius: AppTheme.AppBorderRadius.medium,
        ),
        child: Text(
          title,
          style: isSelected
              ? textTheme.labelLarge?.copyWith(color: appColors.onPrimary)
              : textTheme.bodyMedium?.copyWith(
            color: appColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, Address? selectedAddress) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTheme.AppSpacing.l),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'pickupFrom'.tr(),
              style: textTheme.bodySmall?.copyWith(
                color: appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.AppSpacing.xxs),
            Text(
              selectedAddress != null
                  ? '${selectedAddress.addressLine1Key.tr()}, ${selectedAddress.zipCodeKey.tr()}'
                  : 'No address selected', // or 'noAddressSelected'.tr()
              style: textTheme.titleMedium?.copyWith(
                color: appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.AppSpacing.m),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedAddress != null
                    ? () {
                  // Handle continue action with selected address
                  debugPrint(
                    'Continuing with: ${selectedAddress.titleKey.tr()}',
                  );

                  // Make sure this path matches your go_router config
                  context.go('/delivery-address');
                }
                    : null,
                child: Text('continue'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;
  final String? groupValue;
  final ValueChanged<String?> onChanged;

  const _AddressCard({
    Key? key,
    required this.address,
    required this.groupValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final bool isSelected = groupValue == address.id;

    return GestureDetector(
      onTap: () => onChanged(address.id),
      child: Card(
        margin: EdgeInsets.zero,
        color: appColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.AppBorderRadius.large,
          side: isSelected
              ? BorderSide(color: appColors.primary, width: 2.0)
              : BorderSide(color: appColors.borderDefault, width: 1.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? appColors.primary.withOpacity(0.1)
                      : appColors.background,
                  borderRadius: AppTheme.AppBorderRadius.medium,
                ),
                child: Icon(
                  address.icon,
                  color:
                  isSelected ? appColors.primary : appColors.textSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppTheme.AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.titleKey.tr(),
                      style: textTheme.titleMedium?.copyWith(
                        color:
                        isSelected ? appColors.primary : appColors.textPrimary,
                        fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppTheme.AppSpacing.xxs),
                    Text(
                      '${address.addressLine1Key.tr()}, ${address.zipCodeKey.tr()}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Radio<String>(
                value: address.id,
                groupValue: groupValue,
                onChanged: onChanged,
                activeColor: appColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }
}
