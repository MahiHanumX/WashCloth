import 'package:flutter/material.dart';
import 'package:project/core/theme/theme.dart'; // Assuming your theme.dart is in project/core/theme
import 'package:easy_localization/easy_localization.dart'; // Import easy_localization

class EnableLocationScreen extends StatefulWidget {
  const EnableLocationScreen({super.key});

  @override
  State<EnableLocationScreen> createState() => _EnableLocationScreenState();
}

class _EnableLocationScreenState extends State<EnableLocationScreen> {
  final bool _showServicesNearLocation = true;
  final bool _enableAccurateOrderTracking = true;
  final bool _realtimeDeliveryUpdates = true;
  final bool _betterServiceRecommendations = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: appColors.background,
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              const Spacer(flex: 2), // Pushes content down
              _buildLocationIcon(appColors),
              const SizedBox(height: AppSpacing.l),
              Text(
                'ENABLE LOCATION SERVICES'.tr(), // Localized
                textAlign: TextAlign.center,
                style: textTheme.displayMedium?.copyWith(
                  color: appColors.textPrimary,
                  fontWeight: FontWeight.w700, // Matching the bold look
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                child: Text(
                  'We need access to your location to show nearby services, enable accurate delivery tracking, and provide better recommendations.'.tr(), // Localized
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: appColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl), // More space before list
              _buildFeatureList(appColors, textTheme),
              const Spacer(flex: 3), // Pushes buttons to bottom
              _buildAllowAccessButton(context, appColors, textTheme),
              const SizedBox(height: AppSpacing.m),
              _buildChooseManuallyButton(context, appColors, textTheme),
              const Spacer(), // Small space at the very bottom
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationIcon(AppColors appColors) {
    return Container(
      width: 120, // Adjust size as needed
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            appColors.primary,
            appColors.secondary, // Uses primary and secondary for gradient
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: appColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        Icons.location_on,
        color: appColors.onPrimary, // White icon
        size: 60, // Adjust icon size
      ),
    );
  }

  Widget _buildFeatureList(AppColors appColors, TextTheme textTheme) {
    return Column(
      children: [
        _buildFeatureItem(
          appColors,
          textTheme,
          'Show services near your location'.tr(), // Localized
          _showServicesNearLocation,
        ),
        const SizedBox(height: AppSpacing.xs),
        _buildFeatureItem(
          appColors,
          textTheme,
          'Enable accurate order tracking'.tr(), // Localized
          _enableAccurateOrderTracking,
        ),
        const SizedBox(height: AppSpacing.xs),
        _buildFeatureItem(
          appColors,
          textTheme,
          'Real-time delivery updates'.tr(), // Localized
          _realtimeDeliveryUpdates,
        ),
        const SizedBox(height: AppSpacing.xs),
        _buildFeatureItem(
          appColors,
          textTheme,
          'Better service recommendations'.tr(), // Localized
          _betterServiceRecommendations,
        ),
      ],
    );
  }

  Widget _buildFeatureItem(
      AppColors appColors, TextTheme textTheme, String text, bool isChecked) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          isChecked ? Icons.check_box : Icons.check_box_outline_blank,
          color: isChecked ? appColors.secondary : appColors.textHint,
          size: 24,
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: appColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllowAccessButton(
      BuildContext context, AppColors appColors, TextTheme textTheme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Implement logic for allowing location access
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('ALLOW ACCESS'.tr(), style: textTheme.bodyMedium?.copyWith(color: appColors.onPrimary))), // Localized
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: appColors.primary, // Primary blue button
          foregroundColor: appColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.extraLarge, // 12dp radius
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m), // 16dp vertical padding
          elevation: 3,
        ),
        child: Text(
          'ALLOW ACCESS'.tr(), // Localized
          style: textTheme.labelLarge?.copyWith(
            color: appColors.onPrimary, // White text
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildChooseManuallyButton(
      BuildContext context, AppColors appColors, TextTheme textTheme) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          // TODO: Implement logic for choosing location manually
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('CHOOSE MANUALLY'.tr(), style: textTheme.bodyMedium?.copyWith(color: appColors.onPrimary))), // Localized
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: appColors.primary, // Primary blue text
          side: BorderSide(color: appColors.primary, width: 1.5), // Primary blue border
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.extraLarge, // 12dp radius
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m), // 16dp vertical padding
        ),
        child: Text(
          'CHOOSE MANUALLY'.tr(), // Localized
          style: textTheme.labelLarge?.copyWith(
            color: appColors.primary, // Primary blue text
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}