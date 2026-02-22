import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart'; // Assuming your theme file is here

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _selectedSortOption = 'recent'; // Default sort option

  // Dummy transaction data
  final List<Transaction> _transactions = [
    Transaction(
        id: '12345',
        type: TransactionType.order,
        time: '10:30 AM',
        amount: -25.00),
    Transaction(
        id: '67890',
        type: TransactionType.pickup,
        time: '11:45 AM',
        amount: 15.00),
    Transaction(
        id: '11223',
        type: TransactionType.delivery,
        time: '12:30 PM',
        amount: -10.00),
    Transaction(
        id: '33445',
        type: TransactionType.order,
        time: '1:15 PM',
        amount: -30.00),
    Transaction(
        id: '55667',
        type: TransactionType.pickup,
        time: '2:00 PM',
        amount: 20.00),
    Transaction(
        id: '77889',
        type: TransactionType.delivery,
        time: '2:45 PM',
        amount: -15.00),
    Transaction(
        id: '99001',
        type: TransactionType.order,
        time: '3:30 PM',
        amount: -20.00),
    Transaction(
        id: '11223',
        type: TransactionType.pickup,
        time: '4:15 PM',
        amount: 10.00),
    Transaction(
        id: '33445',
        type: TransactionType.delivery,
        time: '5:00 PM',
        amount: -5.00),
  ];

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
          icon: Icon(Icons.arrow_back, color: appColors.textPrimary),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'transactionHistory.title'.tr(),
          style: textTheme.displaySmall?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: Row(
              children: [
                _buildFilterButton(context, 'transactionHistory.filter'.tr()),
                const SizedBox(width: AppSpacing.s),
                _buildSortButton(context, _selectedSortOption == 'recent' ? 'transactionHistory.sortByRecent'.tr() : 'transactionHistory.sortByAmount'.tr()),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              itemCount: _transactions.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.m),
              itemBuilder: (context, index) {
                final transaction = _transactions[index];
                return _TransactionListItem(
                  transaction: transaction,
                  appColors: appColors,
                  textTheme: textTheme,
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, appColors, textTheme),
    );
  }

  Widget _buildFilterButton(BuildContext context, String text) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;
    return OutlinedButton.icon(
      onPressed: () {
        // Handle filter action
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: appColors.textPrimary,
        side: BorderSide(color: appColors.borderDefault, width: 1.0),
        shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.medium),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m, vertical: AppSpacing.xs),
        textStyle: textTheme.bodyMedium,
      ),
      icon: Icon(Icons.filter_list, size: 20, color: appColors.textPrimary),
      label: Text(text),
    );
  }

  Widget _buildSortButton(BuildContext context, String text) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;
    return OutlinedButton.icon(
      onPressed: () {
        _showSortOptions(context);
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: appColors.primary,
        backgroundColor: appColors.primary.withOpacity(0.1),
        side: BorderSide(color: appColors.primary.withOpacity(0.3), width: 1.0),
        shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.medium),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m, vertical: AppSpacing.xs),
        textStyle: textTheme.bodyMedium?.copyWith(color: appColors.primary),
      ),
      icon: Icon(Icons.swap_vert, size: 20, color: appColors.primary),
      label: Text(text),
    );
  }

  void _showSortOptions(BuildContext context) {
    final appColors = Theme.of(context).appColors;
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: appColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppBorderRadius.xxl.topLeft),
      ),
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Text(
                'transactionHistory.sortOptions'.tr(),
                style: textTheme.titleMedium?.copyWith(
                  color: appColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ListTile(
              title: Text('transactionHistory.sortByRecent'.tr(), style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary)),
              trailing: _selectedSortOption == 'recent' ? Icon(Icons.check, color: appColors.primary) : null,
              onTap: () {
                setState(() {
                  _selectedSortOption = 'recent';
                  // Implement actual sorting logic here
                  _transactions.sort((a, b) => b.time.compareTo(a.time)); // Dummy sort by time string
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('transactionHistory.sortByAmount'.tr(), style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary)),
              trailing: _selectedSortOption == 'amount' ? Icon(Icons.check, color: appColors.primary) : null,
              onTap: () {
                setState(() {
                  _selectedSortOption = 'amount';
                  // Implement actual sorting logic here
                  _transactions.sort((a, b) => b.amount.compareTo(a.amount));
                });
                Navigator.pop(context);
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(
      BuildContext context, AppColors appColors, TextTheme textTheme) {
    return BottomNavigationBar(
      backgroundColor: appColors.surface,
      selectedItemColor: appColors.primary,
      unselectedItemColor: appColors.textSecondary,
      elevation: 8.0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 10.0),
      unselectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 10.0),
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: 'bottomNav.home'.tr(),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.account_balance_wallet_outlined),
          activeIcon: const Icon(Icons.account_balance_wallet),
          label: 'bottomNav.wallet'.tr(),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          activeIcon: const Icon(Icons.settings),
          label: 'bottomNav.settings'.tr(),
        ),
      ],
    );
  }
}

enum TransactionType { order, pickup, delivery }

class Transaction {
  final String id;
  final TransactionType type;
  final String time;
  final double amount;

  Transaction({
    required this.id,
    required this.type,
    required this.time,
    required this.amount,
  });
}

class _TransactionListItem extends StatelessWidget {
  const _TransactionListItem({
    Key? key,
    required this.transaction,
    required this.appColors,
    required this.textTheme,
  }) : super(key: key);

  final Transaction transaction;
  final AppColors appColors;
  final TextTheme textTheme;

  IconData _getIconForTransactionType(TransactionType type) {
    switch (type) {
      case TransactionType.order:
        return Icons.inventory_2_outlined;
      case TransactionType.pickup:
        return Icons.local_shipping_outlined;
      case TransactionType.delivery:
        return Icons.two_wheeler_outlined;
    }
  }

  Color _getAmountColor(double amount) {
    return amount >= 0 ? appColors.success : appColors.error;
  }

  String _getTransactionTitle(TransactionType type, String id) {
    switch (type) {
      case TransactionType.order:
        return 'transactionHistory.order'.tr(args: [id]);
      case TransactionType.pickup:
        return 'transactionHistory.pickup'.tr(args: [id]);
      case TransactionType.delivery:
        return 'transactionHistory.transactionTypeDelivery'.tr(args: [id]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: AppBorderRadius.extraLarge,
        boxShadow: [
          BoxShadow(
            color: appColors.accent?.withOpacity(0.05) ?? Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s),
            decoration: BoxDecoration(
              color: appColors.primary.withOpacity(0.1),
              borderRadius: AppBorderRadius.medium,
            ),
            child: Icon(
              _getIconForTransactionType(transaction.type),
              color: appColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTransactionTitle(transaction.type, transaction.id),
                  style: textTheme.titleSmall?.copyWith(
                    color: appColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  transaction.time,
                  style: textTheme.bodySmall?.copyWith(
                    color: appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${transaction.amount >= 0 ? '+' : ''}\$${transaction.amount.toStringAsFixed(2)}',
            style: textTheme.titleSmall?.copyWith(
              color: _getAmountColor(transaction.amount),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}