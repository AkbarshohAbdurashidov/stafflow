import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/core/widgets/shimmer_loading.dart';
import '../../../auth/domain/entities/employee.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../attendance/presentation/bloc/attendance_bloc.dart';
import '../../../finance/presentation/bloc/finance_bloc.dart';
import 'profile_edit_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) =>
                  _buildHeader(context, authState),
            ),
            const SizedBox(height: 14),
            BlocBuilder<AttendanceBloc, AttendanceState>(
              builder: (context, attendanceState) =>
                  BlocBuilder<FinanceBloc, FinanceState>(
                builder: (context, financeState) =>
                    _buildQuickStats(attendanceState, financeState),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),
                  child: BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) => ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildSectionTitle('SHAXSIY MA\'LUMOTLAR'),
                        _buildProfileItem(
                          icon: Icons.person_outline_rounded,
                          title: 'Profil sozlamalari',
                          subtitle: 'Ma\'lumotlarni tahrirlash',
                          onTap: () {
                            final user = authState.currentUser;
                            if (user != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ProfileEditPage(
                                            employee: user)),
                              );
                            }
                          },
                        ),
                        _buildProfileItem(
                          icon: Icons.badge_outlined,
                          title: 'ID Karta',
                          subtitle:
                              'Raqamli xodim guvohnomasi',
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),
                        _buildSectionTitle('ILOVA SOZLAMALARI'),
                        _buildProfileItem(
                          icon: Icons.settings_suggest_outlined,
                          title: 'Sozlamalar',
                          subtitle:
                              'Til, bildirishnomalar va mavzu',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const SettingsPage()),
                            );
                          },
                        ),
                        _buildProfileItem(
                          icon: Icons.security_outlined,
                          title: 'Xavfsizlik',
                          subtitle: 'Parolni o\'zgartirish',
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),
                        _buildSectionTitle('YORDAM'),
                        _buildProfileItem(
                          icon: Icons.help_outline_rounded,
                          title: 'Yordam markazi',
                          subtitle: 'Savollarga javoblar',
                          onTap: () {},
                        ),
                        _buildProfileItem(
                          icon: Icons.info_outline_rounded,
                          title: 'Ilova haqida',
                          subtitle: 'Versiya 1.0.2',
                          onTap: () {},
                        ),
                        const SizedBox(height: 30),
                        _buildLogoutButton(context, authState),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthState auth) {
    final user = auth.currentUser;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: auth.isLoading
          ? const ProfileShimmer()
          : Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1A237E)
                                .withValues(alpha: 0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(36),
                        child: user?.profileImageUrl != null
                            ? Image.network(
                                user!.profileImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, e, s) => const Icon(
                                  Icons.person_rounded,
                                  size: 42,
                                  color: Colors.grey,
                                ),
                              )
                            : const Icon(
                                Icons.person_rounded,
                                size: 42,
                                color: Colors.grey,
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.check,
                            size: 10, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Xodim',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A237E)
                                    .withValues(alpha: 0.08),
                                borderRadius:
                                    BorderRadius.circular(7),
                              ),
                              child: Text(
                                user?.position ?? 'Xodim',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A237E),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildRoleBadge(user?.role),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: user == null
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    ProfileEditPage(employee: user)),
                          ),
                  icon: const Icon(
                    Icons.edit_note_rounded,
                    color: Color(0xFF1A237E),
                    size: 26,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRoleBadge(UserRole? role) {
    if (role == null) return const SizedBox.shrink();

    String label = 'Xodim';
    Color color = Colors.blueGrey;

    switch (role) {
      case UserRole.admin:
        label = 'Admin';
        color = Colors.redAccent;
        break;
      case UserRole.hrManager:
        label = 'HR';
        color = Colors.purple;
        break;
      case UserRole.employee:
        label = 'Employee';
        color = Colors.blue;
        break;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildQuickStats(
      AttendanceState attendance, FinanceState finance) {
    final workedHours =
        finance.currentSalary?.totalWorkedHours ?? 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildStatCard(
            'Ish soati',
            workedHours.toStringAsFixed(1),
            'soat',
            Icons.access_time_filled_rounded,
            Colors.blue,
          ),
          const SizedBox(width: 15),
          _buildStatCard(
            'Davomat',
            '98',
            '%',
            Icons.verified_rounded,
            Colors.teal,
          ),
          const SizedBox(width: 15),
          _buildStatCard(
            'Reyting',
            '4.9',
            '/',
            Icons.stars_rounded,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String unit,
      IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: Colors.black45,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 15),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey[400],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child:
              Icon(icon, color: const Color(0xFF1A237E), size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
          ),
        ),
        subtitle: Text(
          subtitle,
          style:
              const TextStyle(fontSize: 13, color: Colors.black45),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 16, color: Colors.black26),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthState auth) {
    return InkWell(
      onTap: () => _showLogoutDialog(context, auth),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: Colors.red.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.logout_rounded, color: Colors.red, size: 20),
            SizedBox(width: 10),
            Text(
              'Hisobdan chiqish',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthState auth) {
    if (Platform.isIOS) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Chiqish'),
          content: const Text(
              'Haqiqatdan ham hisobdan chiqmoqchimisiz?'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('Bekor qilish'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.pop(context);
                context
                    .read<AuthBloc>()
                    .add(AuthLogoutRequested());
              },
              child: const Text('Chiqish'),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Chiqish',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
              'Haqiqatdan ham hisobdan chiqmoqchimisiz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Bekor qilish',
                  style: TextStyle(color: Colors.black54)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context
                    .read<AuthBloc>()
                    .add(AuthLogoutRequested());
              },
              child: const Text('Chiqish',
                  style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }
}