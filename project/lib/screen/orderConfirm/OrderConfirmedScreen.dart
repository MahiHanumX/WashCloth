import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

class OrderConfirmedScreen extends StatefulWidget {
  const OrderConfirmedScreen({Key? key}) : super(key: key);

  @override
  State<OrderConfirmedScreen> createState() => _OrderConfirmedScreenState();
}

class _OrderConfirmedScreenState extends State<OrderConfirmedScreen> {
  bool _isOrderSummaryExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'order_confirmed.title'.tr(),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        toolbarHeight: 56.0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Confirmed Button
            Center(
              child: ElevatedButton.icon(
                onPressed: null, // Disabled
                icon: const Icon(Icons.check_circle_outline, size: 28),
                label: Text(
                  'order_confirmed.confirmed_button'.tr(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF66BB6A), // A specific shade of green
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Order Number Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'order_confirmed.order_number_label'.tr().toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#ORD123456', // This would ideally be dynamic
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 20),
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                        onPressed: () {
                          // TODO: Implement copy functionality
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('order_confirmed.copied'.tr())),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Pickup and Delivery Schedule
            _buildScheduleItem(
              context,
              icon: Icons.location_on_outlined,
              title: 'order_confirmed.pickup_scheduled_title'.tr(),
              subtitle: 'order_confirmed.pickup_time'.tr(),
            ),
            const SizedBox(height: 16),
            _buildScheduleItem(
              context,
              icon: Icons.card_travel,
              title: 'order_confirmed.delivery_scheduled_title'.tr(),
              subtitle: 'order_confirmed.delivery_time'.tr(),
            ),
            const SizedBox(height: 24),

            // What's Next Section
            Text(
              'order_confirmed.whats_next_label'.tr().toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 16),
            _buildWhatNextItem(
              context,
              icon: Icons.call_outlined,
              text: 'order_confirmed.receive_call'.tr(),
            ),
            _buildWhatNextItem(
              context,
              icon: Icons.delivery_dining,
              text: 'order_confirmed.executive_arrive'.tr(),
            ),
            _buildWhatNextItem(
              context,
              icon: Icons.track_changes_outlined,
              text: 'order_confirmed.track_order'.tr(),
            ),
            _buildWhatNextItem(
              context,
              icon: Icons.shopping_bag_outlined,
              text: 'order_confirmed.receive_items'.tr(),
            ),
            const SizedBox(height: 24),

            // Order Summary Section
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ExpansionTile(
                initiallyExpanded: _isOrderSummaryExpanded,
                onExpansionChanged: (bool expanded) {
                  setState(() {
                    _isOrderSummaryExpanded = expanded;
                  });
                },
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  'order_confirmed.order_summary_label'.tr().toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                    letterSpacing: 1.0,
                  ),
                ),
                trailing: Icon(
                  _isOrderSummaryExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummaryRow(
                          context,
                          'order_confirmed.items_description'.tr(),
                          'order_confirmed.items_price'.tr(),
                        ),
                        const SizedBox(height: 8),
                        _buildSummaryRow(
                          context,
                          'order_confirmed.additional_charges_label'.tr(),
                          'order_confirmed.additional_charges_price'.tr(),
                        ),
                        const Divider(height: 24, thickness: 1),
                        _buildSummaryRow(
                          context,
                          'order_confirmed.total_label'.tr(),
                          'order_confirmed.total_price'.tr(),
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.go('/track-order');
                  // TODO: Navigate to track order screen
                },
                style: theme.elevatedButtonTheme.style?.copyWith(
                  backgroundColor: MaterialStateProperty.all(theme.colorScheme.primary),
                  foregroundColor: MaterialStateProperty.all(theme.colorScheme.onPrimary),
                  padding: MaterialStateProperty.all(const EdgeInsets.symmetric(vertical: 16)),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  textStyle: MaterialStateProperty.all(
                    theme.textTheme.labelLarge?.copyWith(fontSize: 18),
                  ),
                ),
                child: Text('order_confirmed.track_order_button'.tr()),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  context.go('/home');
                },
                style: theme.outlinedButtonTheme.style?.copyWith(
                  foregroundColor: MaterialStateProperty.all(theme.colorScheme.primary),
                  padding: MaterialStateProperty.all(const EdgeInsets.symmetric(vertical: 16)),
                  side: MaterialStateProperty.all(
                    BorderSide(color: theme.colorScheme.primary, width: 2),
                  ),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  textStyle: MaterialStateProperty.all(
                    theme.textTheme.labelLarge?.copyWith(fontSize: 18),
                  ),
                ),
                child: Text('order_confirmed.continue_shopping_button'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
      }) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.onSurface.withOpacity(0.7), size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWhatNextItem(
      BuildContext context, {
        required IconData icon,
        required String text,
      }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.onSurface.withOpacity(0.7), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
      BuildContext context,
      String label,
      String value, {
        bool isTotal = false,
      }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          )
              : theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        Text(
          value,
          style: isTotal
              ? theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          )
              : theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}