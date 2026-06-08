import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/main_background.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/user_bloc.dart';
import '../../domain/entities/employee.dart';
import 'create_employee_page.dart';
import 'employee_detail_page.dart';

class EmployeesListPage extends StatefulWidget {
  const EmployeesListPage({super.key});

  @override
  State<EmployeesListPage> createState() => _EmployeesListPageState();
}

class _EmployeesListPageState extends State<EmployeesListPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserBloc>().add(UsersFetchRequested());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthBloc>().state.currentUser;
    final canCreate = currentUser != null && (currentUser.isAdmin || currentUser.isHR);
    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Platform.isIOS ? _buildIOSLayout() : _buildAndroidLayout(),
        ),
        floatingActionButton: canCreate
            ? FloatingActionButton.extended(
                onPressed: () async {
                  final result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateEmployeePage()),
                  );
                  if (result == true && context.mounted) {
                    context.read<UserBloc>().add(UsersFetchRequested());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                            SizedBox(width: 10),
                            Text('Xodim muvaffaqiyatli yaratildi',
                                style: TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }
                },
                backgroundColor: const Color(0xFF377796),
                foregroundColor: Colors.white,
                icon: const Icon(Icons.person_add_rounded),
                label: const Text('Xodim qo\'shish',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              )
            : null,
      ),
    );
  }

  Widget _buildIOSLayout() {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        CupertinoSliverRefreshControl(
          onRefresh: () async =>
              context.read<UserBloc>().add(UsersFetchRequested()),
        ),
        SliverToBoxAdapter(child: _buildTopBar()),
        SliverToBoxAdapter(child: _buildSearchBar()),
        SliverToBoxAdapter(child: _buildStatsSummary()),
        BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state.isLoading && state.users.isEmpty) {
              return SliverToBoxAdapter(child: _buildShimmer());
            }
            if (state.errorMessage != null && state.users.isEmpty) {
              return SliverToBoxAdapter(child: _buildError(state));
            }
            final filtered = _filterUsers(state.users);
            if (filtered.isEmpty) {
              return SliverToBoxAdapter(child: _buildEmpty());
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _buildEmployeeCard(filtered[i]),
                  childCount: filtered.length,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAndroidLayout() {
    return RefreshIndicator(
      onRefresh: () async =>
          context.read<UserBloc>().add(UsersFetchRequested()),
      backgroundColor: Colors.white,
      color: const Color(0xFF377796),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildTopBar()),
          SliverToBoxAdapter(child: _buildSearchBar()),
          SliverToBoxAdapter(child: _buildStatsSummary()),
          BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              if (state.isLoading && state.users.isEmpty) {
                return SliverToBoxAdapter(child: _buildShimmer());
              }
              if (state.errorMessage != null && state.users.isEmpty) {
                return SliverToBoxAdapter(child: _buildError(state));
              }
              final filtered = _filterUsers(state.users);
              if (filtered.isEmpty) {
                return SliverToBoxAdapter(child: _buildEmpty());
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _buildEmployeeCard(filtered[i]),
                    childCount: filtered.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xodimlar',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text("Barcha xodimlar ro'yxati",
                    style: TextStyle(fontSize: 13, color: Colors.white70)),
              ],
            ),
          ),
          BlocBuilder<UserBloc, UserState>(
            builder: (context, state) => GestureDetector(
              onTap: state.isLoading
                  ? null
                  : () => context.read<UserBloc>().add(UsersFetchRequested()),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: state.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded,
                        color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Ism, lavozim bo'yicha qidirish...",
            hintStyle: const TextStyle(color: Colors.white60, fontSize: 14),
            prefixIcon:
                const Icon(Icons.search, color: Colors.white60, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    child:
                        const Icon(Icons.close, color: Colors.white60, size: 18),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSummary() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state.users.isEmpty) return const SizedBox(height: 20);
        final total = state.users.length;
        final admins = state.users.where((u) => u.isAdmin).length;
        final hrs = state.users.where((u) => u.isHR).length;
        final employees = state.users.where((u) => u.isEmployee).length;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Row(
            children: [
              _buildStatChip('Jami', total.toString(), Colors.white),
              const SizedBox(width: 10),
              _buildStatChip(
                  'Admin', admins.toString(), Colors.orange.shade200),
              const SizedBox(width: 10),
              _buildStatChip('HR', hrs.toString(), Colors.purple.shade200),
              const SizedBox(width: 10),
              _buildStatChip(
                  'Xodim', employees.toString(), Colors.green.shade200),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatChip(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(count,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style:
                    const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCard(Employee employee) {
    final initials = _getInitials(employee.name);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => EmployeeDetailPage(employee: employee)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildAvatarCircle(employee, initials),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.name,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    employee.position,
                    style: const TextStyle(color: Colors.black45, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildRoleBadge(employee),
                      const SizedBox(width: 8),
                      _buildShiftChip(employee),
                    ],
                  ),
                  if (employee.rbacRoles.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: employee.rbacRoles
                          .map((r) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.indigo.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: Colors.indigo.withValues(alpha: 0.2)),
                                ),
                                child: Text(
                                  r,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.indigo,
                                      fontWeight: FontWeight.w500),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF377796).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF377796), size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarCircle(Employee employee, String initials) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: _roleColor(employee).withValues(alpha: 0.12),
          backgroundImage: employee.profileImageUrl != null
              ? NetworkImage(employee.profileImageUrl!)
              : null,
          child: employee.profileImageUrl == null
              ? Text(initials,
                  style: TextStyle(
                      color: _roleColor(employee),
                      fontWeight: FontWeight.bold,
                      fontSize: 15))
              : null,
        ),
        if (employee.isAdmin || employee.isHR)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: _roleColor(employee),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRoleBadge(Employee employee) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _roleColor(employee).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _roleLabel(employee),
        style: TextStyle(
            color: _roleColor(employee),
            fontSize: 11,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildShiftChip(Employee employee) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _shiftLabel(employee),
        style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
      ),
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: List.generate(5, (index) => _buildShimmerCard()),
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    height: 13,
                    width: 130,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(6))),
                const SizedBox(height: 8),
                Container(
                    height: 11,
                    width: 90,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(6))),
                const SizedBox(height: 10),
                Container(
                    height: 20,
                    width: 60,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.people_outline,
                size: 48, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          const Text('Xodimlar topilmadi',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          const Text("Qidiruvni o'zgartiring",
              style: TextStyle(color: Colors.white60, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildError(UserState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.error_outline, size: 48, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Text(
            state.errorMessage ?? 'Xatolik yuz berdi',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () =>
                context.read<UserBloc>().add(UsersFetchRequested()),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Qayta urinish',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  List<Employee> _filterUsers(List<Employee> users) {
    if (_searchQuery.isEmpty) return users;
    return users.where((u) {
      return u.name.toLowerCase().contains(_searchQuery) ||
          u.position.toLowerCase().contains(_searchQuery) ||
          (u.email?.toLowerCase().contains(_searchQuery) ?? false);
    }).toList();
  }

  String _getInitials(String name) {
    return name
        .trim()
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  Color _roleColor(Employee e) {
    if (e.isAdmin) return Colors.orange.shade700;
    if (e.isHR) return Colors.purple;
    return const Color(0xFF377796);
  }

  String _roleLabel(Employee e) {
    if (e.isAdmin) return 'Admin';
    if (e.isHR) return 'HR Menejer';
    return 'Xodim';
  }

  String _shiftLabel(Employee e) {
    switch (e.shiftType) {
      case ShiftType.fullTime:
        return 'Full-time';
      case ShiftType.partTime:
        return 'Part-time';
      case ShiftType.remote:
        return 'Remote';
    }
  }
}