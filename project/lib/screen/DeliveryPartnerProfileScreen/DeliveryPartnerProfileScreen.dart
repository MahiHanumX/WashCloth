import 'package:flutter/material.dart';
import 'package:project/core/theme/theme.dart'; // Import your theme file

class DeliveryPartnerProfileScreen extends StatefulWidget {
  const DeliveryPartnerProfileScreen({Key? key}) : super(key: key);

  @override
  State<DeliveryPartnerProfileScreen> createState() => _DeliveryPartnerProfileScreenState();
}

class _DeliveryPartnerProfileScreenState extends State<DeliveryPartnerProfileScreen> {
  bool _isPartnerDetailsExpanded = true;
  bool _isVehicleDetailsExpanded = true;
  bool _isRatingsExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.onPrimary),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: Text(
          'DELIVERY PARTNER',
          style: textTheme.titleMedium?.copyWith(color: appColors.onPrimary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildTopProfileSection(context, appColors, textTheme),
            AppSpacing.l.verticalSpacer, // Space between sections
            _buildPartnerDetails(context, appColors, textTheme),
            AppSpacing.m.verticalSpacer,
            _buildVehicleDetails(context, appColors, textTheme),
            AppSpacing.m.verticalSpacer,
            _buildRatingsSection(context, appColors, textTheme),
            AppSpacing.xl.verticalSpacer,
            _buildSafetyMessage(context, appColors, textTheme),
            AppSpacing.xl.verticalSpacer,
          ],
        ),
      ),
    );
  }

  Widget _buildTopProfileSection(BuildContext context, AppColors appColors, TextTheme textTheme) {
    return Container(
      color: appColors.primary,
      padding: EdgeInsets.only(bottom: AppSpacing.xxl), // Space for the profile image
      child: Column(
        children: [
          Transform.translate(
            offset: Offset(0, 0), // Adjust to align with the top of the blue background
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: appColors.surface, // Background for image
                  border: Border.all(color: appColors.onPrimary, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://via.placeholder.com/150', // Replace with actual image URL
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.person,
                      size: 60,
                      color: appColors.textHint,
                    ),
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.s.verticalSpacer,
          Text(
            'Rajesh Kumar',
            style: textTheme.displayMedium?.copyWith(color: appColors.onPrimary),
          ),
          AppSpacing.xxs.verticalSpacer,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, color: appColors.warning, size: 18),
              AppSpacing.xxs.horizontalSpacer,
              Text(
                '4.9 | 500+ deliveries',
                style: textTheme.bodyMedium?.copyWith(color: appColors.onPrimary),
              ),
            ],
          ),
          AppSpacing.xxs.verticalSpacer,
          Text(
            'Red Scooter • ABC 1234',
            style: textTheme.bodySmall?.copyWith(color: appColors.onPrimary.withOpacity(0.8)),
          ),
          AppSpacing.m.verticalSpacer,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Handle call action
                    },
                    icon: Icon(Icons.call, color: appColors.onPrimary),
                    label: Text('CALL', style: textTheme.labelLarge),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appColors.primaryDark,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.medium),
                      elevation: 0,
                    ),
                  ),
                ),
                AppSpacing.m.horizontalSpacer,
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Handle message action
                    },
                    icon: Icon(Icons.message, color: appColors.onSecondary),
                    label: Text('MESSAGE', style: textTheme.labelLarge),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appColors.secondary,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.medium),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.m.verticalSpacer, // Padding below buttons
        ],
      ),
    );
  }

  Widget _buildPartnerDetails(BuildContext context, AppColors appColors, TextTheme textTheme) {
    return _buildExpandableSection(
      context: context,
      appColors: appColors,
      textTheme: textTheme,
      title: 'PARTNER DETAILS',
      isExpanded: _isPartnerDetailsExpanded,
      onTap: () {
        setState(() {
          _isPartnerDetailsExpanded = !_isPartnerDetailsExpanded;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(
            context,
            appColors,
            textTheme,
            'Phone:',
            '+91 98*** **123',
          ),
          AppSpacing.xxs.verticalSpacer,
          _buildDetailRow(
            context,
            appColors,
            textTheme,
            'Email:',
            'raj***@example.com',
          ),
          AppSpacing.xxs.verticalSpacer,
          _buildDetailRow(
            context,
            appColors,
            textTheme,
            'License:',
            'Verified',
            valueColor: appColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDetails(BuildContext context, AppColors appColors, TextTheme textTheme) {
    return _buildExpandableSection(
      context: context,
      appColors: appColors,
      textTheme: textTheme,
      title: 'VEHICLE DETAILS',
      isExpanded: _isVehicleDetailsExpanded,
      onTap: () {
        setState(() {
          _isVehicleDetailsExpanded = !_isVehicleDetailsExpanded;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(context, appColors, textTheme, 'Type:', 'Scooter'),
          AppSpacing.xxs.verticalSpacer,
          _buildDetailRow(context, appColors, textTheme, 'Model:', 'Honda Activa'),
          AppSpacing.xxs.verticalSpacer,
          _buildDetailRow(context, appColors, textTheme, 'Plate No:', 'ABC 1234'),
        ],
      ),
    );
  }

  Widget _buildRatingsSection(BuildContext context, AppColors appColors, TextTheme textTheme) {
    return _buildExpandableSection(
      context: context,
      appColors: appColors,
      textTheme: textTheme,
      title: 'RATINGS',
      isExpanded: _isRatingsExpanded,
      onTap: () {
        setState(() {
          _isRatingsExpanded = !_isRatingsExpanded;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Reviews', style: textTheme.titleSmall),
          AppSpacing.s.verticalSpacer,
          _buildReview(context, appColors, textTheme, 5, 'Professional and on time!'),
          AppSpacing.m.verticalSpacer,
          _buildReview(context, appColors, textTheme, 5, 'Great service, handled items with care.'),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required BuildContext context,
    required AppColors appColors,
    required TextTheme textTheme,
    required String title,
    required bool isExpanded,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: AppBorderRadius.medium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xxs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: textTheme.labelSmall?.copyWith(
                      color: appColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: appColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.s, AppSpacing.m, AppSpacing.s),
              child: child,
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
      BuildContext context,
      AppColors appColors,
      TextTheme textTheme,
      String label,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: appColors.textSecondary,
          ),
        ),
        AppSpacing.xxs.horizontalSpacer,
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            color: valueColor ?? appColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildReview(
      BuildContext context,
      AppColors appColors,
      TextTheme textTheme,
      int stars,
      String reviewText,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (index) {
            return Icon(
              index < stars ? Icons.star : Icons.star_border,
              color: appColors.warning,
              size: 18,
            );
          }),
        ),
        AppSpacing.xxs.verticalSpacer,
        Text(
          reviewText,
          style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildSafetyMessage(BuildContext context, AppColors appColors, TextTheme textTheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.warning.withOpacity(0.1), // Light amber background
        borderRadius: AppBorderRadius.large,
        border: Border.all(color: appColors.warning, width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: appColors.warning, size: 24),
          AppSpacing.m.horizontalSpacer,
          Expanded(
            child: Text(
              'Your safety is our priority. All partners are verified and insured.',
              style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// Extensions for spacing
extension SpacingUtils on double {
  Widget get verticalSpacer => SizedBox(height: this);
  Widget get horizontalSpacer => SizedBox(width: this);
}