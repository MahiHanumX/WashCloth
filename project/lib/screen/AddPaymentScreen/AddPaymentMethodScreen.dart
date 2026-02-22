import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // Import easy_localization
import 'package:project/core/theme/theme.dart' as app_theme;
import 'package:project/core/theme/theme.dart';

import '../../core/theme/theme.dart';

class AddPaymentMethodScreen extends StatefulWidget {
  const AddPaymentMethodScreen({super.key});

  @override
  State<AddPaymentMethodScreen> createState() => _AddPaymentMethodScreenState();
}

class _AddPaymentMethodScreenState extends State<AddPaymentMethodScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _savePaymentMethod = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appColors.surface,
        foregroundColor: appColors.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: Text(
          'addPaymentMethod'.tr(), // Use .tr() for localization
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 18.0,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: appColors.primary,
          labelColor: appColors.primary,
          unselectedLabelColor: appColors.textSecondary,
          labelStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16.0,
          ),
          unselectedLabelStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 16.0,
          ),
          tabs: [
            Tab(text: 'creditDebitCard'.tr()),
            Tab(text: 'upi'.tr()),
            Tab(text: 'netBanking'.tr()),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCreditDebitCardTab(context),
          Center(child: Text('upiContent'.tr())),
          Center(child: Text('netBankingContent'.tr())),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(app_theme.AppSpacing.m),
        child: ElevatedButton(
          onPressed: () {
            // Handle add payment method
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: appColors.primary,
            foregroundColor: appColors.onPrimary,
            minimumSize: const Size(double.infinity, 52.0),
            shape: RoundedRectangleBorder(
              borderRadius: app_theme.AppBorderRadius.extraLarge,
            ),
            elevation: 0, // Flat button as in the image
          ),
          child: Text(
            'addPaymentMethod'.tr().toUpperCase(),
            style: textTheme.labelLarge?.copyWith(
              color: appColors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreditDebitCardTab(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(app_theme.AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'cardNumber'.tr(),
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: app_theme.AppSpacing.xs),
          TextFormField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'cardHint'.tr(),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: 40,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: app_theme.AppBorderRadius.small,
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.amber.shade400,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              border: theme.inputDecorationTheme.border,
              enabledBorder: theme.inputDecorationTheme.enabledBorder,
              focusedBorder: theme.inputDecorationTheme.focusedBorder,
              fillColor: theme.brightness == Brightness.light
                  ? appColors.background // Light background for light mode
                  : appColors.surfaceVariant, // Darker fill for dark mode
              filled: true,
            ),
          ),
          const SizedBox(height: app_theme.AppSpacing.l),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'expiryDate'.tr(),
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: app_theme.AppSpacing.xs),
                    TextFormField(
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        hintText: 'mmYY'.tr(),
                        border: theme.inputDecorationTheme.border,
                        enabledBorder: theme.inputDecorationTheme.enabledBorder,
                        focusedBorder: theme.inputDecorationTheme.focusedBorder,
                        fillColor: theme.brightness == Brightness.light
                            ? appColors.background
                            : appColors.surfaceVariant,
                        filled: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: app_theme.AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'cvcCvv'.tr(),
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: app_theme.AppSpacing.xs),
                    TextFormField(
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: '123'.tr(),
                        border: theme.inputDecorationTheme.border,
                        enabledBorder: theme.inputDecorationTheme.enabledBorder,
                        focusedBorder: theme.inputDecorationTheme.focusedBorder,
                        fillColor: theme.brightness == Brightness.light
                            ? appColors.background
                            : appColors.surfaceVariant,
                        filled: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: app_theme.AppSpacing.l),
          Text(
            'cardholderName'.tr(),
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: app_theme.AppSpacing.xs),
          TextFormField(
            keyboardType: TextInputType.name,
            decoration: InputDecoration(
              hintText: 'enterName'.tr(),
              border: theme.inputDecorationTheme.border,
              enabledBorder: theme.inputDecorationTheme.enabledBorder,
              focusedBorder: theme.inputDecorationTheme.focusedBorder,
              fillColor: theme.brightness == Brightness.light
                  ? appColors.background
                  : appColors.surfaceVariant,
              filled: true,
            ),
          ),
          const SizedBox(height: app_theme.AppSpacing.l),
          Row(
            children: [
              Checkbox(
                value: _savePaymentMethod,
                onChanged: (bool? newValue) {
                  setState(() {
                    _savePaymentMethod = newValue!;
                  });
                },
                activeColor: appColors.primary,
                checkColor: appColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: app_theme.AppBorderRadius.small,
                ),
                side: BorderSide(
                  color: appColors.textHint,
                  width: 1.5,
                ),
              ),
              Text(
                'savePaymentMethod'.tr(),
                style: textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: app_theme.AppSpacing.l),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: app_theme.AppSpacing.m,
              vertical: app_theme.AppSpacing.s,
            ),
            decoration: BoxDecoration(
              color: appColors.primary.withOpacity(0.1),
              borderRadius: app_theme.AppBorderRadius.medium,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock,
                  color: appColors.primary,
                  size: 20,
                ),
                const SizedBox(width: app_theme.AppSpacing.xs),
                Text(
                  'securePaymentInfo'.tr(),
                  style: textTheme.bodyMedium?.copyWith(
                    color: appColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}