import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart' as AppTheme; // Assuming theme.dart is in project/core/theme

class MyWalletScreen extends StatefulWidget {
  const MyWalletScreen({Key? key}) : super(key: key);

  @override
  State<MyWalletScreen> createState() => _MyWalletScreenState();
}

class _MyWalletScreenState extends State<MyWalletScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppTheme.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appColors.background, // Match screen background for seamless look
        foregroundColor: appColors.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: Text(
          'my_wallet_title'.tr(),
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600, // SemiBold for app bar titles
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Wallet Balance Card
          Padding(
            padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.AppSpacing.l),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: AppTheme.AppBorderRadius.xxl, // 16dp
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'available_balance'.tr(),
                        style: textTheme.bodySmall?.copyWith(
                          color: appColors.onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: AppTheme.AppSpacing.xs),
                      Text(
                        '₹1,250', // Replace with dynamic balance
                        style: textTheme.displayLarge?.copyWith(
                          color: appColors.onPrimary,
                          fontSize: 32.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // Handle Add Money button press
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appColors.onPrimary, // White background
                      foregroundColor: appColors.primary, // Blue text
                      minimumSize: const Size(120, 48), // Slightly smaller than default
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.l),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppTheme.AppBorderRadius.extraLarge, // 12dp
                      ),
                      textStyle: textTheme.labelLarge?.copyWith(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                      ),
                      elevation: 0, // No elevation for this button
                    ),
                    child: Text('add_money_button'.tr()),
                  ),
                ],
              ),
            ),
          ),
          // Tab Bar
          Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: appColors.primary,
              unselectedLabelColor: appColors.textSecondary,
              indicatorColor: appColors.primary,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              unselectedLabelStyle: textTheme.titleMedium,
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.m),
              tabs: [
                Tab(text: 'tab_active'.tr()),
                Tab(text: 'tab_all'.tr()),
                Tab(text: 'tab_earned'.tr()),
                Tab(text: 'tab_spent'.tr()),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.AppSpacing.m),
          // Transactions Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.m),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'transactions_title'.tr(),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: appColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.AppSpacing.s),
          // Transaction List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionList(appColors, textTheme),
                Center(child: Text('All Transactions', style: textTheme.bodyLarge)),
                Center(child: Text('Earned Transactions', style: textTheme.bodyLarge)),
                Center(child: Text('Spent Transactions', style: textTheme.bodyLarge)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(AppTheme.AppColors appColors, TextTheme textTheme) {
    List<Map<String, dynamic>> transactions = [
      {
        'icon': Icons.shopping_cart_outlined,
        'title': 'Order #ORD123',
        'date': 'Aug 12, 2024',
        'amount': '-₹250',
        'status': 'Completed',
        'statusColor': appColors.success,
      },
      {
        'icon': Icons.credit_card_outlined,
        'title': 'Added via Card',
        'date': 'Aug 11, 2024',
        'amount': '+₹500',
        'status': 'Completed',
        'statusColor': appColors.success,
      },
      {
        'icon': Icons.emoji_events_outlined,
        'title': 'Referral bonus',
        'date': 'Aug 10, 2024',
        'amount': '+₹100',
        'status': null, // No status badge for this
        'statusColor': null,
      },
      {
        'icon': Icons.refresh_outlined,
        'title': 'Refund #ORD121',
        'date': 'Aug 09, 2024',
        'amount': '+₹180',
        'status': 'Pending',
        'statusColor': appColors.warning,
      },
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.m),
        child: Column(
          children: [
            ...transactions.map((transaction) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.AppSpacing.s),
                child: TransactionItem(
                  icon: transaction['icon'],
                  title: transaction['title'].tr(),
                  date: transaction['date'].tr(),
                  amount: transaction['amount'],
                  status: transaction['status'] != null ? transaction['status'].tr() : null,
                  statusColor: transaction['statusColor'],
                ),
              );
            }).toList(),
            const SizedBox(height: AppTheme.AppSpacing.l),
            Text(
              'no_more_transactions'.tr(),
              style: textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
            ),
            const SizedBox(height: AppTheme.AppSpacing.l),
          ],
        ),
      ),
    );
  }
}

class TransactionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String date;
  final String amount;
  final String? status;
  final Color? statusColor;

  const TransactionItem({
    Key? key,
    required this.icon,
    required this.title,
    required this.date,
    required this.amount,
    this.status,
    this.statusColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppTheme.AppColors appColors = Theme.of(context).appColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: AppTheme.AppBorderRadius.large, // 10dp
        boxShadow: [
          BoxShadow(
            color: appColors.textHint.withOpacity(0.05), // Subtle shadow
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: appColors.background,
              borderRadius: AppTheme.AppBorderRadius.medium, // 8dp
            ),
            child: Icon(icon, color: appColors.primary, size: 24),
          ),
          const SizedBox(width: AppTheme.AppSpacing.m),
          // Title and Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: appColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppTheme.AppSpacing.xxs),
                Text(
                  date,
                  style: textTheme.bodySmall?.copyWith(
                    color: appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Amount and Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: amount.startsWith('+') ? appColors.success : appColors.error,
                ),
              ),
              if (status != null) ...[
                const SizedBox(height: AppTheme.AppSpacing.xxs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.AppSpacing.xs,
                    vertical: AppTheme.AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor?.withOpacity(0.15),
                    borderRadius: AppTheme.AppBorderRadius.small, // 4dp
                  ),
                  child: Text(
                    status!,
                    style: textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
