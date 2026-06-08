import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/features/auth/presentation/bloc/user_bloc.dart';
import 'package:nexflow/features/finance/presentation/bloc/finance_bloc.dart';
import 'package:nexflow/features/reports/presentation/pages/reports_page.dart';
import 'package:nexflow/features/shifts/presentation/bloc/shift_bloc.dart';
import 'package:nexflow/features/shifts/presentation/pages/shift_management_page.dart';
import '../../shared/components/home_menu_item.dart';

class HrMenuGrid extends StatelessWidget {
  const HrMenuGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.6,
      children: [
        HomeMenuItem(
          icon: Icons.calculate_outlined,
          title: 'Oylik hisoblash',
          color: Colors.purple,
          onTap: () =>
              context.read<FinanceBloc>().add(AllSalariesFetchRequested()),
        ),
        HomeMenuItem(
          icon: Icons.schedule_rounded,
          title: 'Smenalar',
          color: Colors.teal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: context.read<ShiftBloc>()),
                  BlocProvider.value(value: context.read<UserBloc>()),
                ],
                child: const ShiftManagementPage(),
              ),
            ),
          ),
        ),
        const HomeMenuItem(
          icon: Icons.payments_outlined,
          title: 'Avans/Jarima',
          color: Colors.blue,
        ),
        HomeMenuItem(
          icon: Icons.description_outlined,
          title: 'Hisobotlar',
          color: Colors.blueGrey,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReportsPage()),
          ),
        ),
      ],
    );
  }
}