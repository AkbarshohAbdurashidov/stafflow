import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:nexflow/features/attendance/presentation/pages/attendance_page.dart';
import 'package:nexflow/features/finance/presentation/pages/finance_page.dart';
import 'package:nexflow/features/dashboard/presentation/widgets/home_view.dart';
import 'package:nexflow/features/profile/presentation/pages/profile_page.dart';
import 'package:nexflow/core/widgets/main_background.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeView(),
    const AttendancePage(),
    const FinancePage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          activeColor: const Color(0xFF1A237E),
          items: const [
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.house_fill), label: 'Asosiy'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.calendar), label: 'Davomat'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.money_dollar_circle_fill), label: 'Moliya'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.person_fill), label: 'Profil'),
          ],
        ),
        tabBuilder: (context, index) {
          return MainBackground(
            child: CupertinoPageScaffold(
              backgroundColor: Colors.transparent,
              child: _pages[index],
            ),
          );
        },
      );
    }

    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _pages[_currentIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavItem(0, Icons.home_outlined, Icons.home),
                  _buildNavItem(1, Icons.calendar_today_outlined, Icons.calendar_today),
                  _buildNavItem(2, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet),
                  _buildNavItem(3, Icons.person_outline, Icons.person),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF377796).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? const Color(0xFF377796) : Colors.black45,
          size: 28,
        ),
      ),
    );
  }
}
