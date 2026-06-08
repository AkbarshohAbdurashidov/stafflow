import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/core/injection_container.dart' as di;
import 'package:nexflow/features/auth/presentation/bloc/user_bloc.dart';
import 'package:nexflow/features/auth/presentation/pages/employees_list_page.dart';
import 'package:nexflow/features/rbac/presentation/bloc/rbac_bloc.dart';
import 'package:nexflow/features/rbac/presentation/pages/rbac_management_page.dart';
import 'package:nexflow/features/reports/presentation/pages/reports_page.dart';
import 'package:nexflow/features/shifts/presentation/bloc/shift_bloc.dart';
import 'package:nexflow/features/shifts/presentation/pages/shift_management_page.dart';
import '../../shared/components/home_menu_item.dart';

class AdminMenuGrid extends StatelessWidget {
  const AdminMenuGrid({super.key});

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
          icon: Icons.people_alt_outlined,
          title: 'Xodimlar',
          color: Colors.indigo,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EmployeesListPage()),
          ),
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
        HomeMenuItem(
          icon: Icons.analytics_outlined,
          title: 'Barcha hisobotlar',
          color: Colors.blueGrey,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReportsPage()),
          ),
        ),
        HomeMenuItem(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Tizim sozlamalari',
          color: Colors.redAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => RbacBloc(repository: di.sl())
                      ..add(RbacPermissionsFetchRequested())
                      ..add(RbacRolesFetchRequested()),
                  ),
                  BlocProvider.value(value: context.read<UserBloc>()),
                ],
                child: const RbacManagementPage(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}