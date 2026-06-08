import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexflow/core/widgets/shimmer_loading.dart';
import 'package:nexflow/features/finance/presentation/bloc/finance_bloc.dart';

class SalaryCard extends StatelessWidget {
  const SalaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'uz',
      symbol: "so'm",
      decimalDigits: 0,
    );

    return BlocBuilder<FinanceBloc, FinanceState>(
      builder: (context, finance) {
        final salary = finance.currentSalary;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'OYLIK MAOSHINGIZ',
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (finance.isLoading)
                const FinanceCardShimmer()
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    salary != null
                        ? currencyFormat.format(salary.netSalary)
                        : "0 so'm",
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E)),
                  ),
                ),
              Text(
                "Keyingi to'lov: 15-${DateFormat('MMMM').format(DateTime.now())}",
                style:
                    const TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(6, (index) {
                  double height = 20.0 + (index * 10);
                  if (salary != null && salary.expectedHours > 0) {
                    final ratio =
                        salary.totalWorkedHours / salary.expectedHours;
                    height = (20.0 + (index * 10)) *
                        (index < (ratio * 6).toInt() ? 1.0 : 0.4);
                  }
                  return Container(
                    width: 40,
                    height: height,
                    decoration: BoxDecoration(
                      color: const Color(0xFF377796)
                          .withValues(alpha: index == 5 ? 1 : 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
