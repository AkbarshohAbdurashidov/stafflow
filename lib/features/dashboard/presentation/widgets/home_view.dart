import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:nexflow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nexflow/features/finance/presentation/bloc/finance_bloc.dart';
import 'package:nexflow/features/notifications/presentation/bloc/notification_bloc.dart';
import 'admin/admin_home_view.dart';
import 'hr/hr_home_view.dart';
import 'employee/employee_home_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceBloc>().add(FinanceFetchRequested());
      context.read<AttendanceBloc>().add(LocationTrackingStarted());
      context.read<NotificationBloc>().add(NotificationPollingStarted());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (prev, curr) =>
              prev.currentUser?.role != curr.currentUser?.role,
          builder: (context, state) {
            final user = state.currentUser;
            if (user == null) return const SizedBox.shrink();
            if (user.isAdmin) return const AdminHomeView();
            if (user.isHR) return const HrHomeView();
            return const EmployeeHomeView();
          },
        ),
      ),
    );
  }
}