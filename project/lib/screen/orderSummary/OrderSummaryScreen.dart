import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart'; // Assuming your theme.dart is here

class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({super.key});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  // Example data - in a real app, this would likely come from a state management solution
  final int shirtsCount = 1;
  final int dressesCount = 2;
  final int undergarmentsCount = 2;
  final bool stainRemoval = true;
  final String fragrance = 'lavender_text'; // Use key for easy_localization

  final int washFoldPrice = 200;
  final int stainRemovalPrice = 50;
  final double gstPercentage = 0.05;
  final int processingFee = 10;
  final int deliveryCharge = 30;
  final double discount = 22.50; // Example discount

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final int subtotal = washFoldPrice + stainRemovalPrice;
    final double gstAmount = subtotal * gstPercentage;
    final double totalAmount = subtotal + gstAmount + processingFee + deliveryCharge - discount;

    return Scaffold(
      backgroundColor: appColors.background,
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
          'order_summary_title'.tr(),
          style: textTheme.titleMedium?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildServiceSummaryCard(
              context,
              appColors,
              textTheme,
              'wash_fold_service_title'.tr(),
              'express_service_subtitle'.tr(),
              [
                Text(
                  '${'shirts_label'.tr()} ($shirtsCount), ${'dresses_label'.tr()} ($dressesCount), ${'undergarments_label'.tr()} ($undergarmentsCount)',
                  style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${'stain_removal_label'.tr()}: ${stainRemoval ? 'yes_text'.tr() : 'No'}',
                  style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${'fragrance_label'.tr()}: ${fragrance.tr()}',
                  style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            _buildSectionHeader(
              context,
              appColors,
              textTheme,
              'items_title'.tr(),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSectionHeader(
              context,
              appColors,
              textTheme,
              'pickup_details_title'.tr(),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSectionHeader(
              context,
              appColors,
              textTheme,
              'delivery_details_title'.tr(),
            ),
            const SizedBox(height: AppSpacing.s),
            _buildSectionHeader(
              context,
              appColors,
              textTheme,
              'special_instructions_title'.tr(),
            ),
            const SizedBox(height: AppSpacing.l),
            _buildPriceBreakdownCard(
              context,
              appColors,
              textTheme,
              subtotal: subtotal,
              gstAmount: gstAmount,
              processingFee: processingFee,
              deliveryCharge: deliveryCharge,
              discount: discount,
              totalAmount: totalAmount,
            ),
            const SizedBox(height: AppSpacing.l),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: ElevatedButton(
          onPressed: () {
            context.go('/price-breakdown');
          },
          style: theme.elevatedButtonTheme.style?.copyWith(
            minimumSize: MaterialStateProperty.all(const Size.fromHeight(56.0)),
            shape: MaterialStateProperty.all(
              RoundedRectangleBorder(borderRadius: AppBorderRadius.extraLarge),
            ),
            padding: MaterialStateProperty.all(EdgeInsets.zero), // Remove default padding
          ),
          child: Text(
            'proceed_to_payment_button'.tr(),
            style: textTheme.labelLarge?.copyWith(
              color: appColors.onPrimary,
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceSummaryCard(
      BuildContext context,
      AppColors appColors,
      TextTheme textTheme,
      String title,
      String subtitle,
      List<Widget> details,
      ) {
    return Card(
      color: appColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: appColors.primary.withOpacity(0.1),
                    borderRadius: AppBorderRadius.medium,
                  ),
                  child: Icon(Icons.local_laundry_service, color: appColors.primary),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          color: appColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // Handle edit action for service
                  },
                  child: Row(
                    children: [
                      Text(
                        'edit_button_text'.tr(),
                        style: textTheme.labelLarge?.copyWith(
                          color: appColors.primary,
                          fontSize: 14.0,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_up, color: appColors.textSecondary),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: details,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context,
      AppColors appColors,
      TextTheme textTheme,
      String title,
      ) {
    return Card(
      color: appColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            GestureDetector(
              onTap: () {
                // Handle edit action for section
              },
              child: Row(
                children: [
                  Text(
                    'edit_button_text'.tr(),
                    style: textTheme.labelLarge?.copyWith(
                      color: appColors.primary,
                      fontSize: 14.0,
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: appColors.textSecondary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceBreakdownCard(
      BuildContext context,
      AppColors appColors,
      TextTheme textTheme, {
        required int subtotal,
        required double gstAmount,
        required int processingFee,
        required int deliveryCharge,
        required double discount,
        required double totalAmount,
      }) {
    return Card(
      color: appColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'wash_fold_service_breakdown'.tr(),
              '${'rupee_symbol'.tr()}${washFoldPrice.toStringAsFixed(0)}',
              isBold: false,
            ),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'stain_removal_breakdown'.tr(),
              '${'rupee_symbol'.tr()}${stainRemovalPrice.toStringAsFixed(0)}',
              isBold: false,
            ),
            const Divider(height: AppSpacing.l, thickness: 1),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'subtotal_breakdown'.tr(),
              '${'rupee_symbol'.tr()}${subtotal.toStringAsFixed(0)}',
              isBold: true,
            ),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'gst_breakdown'.tr(),
              '${'rupee_symbol'.tr()}${gstAmount.toStringAsFixed(2)}',
              isBold: false,
            ),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'processing_fee_breakdown'.tr(),
              '${'rupee_symbol'.tr()}${processingFee.toStringAsFixed(0)}',
              isBold: false,
            ),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'delivery_charge_breakdown'.tr(),
              '${'rupee_symbol'.tr()}${deliveryCharge.toStringAsFixed(0)}',
              isBold: false,
            ),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'discounts_breakdown'.tr(),
              '-${'rupee_symbol'.tr()}${discount.toStringAsFixed(2)}',
              isDiscount: true,
            ),
            const Divider(height: AppSpacing.l, thickness: 1),
            _buildPriceRow(
              context,
              appColors,
              textTheme,
              'amount_due_label'.tr(),
              '${'rupee_symbol'.tr()}${totalAmount.toStringAsFixed(0)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(
      BuildContext context,
      AppColors appColors,
      TextTheme textTheme,
      String label,
      String value, {
        bool isBold = false,
        bool isDiscount = false,
        bool isTotal = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? textTheme.titleMedium?.copyWith(
              color: appColors.textPrimary,
              fontWeight: FontWeight.w700,
            )
                : (isBold
                ? textTheme.bodyMedium?.copyWith(
              color: appColors.textPrimary,
              fontWeight: FontWeight.w600,
            )
                : textTheme.bodyMedium?.copyWith(
              color: appColors.textSecondary,
            )),
          ),
          Text(
            value,
            style: isTotal
                ? textTheme.displayMedium?.copyWith(
              color: appColors.primary,
              fontWeight: FontWeight.w700,
            )
                : (isDiscount
                ? textTheme.bodyMedium?.copyWith(
              color: appColors.secondary, // Green for discounts
              fontWeight: FontWeight.w600,
            )
                : (isBold
                ? textTheme.bodyMedium?.copyWith(
              color: appColors.textPrimary,
              fontWeight: FontWeight.w600,
            )
                : textTheme.bodyMedium?.copyWith(
              color: appColors.textPrimary,
            ))),
          ),
        ],
      ),
    );
  }
}