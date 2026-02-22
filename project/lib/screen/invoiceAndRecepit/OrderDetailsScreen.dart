import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart'; // Import your theme

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final AppColors colors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: Text(
          'order_details.title'.tr(),
          style: textTheme.displaySmall?.copyWith(
            color: colors.onPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 18.0,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Handle more options
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderIdAndStatus(context, colors, textTheme),
                const SizedBox(height: AppSpacing.l),
                _buildOrderStatusStepper(context, colors),
                const SizedBox(height: AppSpacing.l),
                _buildWashFoldSection(context, colors, textTheme),
                const SizedBox(height: AppSpacing.l),
                _buildItemsSection(context, colors, textTheme),
                const SizedBox(height: AppSpacing.l),
                _buildAddressSection(
                  context,
                  colors,
                  textTheme,
                  title: 'order_details.pickup_address'.tr(),
                  address: '123 Main Street, Anytown, USA 12345',
                  time: 'Oct 18, 2024 | 10:00 AM - 12:00 PM',
                ),
                const SizedBox(height: AppSpacing.l),
                _buildAddressSection(
                  context,
                  colors,
                  textTheme,
                  title: 'order_details.delivery_address'.tr(),
                  address: '123 Main Street, Anytown, USA 12345',
                  time: 'Oct 20, 2024 | 02:30 PM',
                ),
                const SizedBox(height: AppSpacing.l),
                _buildPricingBreakdown(context, colors, textTheme),
                const SizedBox(height: AppSpacing.l),
                _buildDeliveryPartner(context, colors, textTheme),
                const SizedBox(height: 120), // Space for fixed buttons
              ],
            ),
          ),
          _buildFixedBottomButtons(context, colors, textTheme),
        ],
      ),
    );
  }

  Widget _buildOrderIdAndStatus(
      BuildContext context, AppColors colors, TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#ORD123456',
              style: textTheme.displayMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Oct 20, 2024',
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                fontSize: 13.0,
              ),
            ),
          ],
        ),
        Chip(
          label: Text(
            'order_details.status_delivered'.tr(),
            style: textTheme.labelSmall?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              fontSize: 10.0,
            ),
          ),
          backgroundColor: colors.success,
          padding:
          const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 0),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.medium, // Smaller radius for the chip
          ),
        ),
      ],
    );
  }

  Widget _buildOrderStatusStepper(BuildContext context, AppColors colors) {
    final List<String> statuses = [
      'Confirmed',
      'Picked Up',
      'Processing',
      'Out for Delivery',
      'Delivered'
    ];
    final int currentStep = 4; // Delivered

    return SizedBox(
      height: 60, // Adjust height as needed
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(statuses.length, (index) {
          bool isActive = index <= currentStep;
          return Expanded(
            child: Row(
              children: [
                _buildStepCircle(isActive, colors),
                if (index < statuses.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: isActive ? colors.primary : colors.divider,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepCircle(bool isActive, AppColors colors) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? colors.primary : colors.background,
        border: isActive ? null : Border.all(color: colors.divider, width: 1),
      ),
      child: isActive
          ? Icon(
        Icons.check,
        color: colors.onPrimary,
        size: 16,
      )
          : null,
    );
  }

  Widget _buildWashFoldSection(
      BuildContext context, AppColors colors, TextTheme textTheme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: colors.primaryLight.withOpacity(0.2),
                borderRadius: AppBorderRadius.medium,
              ),
              child: Icon(Icons.local_laundry_service, color: colors.primary),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'order_details.wash_fold'.tr(),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    'Express Laundry Center',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Icon(Icons.star, color: colors.warning, size: 16),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        '4.8 (70 ${'order_details.reviews'.tr()})',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection(
      BuildContext context, AppColors colors, TextTheme textTheme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'order_details.items'.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildItemRow(context, textTheme, 'Shirts (1)', '₹150'),
            _buildItemRow(context, textTheme, 'Dresses (2)', '₹300'),
            _buildItemRow(context, textTheme, 'Undergarments (2)', '₹100'),
            const Divider(height: AppSpacing.l, thickness: 1),
            _buildItemRow(
                context, textTheme, 'order_details.subtotal'.tr(), '₹550',
                isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(BuildContext context, TextTheme textTheme, String item,
      String price,
      {bool isBold = false, Color? textColor}) {
    final AppColors colors = Theme.of(context).appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item,
            style: isBold
                ? textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor ?? colors.textPrimary,
            )
                : textTheme.bodyMedium?.copyWith(
              color: textColor ?? colors.textPrimary,
            ),
          ),
          Text(
            price,
            style: isBold
                ? textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor ?? colors.textPrimary,
            )
                : textTheme.bodyMedium?.copyWith(
              color: textColor ?? colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(BuildContext context, AppColors colors,
      TextTheme textTheme,
      {required String title,
        required String address,
        required String time}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              address,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              time,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                fontSize: 13.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingBreakdown(
      BuildContext context, AppColors colors, TextTheme textTheme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'order_details.pricing_breakdown'.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildItemRow(
                context, textTheme, 'order_details.subtotal'.tr(), '₹550'),
            _buildItemRow(context, textTheme, 'order_details.add_ons'.tr(), '₹50'),
            _buildItemRow(context, textTheme, 'order_details.taxes'.tr(), '₹60'),
            _buildItemRow(context, textTheme, 'order_details.discount'.tr(),
                '- ₹110',
                textColor: colors.error ), // Assuming discount is red
            const Divider(height: AppSpacing.l, thickness: 1),
            _buildItemRow(context, textTheme, 'order_details.total'.tr(), '₹550',
                isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryPartner(
      BuildContext context, AppColors colors, TextTheme textTheme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'order_details.delivery_partner'.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colors.primaryLight.withOpacity(0.2),
                  child: Icon(Icons.person, color: colors.primary),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rajesh Kumar',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: colors.warning, size: 16),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            '4.9',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Red Scooter',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'ABC 1234',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFixedBottomButtons(
      BuildContext context, AppColors colors, TextTheme textTheme) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: colors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppSpacing.l),
            topRight: Radius.circular(AppSpacing.l),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Handle reorder
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    minimumSize: const Size(double.infinity, 52),
                    side: BorderSide(color: colors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: AppBorderRadius.extraLarge),
                    textStyle: textTheme.labelLarge?.copyWith(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text('order_details.reorder'.tr()),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Handle download receipt
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                        borderRadius: AppBorderRadius.extraLarge),
                    textStyle: textTheme.labelLarge?.copyWith(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text('order_details.download_receipt'.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}