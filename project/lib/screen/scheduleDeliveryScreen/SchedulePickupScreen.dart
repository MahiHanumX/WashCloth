import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart' as AppThemeData; // Alias to avoid name clashes

class SchedulePickupScreen extends StatefulWidget {
  const SchedulePickupScreen({Key? key}) : super(key: key);

  @override
  State<SchedulePickupScreen> createState() => _SchedulePickupScreenState();
}

class _SchedulePickupScreenState extends State<SchedulePickupScreen> {
  DateTime _selectedDate = DateTime(2024, 10, 15); // Initial selected date
  final int _currentStep = 5;
  final int _totalSteps = 6;

  String? _selectedTimeRange;

  @override
  void initState() {
    super.initState();
    _selectedTimeRange = '08:00 AM - 11:00 AM';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final monthYearLabel = DateFormat.yMMMM(context.locale.toString()).format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            // Handle back button press
            Navigator.of(context).maybePop();
          },
        ),
        title: Text(
          'schedule_pickup'.tr(),
          style: textTheme.titleMedium?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppThemeData.AppSpacing.m),
            child: Center(
              child: Text(
                'step_of'.tr(args: [_currentStep.toString(), _totalSteps.toString()]),
                style: textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppThemeData.AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Calendar Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, size: 16, color: appColors.textPrimary),
                        onPressed: () {
                          setState(() {
                            // Move to previous month, set day to 1 to avoid invalid dates
                            _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
                          });
                        },
                      ),
                      Text(
                        monthYearLabel,
                        style: textTheme.titleMedium?.copyWith(
                          color: appColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.arrow_forward_ios, size: 16, color: appColors.textPrimary),
                        onPressed: () {
                          setState(() {
                            // Move to next month, set day to 1 to avoid invalid dates
                            _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppThemeData.AppSpacing.m),

                  // Days of the week header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDayOfWeekHeader('sunday'.tr(), textTheme, appColors),
                      _buildDayOfWeekHeader('monday'.tr(), textTheme, appColors),
                      _buildDayOfWeekHeader('tuesday'.tr(), textTheme, appColors),
                      _buildDayOfWeekHeader('wednesday'.tr(), textTheme, appColors),
                      _buildDayOfWeekHeader('thursday'.tr(), textTheme, appColors),
                      _buildDayOfWeekHeader('friday'.tr(), textTheme, appColors),
                      _buildDayOfWeekHeader('saturday'.tr(), textTheme, appColors),
                    ],
                  ),
                  const SizedBox(height: AppThemeData.AppSpacing.s),

                  // Calendar Grid
                  _buildCalendarGrid(context, theme),
                  const SizedBox(height: AppThemeData.AppSpacing.l),

                  // Selected Date Display
                  Text(
                    'selected_date'.tr(
                      namedArgs: {
                        'dayOfWeek': DateFormat('EEEE', context.locale.toString()).format(_selectedDate),
                        'month': DateFormat('MMMM', context.locale.toString()).format(_selectedDate),
                        'day': DateFormat('d').format(_selectedDate),
                        'year': DateFormat('yyyy').format(_selectedDate),
                      },
                    ),
                    style: textTheme.bodyMedium?.copyWith(
                      color: appColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppThemeData.AppSpacing.l),

                  // Available Time Slots Header
                  Text(
                    'available_time_slots'.tr(),
                    style: textTheme.titleSmall?.copyWith(
                      color: appColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppThemeData.AppSpacing.m),

                  // Time Slots Grid
                  _buildTimeSlotsGrid(context),
                ],
              ),
            ),
          ),
          // Continue Button
          Padding(
            padding: const EdgeInsets.all(AppThemeData.AppSpacing.m),
            child: ElevatedButton(
              onPressed: () {
                // Handle continue button press with selected date and time
                // Example: print('Selected: $_selectedDate / $_selectedTimeRange');
                context.go('/schedule-delivery');
              },
              style: theme.elevatedButtonTheme.style?.copyWith(
                minimumSize: MaterialStateProperty.all(const Size(double.infinity, 52)), // Full width
              ),
              child: Text('continue'.tr()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayOfWeekHeader(String day, TextTheme textTheme, AppThemeData.AppColors appColors) {
    return SizedBox(
      width: 30, // Fixed width for alignment
      child: Text(
        day.substring(0, 2), // 'Su', 'Mo', etc.
        textAlign: TextAlign.center,
        style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
      ),
    );
  }

  Widget _buildCalendarGrid(BuildContext context, ThemeData theme) {
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final List<Widget> dayWidgets = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstDayOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final daysInMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    final firstWeekday = firstDayOfMonth.weekday; // Monday = 1, Sunday = 7
    // We want Sunday-based calendar: Sunday = 0, Monday = 1, ..., Saturday = 6
    final int offset = firstWeekday % 7; // Sunday(7) -> 0, Monday(1) -> 1, etc.

    // Add empty cells for the start of the week
    for (int i = 0; i < offset; i++) {
      dayWidgets.add(const SizedBox(width: 40, height: 40));
    }

    // Add actual days
    for (int day = 1; day <= daysInMonth; day++) {
      final currentDate = DateTime(_selectedDate.year, _selectedDate.month, day);
      final isSelected = _selectedDate.year == currentDate.year &&
          _selectedDate.month == currentDate.month &&
          _selectedDate.day == currentDate.day;

      final isToday = currentDate.year == now.year &&
          currentDate.month == now.month &&
          currentDate.day == now.day;

      final isPast = currentDate.isBefore(today);

      Color textColor = appColors.textPrimary;
      Color backgroundColor = Colors.transparent;
      Border? border;

      if (isPast) {
        textColor = appColors.textHint;
      } else if (isSelected) {
        backgroundColor = appColors.primary;
        textColor = appColors.onPrimary;
      } else if (isToday) {
        border = Border.all(color: appColors.primary, width: 2);
      }

      dayWidgets.add(
        GestureDetector(
          onTap: isPast
              ? null
              : () {
            setState(() {
              _selectedDate = currentDate;
            });
          },
          child: Container(
            width: 40,
            height: 40,
            margin: const EdgeInsets.all(AppThemeData.AppSpacing.xxs),
            decoration: BoxDecoration(
              color: backgroundColor,
              // Use whatever radius your theme defines, adjust if needed
              borderRadius: AppThemeData.AppBorderRadius.large,
              border: border,
            ),
            alignment: Alignment.center,
            child: Text(
              day.toString(),
              style: textTheme.bodyMedium?.copyWith(
                color: textColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
      ),
      itemCount: dayWidgets.length,
      itemBuilder: (context, index) => dayWidgets[index],
    );
  }

  Widget _buildTimeSlotsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: AppThemeData.AppSpacing.s,
      mainAxisSpacing: AppThemeData.AppSpacing.s,
      childAspectRatio: 2.2, // Adjust as needed for aspect ratio
      children: [
        _buildTimeSlotCard(
          context,
          '08:00 AM - 11:00 AM',
          'slots_left'.tr(args: ['3']), // 3 slots left
          icon: Icons.flash_on,
          isSelected: _selectedTimeRange == '08:00 AM - 11:00 AM',
        ),
        _buildTimeSlotCard(
          context,
          '11:00 AM - 02:00 PM',
          'slots_left'.tr(args: ['3']),
          isSelected: _selectedTimeRange == '11:00 AM - 02:00 PM',
        ),
        _buildTimeSlotCard(
          context,
          '02:00 PM - 05:00 PM',
          'fully_booked'.tr(),
          isBooked: true,
          isSelected: _selectedTimeRange == '02:00 PM - 05:00 PM',
        ),
        _buildTimeSlotCard(
          context,
          '05:00 PM - 08:00 PM',
          'slots_left'.tr(args: ['8']),
          isSelected: _selectedTimeRange == '05:00 PM - 08:00 PM',
        ),
        _buildTimeSlotCard(
          context,
          '08:00 PM - 11:00 PM',
          'slots_left'.tr(args: ['6']),
          isSelected: _selectedTimeRange == '08:00 PM - 11:00 PM',
        ),
        _buildTimeSlotCard(
          context,
          'next_day'.tr(),
          '08:00 ${'am'.tr()}',
          subLabel: 'slots_left'.tr(args: ['10']),
          isNextDay: true,
          isSelected: _selectedTimeRange == 'next_day',
        ),
      ],
    );
  }

  Widget _buildTimeSlotCard(
      BuildContext context,
      String timeRange,
      String slotsInfo, {
        IconData? icon,
        bool isSelected = false,
        bool isBooked = false,
        bool isNextDay = false,
        String? subLabel,
      }) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    Color backgroundColor = isBooked
        ? appColors.error.withOpacity(0.1) // Light red for fully booked
        : isSelected
        ? appColors.primary // Primary for selected
        : appColors.surface; // Default for available

    Color textColor = isSelected ? appColors.onPrimary : appColors.textPrimary;
    Color subTextColor = isSelected ? appColors.onPrimary.withOpacity(0.7) : appColors.textSecondary;
    Color iconColor = isSelected ? appColors.onPrimary : appColors.warning; // Flash icon color

    Border? border = isSelected
        ? Border.all(color: appColors.primary, width: 2) // Selected border
        : isBooked
        ? Border.all(color: appColors.error, width: 1) // Booked border
        : Border.all(color: appColors.borderDefault, width: 1); // Default border

    return GestureDetector(
      onTap: isBooked
          ? null
          : () {
        setState(() {
          // For "next day" card, use a logical key
          _selectedTimeRange = isNextDay ? 'next_day' : timeRange;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppThemeData.AppBorderRadius.large,
          border: border,
        ),
        padding: const EdgeInsets.all(AppThemeData.AppSpacing.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: iconColor),
                  const SizedBox(width: AppThemeData.AppSpacing.xxs),
                ],
                Expanded(
                  child: Text(
                    timeRange,
                    style: textTheme.titleSmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppThemeData.AppSpacing.xxs),
            if (isNextDay && subLabel != null) ...[
              Text(
                slotsInfo, // '08:00 AM' part for Next Day
                style: textTheme.bodySmall?.copyWith(color: subTextColor),
              ),
              Text(
                subLabel, // '10 slots left' part for Next Day
                style: textTheme.bodySmall?.copyWith(color: subTextColor),
              ),
            ] else ...[
              Text(
                slotsInfo,
                style: textTheme.bodySmall?.copyWith(color: subTextColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
