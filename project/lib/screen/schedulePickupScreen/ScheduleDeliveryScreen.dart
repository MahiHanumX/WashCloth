import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart' as AppTheme; // Alias for your theme

class ScheduleDeliveryScreen extends StatefulWidget {
  const ScheduleDeliveryScreen({Key? key}) : super(key: key);

  @override
  State<ScheduleDeliveryScreen> createState() => _ScheduleDeliveryScreenState();
}

class _ScheduleDeliveryScreenState extends State<ScheduleDeliveryScreen> {
  int? _selectedDate;
  int? _selectedTimeSlotIndex;
  final TextEditingController _deliveryNotesController = TextEditingController();

  // Dummy data for time slots
  final List<Map<String, dynamic>> _timeSlots = [
    {'time': '10:00 AM - 12:00 PM', 'icon': Icons.wb_sunny_outlined},
    {'time': '12:00 PM - 2:00 PM', 'icon': Icons.lunch_dining_outlined},
    {'time': '2:00 PM - 4:00 PM', 'icon': Icons.auto_stories_outlined},
    {'time': '4:00 PM - 6:00 PM', 'icon': Icons.coffee_outlined},
    {'time': '6:00 PM - 8:00 PM', 'icon': Icons.dark_mode_outlined},
    {'time': '8:00 PM - 10:00 PM', 'icon': Icons.lock_clock_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.onPrimary),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'SCHEDULE DELIVERY'.tr(),
          style: textTheme.displaySmall?.copyWith(color: appColors.onPrimary),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.AppSpacing.m),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Step 6 of 6'.tr(),
                style: textTheme.bodyMedium?.copyWith(color: appColors.onPrimary.withOpacity(0.7)),
              ),
            ),
          ),
        ],
        backgroundColor: appColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDeliveryOptionCard(appColors, textTheme),
            const SizedBox(height: AppTheme.AppSpacing.l),
            _buildCalendar(appColors, textTheme),
            const SizedBox(height: AppTheme.AppSpacing.l),
            Text(
              'Select a time'.tr(),
              style: textTheme.headlineLarge?.copyWith(color: appColors.textPrimary),
            ),
            const SizedBox(height: AppTheme.AppSpacing.m),
            _buildTimeSlotsGrid(appColors, textTheme),
            const SizedBox(height: AppTheme.AppSpacing.l),
            Text(
              'DELIVERY NOTES'.tr(),
              style: textTheme.headlineLarge?.copyWith(color: appColors.textPrimary),
            ),
            const SizedBox(height: AppTheme.AppSpacing.m),
            _buildDeliveryNotesInput(appColors, textTheme),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
        child: ElevatedButton(
          onPressed: () {
            context.go("/order-summary");
          },
          child: Text('REVIEW ORDER'.tr()),
          style: theme.elevatedButtonTheme.style,
        ),
      ),
    );
  }

  Widget _buildDeliveryOptionCard(AppTheme.AppColors appColors, TextTheme textTheme) {
    return Card(
      color: appColors.surface,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: AppTheme.AppBorderRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.AppSpacing.s),
              decoration: BoxDecoration(
                color: appColors.primary.withOpacity(0.1),
                borderRadius: AppTheme.AppBorderRadius.small,
              ),
              child: Icon(Icons.delivery_dining, color: appColors.primary, size: 28),
            ),
            const SizedBox(width: AppTheme.AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Standard: 3–5 days | Express: 24 hours (+ ₹49)'.tr(),
                    style: textTheme.titleMedium?.copyWith(color: appColors.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar(AppTheme.AppColors appColors, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: AppTheme.AppBorderRadius.large,
        boxShadow: [
          BoxShadow(
            color: appColors.textPrimary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, size: 18, color: appColors.textSecondary),
                onPressed: () {},
              ),
              Text(
                'October 2024'.tr(),
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: appColors.textPrimary),
              ),
              IconButton(
                icon: Icon(Icons.arrow_forward_ios, size: 18, color: appColors.textSecondary),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: AppTheme.AppSpacing.m),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
              mainAxisSpacing: AppTheme.AppSpacing.xs,
              crossAxisSpacing: AppTheme.AppSpacing.xs,
            ),
            itemCount: 35, // 5 weeks * 7 days
            itemBuilder: (context, index) {
              final daysOfWeek = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
              if (index < 7) {
                return Center(
                  child: Text(
                    daysOfWeek[index].tr(),
                    style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
                  ),
                );
              }

              final day = index - 6; // Adjust for days of week header
              // For October 2024, 1st is on Tuesday, so days 1-3 are empty placeholders
              if (day < 1 || day > 31) {
                return const SizedBox.shrink();
              }

              bool isToday = (day == 5); // Example: day 5 is selected today
              bool isSelected = (_selectedDate == day);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = day;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? appColors.primary
                        : (isToday ? appColors.primary.withOpacity(0.1) : Colors.transparent),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: textTheme.bodyMedium?.copyWith(
                        color: isSelected ? appColors.onPrimary : appColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotsGrid(AppTheme.AppColors appColors, TextTheme textTheme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        mainAxisSpacing: AppTheme.AppSpacing.m,
        crossAxisSpacing: AppTheme.AppSpacing.m,
      ),
      itemCount: _timeSlots.length,
      itemBuilder: (context, index) {
        final slot = _timeSlots[index];
        bool isSelected = (_selectedTimeSlotIndex == index);

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedTimeSlotIndex = index;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? appColors.primary : appColors.surface,
              borderRadius: AppTheme.AppBorderRadius.large,
              border: Border.all(
                color: isSelected ? appColors.primary : appColors.borderDefault,
                width: 1.5,
              ),
              boxShadow: isSelected
                  ? [
                BoxShadow(
                  color: appColors.primary.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
                  : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: isSelected ? appColors.onPrimary.withOpacity(0.2) : appColors.primary.withOpacity(0.1),
                    borderRadius: AppTheme.AppBorderRadius.small,
                  ),
                  child: Icon(
                    slot['icon'] as IconData,
                    color: isSelected ? appColors.onPrimary : appColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.AppSpacing.s),
                Text(
                  slot['time'].tr(),
                  style: textTheme.titleSmall?.copyWith(
                    color: isSelected ? appColors.onPrimary : appColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeliveryNotesInput(AppTheme.AppColors appColors, TextTheme textTheme) {
    return TextField(
      controller: _deliveryNotesController,
      maxLines: 5,
      decoration: InputDecoration(
        hintText: 'Any special instructions for delivery?'.tr(),
        hintStyle: textTheme.bodyMedium?.copyWith(color: appColors.textHint),
        filled: true,
        fillColor: appColors.surface,
        border: OutlineInputBorder(
          borderRadius: AppTheme.AppBorderRadius.large,
          borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppTheme.AppBorderRadius.large,
          borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppTheme.AppBorderRadius.large,
          borderSide: BorderSide(color: appColors.primary, width: 2.0),
        ),
        contentPadding: const EdgeInsets.all(AppTheme.AppSpacing.m),
      ),
      style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
    );
  }
}