import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/finance_bloc.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/salary.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  int _selectedSegment = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState.currentUser?.isHR == true ||
          authState.currentUser?.isAdmin == true) {
        context.read<FinanceBloc>().add(AllSalariesFetchRequested());
      }
      context.read<FinanceBloc>().add(FinanceFetchRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: BlocBuilder<FinanceBloc, FinanceState>(
            builder: (context, financeState) {
              if (authState.currentUser?.isHR == true ||
                  authState.currentUser?.isAdmin == true) {
                return _buildAdminHRBody(context, financeState);
              }
              return _buildEmployeeBody(context, financeState);
            },
          ),
        );
      },
    );
  }

  // ── Admin / HR: barcha xodimlar maoshi ──────────────────────────────────────
  Widget _buildAdminHRBody(BuildContext context, FinanceState state) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 40),
                const Text(
                  'Moliya Boshqaruvi',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E)),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => context
                      .read<FinanceBloc>()
                      .add(AllSalariesFetchRequested()),
                ),
              ],
            ),
          ),
          Expanded(
            child: state.isLoading && state.allSalaries.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: state.allSalaries.length,
                    itemBuilder: (context, index) {
                      final s = state.allSalaries[index];
                      return _buildEmployeeSalaryItem(s);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeSalaryItem(Salary s) {
    final currencyFormat = NumberFormat.currency(
        locale: 'uz', symbol: "so'm", decimalDigits: 0);
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                const Color(0xFF377796).withValues(alpha: 0.1),
            child: Text(s.userId.toString()),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xodim ID: ${s.userId}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                    'Ishlagan: ${s.totalWorkedHours.toStringAsFixed(1)} / ${s.expectedHours} s',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(currencyFormat.format(s.netSalary),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E))),
              Text(s.status,
                  style:
                      const TextStyle(fontSize: 10, color: Colors.teal)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Employee: o'z maoshi ─────────────────────────────────────────────────────
  Widget _buildEmployeeBody(BuildContext context, FinanceState state) {
    final salary = state.currentSalary;

    final currencyFormat = NumberFormat.currency(
      locale: 'uz',
      symbol: "so'm",
      decimalDigits: 0,
    );

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 40),
                const Text(
                  'Moliya',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E)),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_none,
                      color: Colors.black54, size: 22),
                ),
              ],
            ),
          ),
          Expanded(
            child: Platform.isIOS
                ? CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      CupertinoSliverRefreshControl(
                        onRefresh: () async => context
                            .read<FinanceBloc>()
                            .add(FinanceFetchRequested()),
                      ),
                      SliverPadding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            const SizedBox(height: 10),
                            _buildSegmentedControl(),
                            const SizedBox(height: 20),
                            state.isLoading &&
                                    state.currentSalary == null
                                ? const FinanceCardShimmer()
                                : _buildBalanceCard(salary),
                            const SizedBox(height: 25),
                            Row(
                              children: [
                                Expanded(
                                  child: state.isLoading &&
                                          state.currentSalary == null
                                      ? const ShimmerLoading.rectangular(
                                          height: 100)
                                      : _buildStatCard(
                                          'Bonuslar',
                                          '+ ${currencyFormat.format(salary?.bonusTotal ?? 0)}',
                                          Colors.teal,
                                          Icons.trending_up,
                                        ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: state.isLoading &&
                                          state.currentSalary == null
                                      ? const ShimmerLoading.rectangular(
                                          height: 100)
                                      : _buildStatCard(
                                          'Jarimalar',
                                          '- ${currencyFormat.format(salary?.penaltyTotal ?? 0)}',
                                          Colors.redAccent,
                                          Icons.trending_down,
                                        ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Tranzaksiyalar tarixi',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1A237E)),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _showAdvanceRequestModal(context),
                                  child: const Text(
                                    'Avans olish',
                                    style: TextStyle(
                                        color: Color(0xFF377796),
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            state.isLoading &&
                                    state.transactions.isEmpty
                                ? const TransactionListShimmer()
                                : _buildTransactionList(
                                    state.transactions),
                            const SizedBox(height: 20),
                          ]),
                        ),
                      ),
                    ],
                  )
                : RefreshIndicator(
                    onRefresh: () async => context
                        .read<FinanceBloc>()
                        .add(FinanceFetchRequested()),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          _buildSegmentedControl(),
                          const SizedBox(height: 20),
                          state.isLoading &&
                                  state.currentSalary == null
                              ? const FinanceCardShimmer()
                              : _buildBalanceCard(salary),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              Expanded(
                                child: state.isLoading &&
                                        state.currentSalary == null
                                    ? const ShimmerLoading.rectangular(
                                        height: 100)
                                    : _buildStatCard(
                                        'Bonuslar',
                                        '+ ${currencyFormat.format(salary?.bonusTotal ?? 0)}',
                                        Colors.teal,
                                        Icons.trending_up,
                                      ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: state.isLoading &&
                                        state.currentSalary == null
                                    ? const ShimmerLoading.rectangular(
                                        height: 100)
                                    : _buildStatCard(
                                        'Jarimalar',
                                        '- ${currencyFormat.format(salary?.penaltyTotal ?? 0)}',
                                        Colors.redAccent,
                                        Icons.trending_down,
                                      ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tranzaksiyalar tarixi',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E)),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _showAdvanceRequestModal(context),
                                child: const Text(
                                  'Avans olish',
                                  style: TextStyle(
                                      color: Color(0xFF377796),
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          state.isLoading &&
                                  state.transactions.isEmpty
                              ? const TransactionListShimmer()
                              : _buildTransactionList(
                                  state.transactions),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      height: 45,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSegmentItem(0, 'Hafta'),
          _buildSegmentItem(1, 'Oy'),
          _buildSegmentItem(2, 'Yil'),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(int index, String label) {
    final isSelected = _selectedSegment == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSegment = index),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF377796)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected ? Colors.white : const Color(0xFF377796),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(Salary? salary) {
    final currencyFormat = NumberFormat.currency(
      locale: 'uz',
      symbol: "so'm",
      decimalDigits: 0,
    );
    final worked = salary?.totalWorkedHours ?? 0;
    final expected = salary?.expectedHours ?? 1;
    final progress = (worked / expected).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UMUMIY BALANS',
            style: TextStyle(
                color: Color(0xFF377796),
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                currencyFormat.format(salary?.netSalary ?? 0),
                style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A4D66)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFB2D3E1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  salary?.status ?? 'Active',
                  style: const TextStyle(
                      color: Color(0xFF1A4D66),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ish vaqti: ${worked.toStringAsFixed(1)} / ${expected.toStringAsFixed(0)} soat',
                style: const TextStyle(
                    color: Color(0xFF377796),
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                    color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF377796)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            amount,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List<FinanceTransaction> transactions) {
    if (transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'Tranzaksiyalar mavjud emas',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return Column(
      children:
          transactions.map((tx) => _buildTransactionItem(tx)).toList(),
    );
  }

  Widget _buildTransactionItem(FinanceTransaction tx) {
    final dateFormat = DateFormat('d MMMM');
    final currencyFormat = NumberFormat.currency(
      locale: 'uz',
      symbol: "so'm",
      decimalDigits: 0,
    );
    final color = _getTransactionColor(tx.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getTransactionIcon(tx.type),
                color: color, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateFormat.format(tx.date),
                  style: const TextStyle(
                      color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  tx.reason,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1A4D66)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${tx.amount >= 0 ? "+" : ""}${currencyFormat.format(tx.amount)}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAdvanceRequestModal(BuildContext context) {
    final amountController = TextEditingController();
    final reasonController = TextEditingController();

    if (Platform.isIOS) {
      showCupertinoModalPopup(
        context: context,
        builder: (modalCtx) => BlocProvider.value(
          value: context.read<FinanceBloc>(),
          child: BlocConsumer<FinanceBloc, FinanceState>(
            listenWhen: (prev, curr) =>
                prev.isLoading && !curr.isLoading,
            listener: (ctx, state) {
              if (state.advanceRequestSuccess == true) {
                Navigator.pop(ctx);
              }
            },
            builder: (ctx, state) => CupertinoActionSheet(
              title: const Text('Avans so\'rovi',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              message: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoTextField(
                      controller: amountController,
                      placeholder: 'Summa',
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Icon(
                            CupertinoIcons.money_dollar_circle,
                            color: CupertinoColors.systemGrey),
                      ),
                      keyboardType: TextInputType.number,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: CupertinoColors
                            .extraLightBackgroundGray,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 12),
                    CupertinoTextField(
                      controller: reasonController,
                      placeholder: 'Sabab',
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Icon(CupertinoIcons.doc_text,
                            color: CupertinoColors.systemGrey),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: CupertinoColors
                            .extraLightBackgroundGray,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                CupertinoActionSheetAction(
                  onPressed: () {
                        if (state.isLoading) return;
                        final amount = double.tryParse(
                            amountController.text);
                        if (amount != null) {
                          ctx.read<FinanceBloc>().add(
                                AdvanceRequested(
                                  amount: amount,
                                  reason: reasonController.text,
                                ),
                              );
                        }
                      },
                  child: state.isLoading
                      ? const CupertinoActivityIndicator()
                      : const Text('Yuborish'),
                ),
              ],
              cancelButton: CupertinoActionSheetAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Bekor qilish'),
              ),
            ),
          ),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(25)),
        ),
        builder: (modalCtx) => BlocProvider.value(
          value: context.read<FinanceBloc>(),
          child: BlocConsumer<FinanceBloc, FinanceState>(
            listenWhen: (prev, curr) =>
                prev.isLoading && !curr.isLoading,
            listener: (ctx, state) {
              if (state.advanceRequestSuccess == true) {
                Navigator.pop(ctx);
              }
            },
            builder: (ctx, state) => Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom:
                    MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Avans so'rovi",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: amountController,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Summa',
                      prefixIcon: const Icon(Icons.payments_outlined,
                          color: Color(0xFF377796)),
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(15)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                            color: Color(0xFF377796), width: 2),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reasonController,
                    decoration: InputDecoration(
                      labelText: 'Sabab',
                      prefixIcon: const Icon(
                          Icons.description_outlined,
                          color: Color(0xFF377796)),
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(15)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                            color: Color(0xFF377796), width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF1A237E),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15)),
                        elevation: 0,
                      ),
                      onPressed: state.isLoading
                          ? null
                          : () {
                              final amount = double.tryParse(
                                  amountController.text);
                              if (amount != null) {
                                ctx.read<FinanceBloc>().add(
                                      AdvanceRequested(
                                        amount: amount,
                                        reason:
                                            reasonController.text,
                                      ),
                                    );
                              }
                            },
                      child: state.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Yuborish',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }

  Color _getTransactionColor(TransactionType type) {
    switch (type) {
      case TransactionType.salary:
      case TransactionType.bonus:
        return Colors.teal;
      case TransactionType.penalty:
        return Colors.redAccent;
      case TransactionType.advance:
        return const Color(0xFF377796);
    }
  }

  IconData _getTransactionIcon(TransactionType type) {
    switch (type) {
      case TransactionType.salary:
        return Icons.payments_outlined;
      case TransactionType.bonus:
        return Icons.redeem;
      case TransactionType.penalty:
        return Icons.report_problem_outlined;
      case TransactionType.advance:
        return Icons.account_balance_wallet_outlined;
    }
  }
}