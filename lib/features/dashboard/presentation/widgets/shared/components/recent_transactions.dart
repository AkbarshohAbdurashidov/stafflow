import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexflow/core/widgets/shimmer_loading.dart';
import 'package:nexflow/features/finance/presentation/bloc/finance_bloc.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'uz',
      symbol: "so'm",
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "So'nggi amallar",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        BlocBuilder<FinanceBloc, FinanceState>(
          builder: (context, finance) {
            return SizedBox(
              height: 170,
              child: finance.isLoading
                  ? ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      itemBuilder: (_, __) => Container(
                        width: 160,
                        margin: const EdgeInsets.only(right: 15),
                        child: const TransactionItemShimmer(),
                      ),
                    )
                  : finance.transactions.isEmpty
                      ? const Center(
                          child: Text("Hozircha amallar yo'q"))
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: finance.transactions.length,
                          itemBuilder: (_, index) {
                            final tx = finance.transactions[index];
                            return _TransactionCard(
                              title: tx.reason.isEmpty
                                  ? _txTypeName(tx.type)
                                  : tx.reason,
                              amount:
                                  "${tx.amount > 0 ? '+' : ''}${currencyFormat.format(tx.amount)}",
                              color: _txColor(tx.type),
                            );
                          },
                        ),
            );
          },
        ),
      ],
    );
  }

  static String _txTypeName(dynamic type) =>
      type.toString().split('.').last.toUpperCase();

  static Color _txColor(dynamic type) {
    final t = type.toString().toLowerCase();
    if (t.contains('bonus')) return Colors.green;
    if (t.contains('penalty')) return Colors.red;
    return Colors.blueGrey;
  }
}

class _TransactionCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;

  const _TransactionCard({
    required this.title,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 15, bottom: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              amount.contains('-') ? Icons.trending_down : Icons.trending_up,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }
}