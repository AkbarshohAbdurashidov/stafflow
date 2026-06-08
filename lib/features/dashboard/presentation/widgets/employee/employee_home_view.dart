import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:nexflow/features/finance/presentation/bloc/finance_bloc.dart';
import 'components/employee_menu_grid.dart';
import 'components/employee_checkin_card.dart';
import '../shared/components/home_header.dart';
import '../shared/components/salary_card.dart';
import '../shared/components/recent_transactions.dart';

class EmployeeHomeView extends StatelessWidget {
  const EmployeeHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: () async {
              context.read<FinanceBloc>().add(FinanceFetchRequested());
              context.read<AttendanceBloc>().add(AttendanceFetchRequested());
            },
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const HomeHeader(),
                const SizedBox(height: 25),
                const SalaryCard(),
                const SizedBox(height: 20),
                const EmployeeCheckInCard(),
                const SizedBox(height: 20),
                const EmployeeMenuGrid(),
                const SizedBox(height: 25),
                const RecentTransactionsSection(),
                const SizedBox(height: 25),
              ]),
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<FinanceBloc>().add(FinanceFetchRequested());
        context.read<AttendanceBloc>().add(AttendanceFetchRequested());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            HomeHeader(),
            SizedBox(height: 25),
            SalaryCard(),
            SizedBox(height: 20),
            EmployeeCheckInCard(),
            SizedBox(height: 20),
            EmployeeMenuGrid(),
            SizedBox(height: 25),
            RecentTransactionsSection(),
            SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}