import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // Import EasyLocalization
import 'package:project/core/theme/theme.dart'; // Import your theme file
import 'package:url_launcher/url_launcher.dart'; // For call action

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  final String mapImageUrl = 'https://i.imgur.com/2s4lV4Q.png'; // San Francisco map image

  // Example delivery boy number – ideally pass this from previous screen or API
  final String deliveryBoyPhone = '+911234567890';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: appColors.background,
      appBar: AppBar(
        backgroundColor: appColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            // Back navigation
            Navigator.of(context).pop();
            // If you are using go_router:
            // context.pop();
          },
        ),
        title: Column(
          children: [
            Text(
              'track_order_title'.tr(),
              style: textTheme.displaySmall?.copyWith(
                color: appColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '#ORD123456',
              style: textTheme.bodySmall?.copyWith(
                color: appColors.textSecondary,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: AppBorderRadius.large,
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: AppBorderRadius.large,
                            child: Image.network(
                              mapImageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.all(AppSpacing.m),
                              padding: const EdgeInsets.all(AppSpacing.m),
                              decoration: BoxDecoration(
                                color: appColors.surface,
                                borderRadius: AppBorderRadius.medium,
                                boxShadow: [
                                  BoxShadow(
                                    color: appColors.overlay.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.local_shipping, color: appColors.primary, size: 30),
                                  const SizedBox(width: AppSpacing.s),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'in_transit_pickup_status'.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: appColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'in_transit_pickup_details'.tr(args: ['2.3', '8']),
                                        style: textTheme.bodySmall?.copyWith(
                                          color: appColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.l),
                    Text(
                      'order_progress_title'.tr(),
                      style: textTheme.titleMedium?.copyWith(
                        color: appColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    _buildOrderStatus(
                      context,
                      'order_confirmed_status'.tr(),
                      'order_confirmed_time'.tr(),
                      isCompleted: true,
                    ),
                    _buildOrderStatus(
                      context,
                      'picked_up_status'.tr(),
                      'picked_up_time'.tr(),
                      isCompleted: true,
                    ),
                    _buildOrderStatus(
                      context,
                      'in_transit_status'.tr(),
                      'in_transit_estimated'.tr(args: ['11:15 AM']),
                      isActive: true,
                    ),
                    _buildOrderStatus(
                      context,
                      'out_for_delivery_status'.tr(),
                      'pending_status'.tr(),
                    ),
                    _buildOrderStatus(
                      context,
                      'delivered_status'.tr(),
                      'pending_status'.tr(),
                      isLast: true,
                    ),
                    const SizedBox(height: AppSpacing.l),
                  ],
                ),
              ),
            ),

            // Bottom button – fixed at bottom
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _callDeliveryBoy,
                icon: Icon(Icons.call, color: appColors.onPrimary),
                label: Text(
                  'call_delivery_boy_button'.tr(),
                  style: textTheme.labelLarge?.copyWith(color: appColors.onPrimary),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: appColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderRadius.circular,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Phone call handler
  Future<void> _callDeliveryBoy() async {
    final uri = Uri(scheme: 'tel', path: deliveryBoyPhone);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch dialer')),
        );
      }
    }
  }

  Widget _buildOrderStatus(
      BuildContext context,
      String title,
      String subtitle, {
        bool isCompleted = false,
        bool isActive = false,
        bool isLast = false,
      }) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: AppSpacing.l,
                height: AppSpacing.l,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? appColors.primary
                      : isActive
                      ? appColors.primary
                      : appColors.divider,
                  border: isActive
                      ? Border.all(color: appColors.primary, width: 2)
                      : null,
                ),
                child: isCompleted
                    ? Icon(Icons.check, color: appColors.onPrimary, size: AppSpacing.m)
                    : isActive
                    ? Center(
                  child: Container(
                    width: AppSpacing.xs + 2,
                    height: AppSpacing.xs + 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: appColors.onPrimary,
                    ),
                  ),
                )
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? appColors.primary : appColors.divider,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.m),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  color: isCompleted || isActive
                      ? appColors.textPrimary
                      : appColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: isCompleted || isActive
                      ? appColors.textSecondary
                      : appColors.textHint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
