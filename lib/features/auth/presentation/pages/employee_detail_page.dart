import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/main_background.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/user_bloc.dart';
import '../../domain/entities/employee.dart';

class EmployeeDetailPage extends StatefulWidget {
  final Employee employee;

  const EmployeeDetailPage({super.key, required this.employee});

  @override
  State<EmployeeDetailPage> createState() => _EmployeeDetailPageState();
}

class _EmployeeDetailPageState extends State<EmployeeDetailPage> {
  late Employee _employee;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthBloc>().state.currentUser;
    final canEdit = currentUser != null &&
        (currentUser.isAdmin || currentUser.isHR) &&
        currentUser.id != _employee.id;

    return BlocListener<UserBloc, UserState>(
      listenWhen: (prev, curr) => curr.updateSuccess && !prev.updateSuccess,
      listener: (context, state) {
        final updated = state.users.where((u) => u.id == _employee.id).firstOrNull;
        if (updated != null) setState(() => _employee = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Xodim ma\'lumotlari yangilandi'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: MainBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildTopBar(context, canEdit, currentUser)),
                SliverToBoxAdapter(child: _buildProfileCard()),
                SliverToBoxAdapter(child: _buildContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool canEdit, Employee? currentUser) {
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
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xodim ma\'lumotlari',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                Text('To\'liq profil', style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          if (canEdit)
            GestureDetector(
              onTap: () => _showEditBottomSheet(context, currentUser!),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
              ),
            ),
        ],
      ),
    );
  }

  void _showEditBottomSheet(BuildContext context, Employee currentUser) {
    final positionController = TextEditingController(text: _employee.position);
    UserRole selectedRole = _employee.role;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF377796).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.edit_rounded, color: Color(0xFF377796), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Xodimni tahrirlash',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                        Text(_employee.name,
                            style: const TextStyle(fontSize: 13, color: Colors.black45)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('LAVOZIM',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                        color: Colors.black38, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: positionController,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Lavozim kiritilishi shart' : null,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A237E)),
                  decoration: InputDecoration(
                    hintText: 'Masalan: Flutter Developer',
                    hintStyle: const TextStyle(color: Colors.black38, fontWeight: FontWeight.normal),
                    prefixIcon: const Icon(Icons.work_outline_rounded, color: Color(0xFF377796), size: 22),
                    filled: true,
                    fillColor: const Color(0xFFF5F7FA),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF377796), width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.red, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.red, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('ROL',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                        color: Colors.black38, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: currentUser.isHR
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.lock_rounded, color: Colors.white, size: 16),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Rol o\'zgartirish faqat Admin uchun ruxsat etilgan',
                                      style: TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: const Color(0xFFB71C1C),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: currentUser.isHR
                          ? const Color(0xFFF5F7FA).withValues(alpha: 0.6)
                          : const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(14),
                      border: currentUser.isHR
                          ? Border.all(color: Colors.grey.withValues(alpha: 0.3))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            color: currentUser.isHR ? Colors.black26 : const Color(0xFF377796),
                            size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: currentUser.isAdmin
                              ? DropdownButtonHideUnderline(
                                  child: DropdownButton<UserRole>(
                                    value: selectedRole,
                                    isExpanded: true,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A237E)),
                                    items: const [
                                      DropdownMenuItem(value: UserRole.employee, child: Text('Xodim')),
                                      DropdownMenuItem(value: UserRole.hrManager, child: Text('HR Menejer')),
                                      DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
                                    ],
                                    onChanged: (v) => setModalState(() => selectedRole = v!),
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _roleLabel(selectedRole),
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black38),
                                        ),
                                      ),
                                      const Icon(Icons.lock_outline_rounded,
                                          size: 16, color: Colors.black26),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: state.isLoading
                            ? null
                            : () {
                                if (!formKey.currentState!.validate()) return;
                                final data = <String, dynamic>{
                                  'position': positionController.text.trim(),
                                };
                                if (currentUser.isAdmin) {
                                  data['role'] = _roleToString(selectedRole);
                                }
                                context.read<UserBloc>().add(
                                  UserEmployeeUpdateRequested(
                                    employeeId: _employee.id,
                                    data: data,
                                  ),
                                );
                                Navigator.pop(ctx);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF377796),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              const Color(0xFF377796).withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: state.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text('Saqlash',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final initials = _employee.name
        .trim()
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join()
        .toUpperCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: _roleColor().withValues(alpha: 0.12),
                  backgroundImage: _employee.profileImageUrl != null
                      ? NetworkImage(_employee.profileImageUrl!)
                      : null,
                  child: _employee.profileImageUrl == null
                      ? Text(initials,
                          style: TextStyle(
                              color: _roleColor(),
                              fontWeight: FontWeight.bold,
                              fontSize: 22))
                      : null,
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _roleColor(),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _employee.name,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _employee.position,
                    style: const TextStyle(color: Colors.black45, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildBadge(_roleLabel(_employee.role), _roleColor()),
                      const SizedBox(width: 8),
                      _buildBadge(_shiftLabel(), Colors.blueGrey),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final currencyFormat = NumberFormat.currency(
        locale: 'uz', symbol: "so'm", decimalDigits: 0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSalaryBanner(currencyFormat),
          const SizedBox(height: 20),
          _buildSectionLabel('Shaxsiy ma\'lumotlar'),
          const SizedBox(height: 10),
          _buildCard([
            if (_employee.email != null)
              _buildRow(Icons.email_outlined, 'Email', _employee.email!),
            if (_employee.phone != null)
              _buildRow(Icons.phone_outlined, 'Telefon', _employee.phone!),
            if (_employee.email == null && _employee.phone == null)
              _buildRow(Icons.person_outline, 'Ism', _employee.name),
          ]),
          const SizedBox(height: 20),
          _buildSectionLabel('Ish ma\'lumotlari'),
          const SizedBox(height: 10),
          _buildCard([
            _buildRow(Icons.work_outline, 'Lavozim', _employee.position),
            _buildRowWidget(
                Icons.shield_outlined,
                'Rol',
                _buildBadge(_roleLabel(_employee.role), _roleColor())),
            _buildRowWidget(
                Icons.schedule_outlined,
                'Ish rejimi',
                _buildBadge(_shiftLabel(), Colors.blueGrey)),
            if (_employee.expectedMonthlyHours != null)
              _buildRow(Icons.timer_outlined, 'Oylik soat',
                  '${_employee.expectedMonthlyHours} soat'),
          ]),
        ],
      ),
    );
  }

  Widget _buildSalaryBanner(NumberFormat fmt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF377796).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined,
                color: Color(0xFF377796), size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Asosiy maosh',
                  style: TextStyle(color: Colors.black45, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                fmt.format(_employee.baseSalary),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white70,
            letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildCard(List<Widget> rows) {
    final nonEmpty = rows.where((w) => w is! SizedBox).toList();
    if (nonEmpty.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final isLast = entry.key == rows.length - 1;
          return Column(
            children: [
              entry.value,
              if (!isLast)
                Divider(
                    height: 1,
                    indent: 56,
                    endIndent: 20,
                    color: Colors.grey.withValues(alpha: 0.15)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: const Color(0xFF377796).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF377796), size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.black38,
                        fontSize: 11,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A237E))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowWidget(IconData icon, String label, Widget valueWidget) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: const Color(0xFF377796).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF377796), size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.black38,
                        fontSize: 11,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                valueWidget,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Color _roleColor() {
    if (_employee.isAdmin) return Colors.orange.shade700;
    if (_employee.isHR) return Colors.purple;
    return const Color(0xFF377796);
  }


  String _roleLabel(UserRole role) {
    if (role == UserRole.admin) return 'Admin';
    if (role == UserRole.hrManager) return 'HR Menejer';
    return 'Xodim';
  }

  String _shiftLabel() {
    switch (_employee.shiftType) {
      case ShiftType.fullTime:
        return 'Full-time';
      case ShiftType.partTime:
        return 'Part-time';
      case ShiftType.remote:
        return 'Remote';
    }
  }

  String _roleToString(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.hrManager:
        return 'hr_manager';
      case UserRole.employee:
        return 'employee';
    }
  }
}
