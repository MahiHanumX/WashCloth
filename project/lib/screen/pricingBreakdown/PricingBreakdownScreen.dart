import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart'; // Adjust import path if necessary

class PricingBreakdownScreen extends StatefulWidget {
  const PricingBreakdownScreen({Key? key}) : super(key: key);

  @override
  State<PricingBreakdownScreen> createState() => _PricingBreakdownScreenState();
}

class _PricingBreakdownScreenState extends State<PricingBreakdownScreen> {
  bool _serviceCostsExpanded = true;
  bool _additionalChargesExpanded = true;
  bool _taxesAndFeesExpanded = true;
  bool _discountsAndOffersExpanded = true;

  // Service costs
  final double _washFold = 550;

  // Additional charges
  final double _stainRemoval = 50;
  final double _speedWash = 100;

  // Taxes & fees
  final double _gst = 35;
  final double _processingFee = 10;
  final double _deliveryCharge = 0; // Free delivery

  // Discounts
  final double _firstOrderDiscount = 390;
  final double _promoDiscount = 110;

  // ----- DERIVED TOTALS -----
  double get _serviceSubtotal => _washFold;

  double get _additionalChargesSubtotal => _stainRemoval + _speedWash;

  double get _taxesSubtotal => _gst + _processingFee + _deliveryCharge;

  double get _discountsSubtotal => _firstOrderDiscount + _promoDiscount;

  double get _amountDue =>
      _serviceSubtotal +
          _additionalChargesSubtotal +
          _taxesSubtotal -
          _discountsSubtotal;

  // Helper to format currency
  String _formatCurrency(double value, {bool withSign = false}) {
    // Here you could also use NumberFormat from intl if you want localization
    final abs = value.abs();
    final formatted = '₹${abs.toStringAsFixed(0)}';

    if (!withSign) return formatted;

    if (value > 0) return '+$formatted';
    if (value < 0) return '-$formatted';
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textTheme.displayLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'pricing_breakdown.title'.tr(),
          style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ----- SERVICE COSTS -----
                _buildSectionHeader(
                  context,
                  'pricing_breakdown.service_costs'.tr(),
                  _serviceCostsExpanded,
                      (value) {
                    setState(() {
                      _serviceCostsExpanded = value;
                    });
                  },
                ),
                if (_serviceCostsExpanded) ...[
                  const SizedBox(height: AppSpacing.s),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.wash_fold'.tr(),
                    _formatCurrency(_washFold),
                  ),
                ],

                const SizedBox(height: AppSpacing.l),

                // ----- ADDITIONAL CHARGES -----
                _buildSectionHeader(
                  context,
                  'pricing_breakdown.additional_charges'.tr(),
                  _additionalChargesExpanded,
                      (value) {
                    setState(() {
                      _additionalChargesExpanded = value;
                    });
                  },
                ),
                if (_additionalChargesExpanded) ...[
                  const SizedBox(height: AppSpacing.s),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.stain_removal'.tr(),
                    _formatCurrency(_stainRemoval, withSign: true),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.speed_wash'.tr(),
                    _formatCurrency(_speedWash, withSign: true),
                  ),
                ],
                const SizedBox(height: AppSpacing.m),
                _buildSubtotal(
                  context,
                  'pricing_breakdown.subtotal'.tr(),
                  _formatCurrency(_additionalChargesSubtotal, withSign: true),
                  isBold: true,
                ),

                const SizedBox(height: AppSpacing.l),

                // ----- TAXES & FEES -----
                _buildSectionHeader(
                  context,
                  'pricing_breakdown.taxes_fees'.tr(),
                  _taxesAndFeesExpanded,
                      (value) {
                    setState(() {
                      _taxesAndFeesExpanded = value;
                    });
                  },
                ),
                if (_taxesAndFeesExpanded) ...[
                  const SizedBox(height: AppSpacing.s),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.gst_percentage'.tr(args: ['5']),
                    _formatCurrency(_gst, withSign: true),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.processing_fee'.tr(),
                    _formatCurrency(_processingFee, withSign: true),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.delivery_charge'.tr(),
                    _deliveryCharge == 0
                        ? 'pricing_breakdown.free'.tr()
                        : _formatCurrency(_deliveryCharge, withSign: true),
                    valueColor:
                    _deliveryCharge == 0 ? appColors.secondary : null,
                  ),
                ],
                const SizedBox(height: AppSpacing.m),
                _buildSubtotal(
                  context,
                  'pricing_breakdown.subtotal'.tr(),
                  _formatCurrency(_taxesSubtotal, withSign: true),
                  isBold: true,
                ),

                const SizedBox(height: AppSpacing.l),

                // ----- DISCOUNTS & OFFERS -----
                _buildSectionHeader(
                  context,
                  'pricing_breakdown.discounts_offers'.tr(),
                  _discountsAndOffersExpanded,
                      (value) {
                    setState(() {
                      _discountsAndOffersExpanded = value;
                    });
                  },
                ),
                if (_discountsAndOffersExpanded) ...[
                  const SizedBox(height: AppSpacing.s),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.first_order_discount_percentage'
                        .tr(args: ['50']),
                    _formatCurrency(-_firstOrderDiscount, withSign: true),
                    valueColor: appColors.error,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _buildPriceItem(
                    context,
                    'pricing_breakdown.promo_code'.tr(args: ['SAVE20']),
                    _formatCurrency(-_promoDiscount, withSign: true),
                    valueColor: appColors.error,
                  ),
                ],
                const SizedBox(height: AppSpacing.m),
                _buildSubtotal(
                  context,
                  'pricing_breakdown.subtotal'.tr(),
                  _formatCurrency(-_discountsSubtotal, withSign: true),
                  isBold: true,
                ),

                const SizedBox(height: AppSpacing.xxxl * 2),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomBar(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context,
      String title,
      bool isExpanded,
      ValueChanged<bool> onChanged,) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            color: textTheme.bodySmall!.color,
            letterSpacing: 0.5,
            fontSize: 11.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          icon: Icon(
            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: textTheme.bodyMedium!.color,
          ),
          onPressed: () => onChanged(!isExpanded),
        ),
      ],
    );
  }

  Widget _buildPriceItem(BuildContext context,
      String label,
      String value, {
        Color? valueColor,
      }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              color: valueColor ?? textTheme.bodyMedium!.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtotal(BuildContext context,
      String label,
      String value, {
        bool isBold = false,
      }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold ? textTheme.titleMedium : textTheme.bodyMedium,
          ),
          Text(
            value,
            style: isBold
                ? textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            )
                : textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: appColors.overlay.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ---- EXISTING AMOUNT DUE SECTION ----
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.l,
            ),
            decoration: BoxDecoration(
              color: appColors.primary,
              borderRadius: AppBorderRadius.large,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'pricing_breakdown.amount_due'.tr().toUpperCase(),
                  style: textTheme.labelLarge?.copyWith(
                    color: appColors.onPrimary.withOpacity(0.8),
                    fontSize: 14.0,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  _formatCurrency(_amountDue),
                  style: textTheme.displayLarge?.copyWith(
                    color: appColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.m),

          // ---- EXISTING BACK BUTTON ----
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: appColors.primary,
                side: BorderSide(color: appColors.primary, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorderRadius.extraLarge,
                ),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                textStyle: textTheme.labelLarge?.copyWith(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text('pricing_breakdown.back'.tr()),
            ),
          ),

          const SizedBox(height: AppSpacing.s),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.go('/paymethod-screen');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: appColors.primary,
                foregroundColor: appColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorderRadius.extraLarge,
                ),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                textStyle: textTheme.labelLarge?.copyWith(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text('Proceed to UPI Payment'),
            ),
          ),
        ],
      ),
    );
  }
}
