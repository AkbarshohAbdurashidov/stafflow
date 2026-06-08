import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/features/reports/presentation/pages/reports_page.dart';
import '../../shared/components/home_menu_item.dart';

class EmployeeMenuGrid extends StatelessWidget {
  const EmployeeMenuGrid({super.key});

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
        const HomeMenuItem(
          icon: Icons.money_outlined,
          title: "Avans so'rash",
          color: Colors.orange,
        ),
        const HomeMenuItem(
          icon: Icons.calendar_today_outlined,
          title: 'Ish jadvali',
          color: Colors.blue,
        ),
        const HomeMenuItem(
          icon: Icons.show_chart,
          title: 'Davomat tarixi',
          color: Colors.green,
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