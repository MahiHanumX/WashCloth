import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart' as AppThemeData; // Alias to avoid conflict
import 'package:dotted_border/dotted_border.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({Key? key}) : super(key: key);

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  int? _selectedPaymentMethod;
  bool _isPromoApplied = true; // State for promo code

  @override
  Widget build(BuildContext context) {
    final AppThemeData.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.background, // Match screen background
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'payment_method'.tr(),
          style: textTheme.titleMedium?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          _buildPageIndicator(3, _selectedPaymentMethod ?? 0), // Adjust total dots and current dot
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppThemeData.AppSpacing.m,
          vertical: AppThemeData.AppSpacing.s,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPaymentMethodTile(
              context,
              index: 0,
              icon: Icons.account_balance_wallet_outlined,
              title: 'wallet'.tr(),
              subtitle: 'balance'.tr(args: ['500']),
            ),
            const SizedBox(height: AppThemeData.AppSpacing.s),
            _buildPaymentMethodTile(
              context,
              index: 1,
              icon: Icons.qr_code_scanner_outlined,
              title: 'upi'.tr(),
              subtitle: 'pay_via_upi_app'.tr(),
            ),
            const SizedBox(height: AppThemeData.AppSpacing.s),
            _buildPaymentMethodTile(
              context,
              index: 2,
              icon: Icons.credit_card_outlined,
              title: 'debit_credit_card'.tr(),
              subtitle: 'visa_mastercard_rupay_more'.tr(),
            ),
            const SizedBox(height: AppThemeData.AppSpacing.s),
            _buildPaymentMethodTile(
              context,
              index: 3,
              icon: Icons.account_balance_outlined,
              title: 'net_banking'.tr(),
              subtitle: 'all_major_banks_supported'.tr(),
            ),
            const SizedBox(height: AppThemeData.AppSpacing.s),
            _buildPaymentMethodTile(
              context,
              index: 4,
              icon: Icons.delivery_dining_outlined,
              title: 'cash_on_delivery'.tr(),
              subtitle: 'pay_at_your_doorstep'.tr(),
            ),
            const SizedBox(height: AppThemeData.AppSpacing.l),
            _buildAddPaymentMethodButton(context),
            const SizedBox(height: AppThemeData.AppSpacing.xl),
            Text(
              'promo_code'.tr().toUpperCase(),
              style: textTheme.labelSmall?.copyWith(
                color: appColors.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: AppThemeData.AppSpacing.s),
            _buildPromoCodeSection(context),
            if (_isPromoApplied) ...[
              const SizedBox(height: AppThemeData.AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(left: AppThemeData.AppSpacing.xs),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: appColors.success, size: 18),
                    const SizedBox(width: AppThemeData.AppSpacing.xxs),
                    Text(
                      'code_applied_message'.tr(
                        args: ['SAVE20', '110'],
                      ),
                      style: textTheme.bodySmall?.copyWith(color: appColors.success),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppThemeData.AppSpacing.l),
            _buildPriceSummary(context),
            const SizedBox(height: AppThemeData.AppSpacing.xxl),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomPayButton(context),
    );
  }

  Widget _buildPageIndicator(int totalDots, int currentDot) {
    return Row(
      children: List.generate(totalDots, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: AppThemeData.AppSpacing.xxs),
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index == currentDot
                ? Theme.of(context).appColors.primary
                : Theme.of(context).appColors.textHint.withOpacity(0.5),
          ),
        );
      }),
    );
  }

  Widget _buildPaymentMethodTile(
      BuildContext context, {
        required int index,
        required IconData icon,
        required String title,
        required String subtitle,
      }) {
    final AppThemeData.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = index;
        });
      },
      child: Card(
        color: appColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppThemeData.AppBorderRadius.large, // 10dp radius
          side: _selectedPaymentMethod == index
              ? BorderSide(color: appColors.primary, width: 2.0)
              : BorderSide.none,
        ),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: AppThemeData.AppSpacing.cardPadding,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: appColors.background,
                  borderRadius: AppThemeData.AppBorderRadius.medium, // 8dp
                ),
                child: Icon(icon, color: appColors.textPrimary),
              ),
              const SizedBox(width: AppThemeData.AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        color: appColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppThemeData.AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _selectedPaymentMethod == index
                  ? Icon(Icons.check_circle, color: appColors.primary, size: 24)
                  : Radio<int>(
                value: index,
                groupValue: _selectedPaymentMethod,
                onChanged: (int? value) {
                  setState(() {
                    _selectedPaymentMethod = value;
                  });
                },
                activeColor: appColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddPaymentMethodButton(BuildContext context) {
    final AppThemeData.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return DottedBorder(
      borderType: BorderType.RRect,
      radius: AppThemeData.AppBorderRadius.large.topLeft,
      dashPattern: const [6, 6],
      color: appColors.primary,
      strokeWidth: 1,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppThemeData.AppSpacing.m),
        decoration: BoxDecoration(
          color: appColors.primary.withOpacity(0.05), // Light background for dotted border
          borderRadius: AppThemeData.AppBorderRadius.large,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: appColors.primary),
            const SizedBox(width: AppThemeData.AppSpacing.xs),
            Text(
              'add_new_payment_method'.tr().toUpperCase(),
              style: textTheme.labelLarge?.copyWith(
                color: appColors.primary,
                fontSize: 14.0, // Match design
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCodeSection(BuildContext context) {
    final AppThemeData.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'enter_promo_code'.tr(),
              hintStyle: textTheme.bodyMedium?.copyWith(color: appColors.textHint),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppThemeData.AppSpacing.m,
                vertical: AppThemeData.AppSpacing.s,
              ),
              border: OutlineInputBorder(
                borderRadius: AppThemeData.AppBorderRadius.large,
                borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppThemeData.AppBorderRadius.large,
                borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppThemeData.AppBorderRadius.large,
                borderSide: BorderSide(color: appColors.primary, width: 2.0),
              ),
              fillColor: appColors.surface, // Use surface for text field background
            ),
            style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
          ),
        ),
        const SizedBox(width: AppThemeData.AppSpacing.s),
        SizedBox(
          height: 52, // Match text field height
          child: ElevatedButton(
            onPressed: () {
              // Handle apply promo code logic
              setState(() {
                _isPromoApplied = !_isPromoApplied; // Toggle for demonstration
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: appColors.primary,
              foregroundColor: appColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: AppThemeData.AppBorderRadius.large, // 10dp radius
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppThemeData.AppSpacing.l),
              elevation: 0, // No elevation on this secondary button
            ),
            child: Text('apply'.tr(), style: textTheme.labelLarge?.copyWith(fontSize: 16.0)),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSummary(BuildContext context) {
    final AppThemeData.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        _buildSummaryRow(
          context,
          'subtotal'.tr(),
          '₹275',
          textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
          textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
        ),
        const SizedBox(height: AppThemeData.AppSpacing.xs),
        _buildSummaryRow(
          context,
          'discount'.tr(),
          '- ₹110',
          textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
          textTheme.bodyMedium?.copyWith(color: appColors.success),
        ),
        const SizedBox(height: AppThemeData.AppSpacing.xs),
        _buildSummaryRow(
          context,
          'delivery_fee'.tr(),
          '₹40',
          textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
          textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
        ),
        const SizedBox(height: AppThemeData.AppSpacing.l),
        _buildSummaryRow(
          context,
          'amount_to_pay'.tr(),
          '₹205',
          textTheme.titleMedium?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          textTheme.titleMedium?.copyWith(
            color: appColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
      BuildContext context,
      String label,
      String value,
      TextStyle? labelStyle,
      TextStyle? valueStyle,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle),
      ],
    );
  }

  Widget _buildBottomPayButton(BuildContext context) {
    final AppThemeData.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppThemeData.AppSpacing.l,
        vertical: AppThemeData.AppSpacing.m,
      ),
      decoration: BoxDecoration(
        color: appColors.surface,
        boxShadow: [
          BoxShadow(
            color: appColors.textPrimary.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('paying_amount'.tr(args: ['205'])),
                backgroundColor: appColors.primary,
                duration: AppThemeData.AppDurations.medium,
              ),
            );
            context.go('/order-confirm');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: appColors.primary,
            foregroundColor: appColors.onPrimary,
            minimumSize: const Size(double.infinity, 56.0), // Full width, fixed height
            padding: const EdgeInsets.symmetric(vertical: AppThemeData.AppSpacing.s),
            shape: RoundedRectangleBorder(borderRadius: AppThemeData.AppBorderRadius.large), // 10dp radius
            textStyle: textTheme.labelLarge?.copyWith(fontSize: 18.0),
          ),
          child: Text('pay_amount'.tr(args: ['205'])),
        ),
      ),
    );
  }
}
