// lib/main.dart
import 'package:flutter/material.dart';
import 'package:momoapp/components/circle_avatar.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/utils/app_strings.dart';

class TransactionTwoScreen {
  final String title;
  final String date;
  final double amount;
  final String currencyPrefix;
  final TransactionStatus status;
  final bool incoming; // true => incoming (+), false => outgoing (-)

  TransactionTwoScreen({
    required this.title,
    required this.date,
    required this.amount,
    this.currencyPrefix = 'ZMW',
    required this.status,
    required this.incoming,
  });
}

enum TransactionStatus { completed, pending, failed }

class TransactionsHistoryScreen extends StatelessWidget {
  const TransactionsHistoryScreen({super.key});

  static final List<TransactionTwoScreen> demoTransactions = [
    TransactionTwoScreen(
      title: 'Mhofela Joseph',
      date: '15 Mar, 2024',
      amount: -250.00,
      status: TransactionStatus.completed,
      incoming: false,
    ),
    TransactionTwoScreen(
      title: 'Waza HopeKings',
      date: '14 Mar, 2024',
      amount: 120.50,
      status: TransactionStatus.completed,
      incoming: true,
    ),
    TransactionTwoScreen(
      title: 'Ruken Store',
      date: '13 Mar, 2024',
      amount: -500.00,
      status: TransactionStatus.completed,
      incoming: false,
    ),
    TransactionTwoScreen(
      title: "Mwelwa Chewe",
      date: '12 Mar, 2024',
      amount: 300.00,
      status: TransactionStatus.pending,
      incoming: true,
    ),
    TransactionTwoScreen(
      title: 'Yangu Yekudya',
      date: '11 Mar, 2024',
      amount: -180.25,
      status: TransactionStatus.failed,
      incoming: false,
    ),
    TransactionTwoScreen(
      title: 'Emma Ndlovu',
      date: '10 Mar, 2024',
      amount: 75.00,
      status: TransactionStatus.completed,
      incoming: true,
    ),
    TransactionTwoScreen(
      title: 'Yango',
      date: '09 Mar, 2024',
      amount: -150.00,
      status: TransactionStatus.completed,
      incoming: false,
    ),
    TransactionTwoScreen(
      title: 'Subscription',
      date: '08 Mar, 2024',
      amount: -99.99,
      status: TransactionStatus.completed,
      incoming: false,
    ),
  ];

  Color _amountColor(bool incoming) =>
      incoming ? const Color(0xFF1AA55A) : const Color(0xFFD9534F);
  Color _badgeColor(TransactionStatus s) {
    switch (s) {
      case TransactionStatus.completed:
        return const Color(0xFFF2C200);
      case TransactionStatus.pending:
        return const Color(0xFFFF8A00);
      case TransactionStatus.failed:
        return const Color(0xFFC62828);
    }
  }

  String _statusText(TransactionStatus s) {
    switch (s) {
      case TransactionStatus.completed:
        return 'Completed';
      case TransactionStatus.pending:
        return 'Pending';
      case TransactionStatus.failed:
        return 'Failed';
    }
  }

  @override
  Widget build(BuildContext context) {
    const horizontalPadding = 18.0;
    return Scaffold(
      appBar: Toolbar(
        title: AppStrings.transactionHistory,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.black54),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: CustomCircleAvatar(
              radius: 16,
              backgroundImage: null,
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
        ],
        leading: const SizedBox.shrink(),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              const SizedBox(height: 6),

              // Filter & Sort row
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FilterSortButton(
                      icon: Icons.filter_list,
                      label: AppStrings.filterText,
                      onTap: () {},
                    ),
                    _FilterSortButton(
                      icon: Icons.sort,
                      label: AppStrings.sortText,
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // The list inside a card
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: demoTransactions.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: Colors.grey.shade100,
                      indent: 12,
                      endIndent: 12,
                    ),
                    itemBuilder: (context, index) {
                      final tx = demoTransactions[index];
                      final amountString =
                          '${tx.incoming ? '+' : '-'}${tx.currencyPrefix} ${tx.amount.abs().toStringAsFixed(2)}';
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // small yellow arrow-like icon
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF6E6),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                              child: Center(
                                // use a rotated arrow to match screenshot feel
                                child: Transform.rotate(
                                  angle: tx.incoming
                                      ? 0.9
                                      : -0.1, // slightly different rotation
                                  child: const Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Color(0xFFE6A800),
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // title + date
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    tx.date,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // amount + status pill
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  amountString,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: _amountColor(tx.incoming),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _badgeColor(tx.status),
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    _statusText(tx.status),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // bottom spacing
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterSortButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _FilterSortButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
