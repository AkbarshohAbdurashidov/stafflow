import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/main_background.dart';
import '../../../auth/presentation/bloc/user_bloc.dart';
import '../../../auth/domain/entities/employee.dart';
import '../bloc/shift_bloc.dart';
import '../../domain/entities/shift.dart';
import '../../domain/entities/shift_assignment.dart';

class ShiftManagementPage extends StatefulWidget {
  const ShiftManagementPage({super.key});

  @override
  State<ShiftManagementPage> createState() => _ShiftManagementPageState();
}

class _ShiftManagementPageState extends State<ShiftManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShiftBloc>().add(ShiftsFetchRequested());
      context.read<ShiftBloc>().add(
            AssignmentsFetchRequested(targetDate: _dateStr(_selectedDate)),
          );
      context.read<UserBloc>().add(UsersFetchRequested());
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShiftBloc, ShiftState>(
      listenWhen: (prev, curr) =>
          (curr.saveSuccess && !prev.saveSuccess) ||
          (curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        if (state.saveSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Text('Muvaffaqiyatli saqlandi',
                    style: TextStyle(fontWeight: FontWeight.w500)),
              ]),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
          context.read<ShiftBloc>().add(ShiftErrorCleared());
        }
      },
      child: MainBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _ShiftsTab(
                        onRefresh: () =>
                            context.read<ShiftBloc>().add(ShiftsFetchRequested()),
                        onEdit: (shift) => _showShiftForm(context, shift),
                      ),
                      _AssignmentsTab(
                        selectedDate: _selectedDate,
                        onDateChanged: (date) {
                          setState(() => _selectedDate = date);
                          context.read<ShiftBloc>().add(
                                AssignmentsFetchRequested(
                                    targetDate: _dateStr(date)),
                              );
                        },
                        onRefresh: () => context.read<ShiftBloc>().add(
                              AssignmentsFetchRequested(
                                  targetDate: _dateStr(_selectedDate)),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: _buildFAB(),
        ),
      ),
    );
  }

  // ─── Top bar ─────────────────────────────────────────────────────────────────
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
                Text('Smena Boshqaruvi',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text('HR — jadval va biriktirish',
                    style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          BlocBuilder<ShiftBloc, ShiftState>(
            builder: (context, state) => GestureDetector(
              onTap: state.isLoading
                  ? null
                  : () {
                      context.read<ShiftBloc>().add(ShiftsFetchRequested());
                      context.read<ShiftBloc>().add(AssignmentsFetchRequested(
                          targetDate: _dateStr(_selectedDate)));
                    },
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
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.refresh_rounded,
                        color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Tab bar (glass) ─────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF1A237E),
          unselectedLabelColor: Colors.white,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle:
              const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          indicator: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          tabs: const [
            Tab(text: 'Smena turlari'),
            Tab(text: 'Biriktirish'),
          ],
        ),
      ),
    );
  }

  // ─── FAB ─────────────────────────────────────────────────────────────────────
  Widget _buildFAB() {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        final isShiftsTab = _tabController.index == 0;
        return FloatingActionButton.extended(
          onPressed: () => isShiftsTab
              ? _showShiftForm(context, null)
              : _showAssignForm(context),
          backgroundColor: const Color(0xFF377796),
          foregroundColor: Colors.white,
          elevation: 4,
          icon: Icon(isShiftsTab ? Icons.add : Icons.person_add_rounded),
          label: Text(
            isShiftsTab ? 'Smena qo\'shish' : 'Biriktirish',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }

  void _showShiftForm(BuildContext context, Shift? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<ShiftBloc>(),
        child: _ShiftFormSheet(existing: existing),
      ),
    );
  }

  void _showAssignForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<ShiftBloc>()),
          BlocProvider.value(value: context.read<UserBloc>()),
        ],
        child: _AssignShiftSheet(defaultDate: _selectedDate),
      ),
    );
  }

  String _dateStr(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
}

// ─── Tab 1: Smena turlari ─────────────────────────────────────────────────────

class _ShiftsTab extends StatelessWidget {
  final VoidCallback onRefresh;
  final void Function(Shift) onEdit;

  const _ShiftsTab({required this.onRefresh, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShiftBloc, ShiftState>(
      builder: (context, state) {
        if (state.isLoading && state.shifts.isEmpty) {
          return _buildShimmer();
        }
        if (state.shifts.isEmpty) {
          return _buildEmpty();
        }
        return RefreshIndicator(
          color: const Color(0xFF1A237E),
          backgroundColor: Colors.white,
          onRefresh: () async => onRefresh(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: state.shifts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _ShiftCard(shift: state.shifts[i], onEdit: onEdit),
          ),
        );
      },
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: List.generate(4, (_) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(18),
          ),
        )),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.schedule_outlined,
                size: 48, color: Colors.white70),
          ),
          const SizedBox(height: 18),
          const Text('Smena turlari yo\'q',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          const Text('Yangi smena qo\'shish uchun + tugmasini bosing',
              style: TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    );
  }
}

// ─── Shift card ───────────────────────────────────────────────────────────────

class _ShiftCard extends StatelessWidget {
  final Shift shift;
  final void Function(Shift) onEdit;

  const _ShiftCard({required this.shift, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF377796).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.schedule_rounded,
                color: Color(0xFF377796), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shift.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1A237E)),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        size: 13, color: Colors.black38),
                    const SizedBox(width: 4),
                    Text(
                      '${shift.startTime} — ${shift.endTime}',
                      style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                if (shift.description != null &&
                    shift.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    shift.description!,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black38),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => onEdit(shift),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF377796).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.edit_rounded,
                  color: Color(0xFF377796), size: 17),
            ),
            tooltip: 'Tahrirlash',
          ),
        ],
      ),
    );
  }
}

// ─── Tab 2: Biriktirish ───────────────────────────────────────────────────────

class _AssignmentsTab extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback onRefresh;

  const _AssignmentsTab({
    required this.selectedDate,
    required this.onDateChanged,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildDateRow(context),
        Expanded(child: _buildList(context)),
      ],
    );
  }

  Widget _buildDateRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: selectedDate,
            firstDate: DateTime(2024),
            lastDate: DateTime(2030),
            builder: (ctx, child) => Theme(
              data: Theme.of(ctx).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFF1A237E),
                  onPrimary: Colors.white,
                ),
              ),
              child: child!,
            ),
          );
          if (picked != null) onDateChanged(picked);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.calendar_today_rounded,
                    color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              Text(
                DateFormat('dd MMMM yyyy').format(selectedDate),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14),
              ),
              const Spacer(),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Colors.white70, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, userState) {
        return BlocBuilder<ShiftBloc, ShiftState>(
          builder: (context, shiftState) {
            if (shiftState.isLoading && shiftState.assignments.isEmpty) {
              return _buildShimmer();
            }
            if (shiftState.assignments.isEmpty) {
              return _buildEmpty();
            }
            return RefreshIndicator(
              color: const Color(0xFF1A237E),
              backgroundColor: Colors.white,
              onRefresh: () async => onRefresh(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                itemCount: shiftState.assignments.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final a = shiftState.assignments[i];
                  final employee = userState.users
                      .where((u) => u.id == a.userId.toString())
                      .firstOrNull;
                  return _AssignmentCard(
                      assignment: a, employeeName: employee?.name);
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        children: List.generate(5, (_) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
          ),
        )),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.event_busy_outlined,
                size: 48, color: Colors.white70),
          ),
          const SizedBox(height: 18),
          const Text('Biriktirilgan smena yo\'q',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          const Text('Ushbu sana uchun smena biriktirilmagan',
              style: TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    );
  }
}

// ─── Assignment card ──────────────────────────────────────────────────────────

class _AssignmentCard extends StatelessWidget {
  final ShiftAssignment assignment;
  final String? employeeName;

  const _AssignmentCard({required this.assignment, this.employeeName});

  @override
  Widget build(BuildContext context) {
    final initials = employeeName != null
        ? employeeName!
            .trim()
            .split(' ')
            .map((w) => w.isNotEmpty ? w[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : '?';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor:
                const Color(0xFF1A237E).withValues(alpha: 0.1),
            child: Text(
              initials,
              style: const TextStyle(
                  color: Color(0xFF1A237E),
                  fontWeight: FontWeight.bold,
                  fontSize: 14),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employeeName ?? 'Xodim #${assignment.userId}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1A237E)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 12, color: Colors.black38),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${assignment.shift.name}  ·  ${assignment.shift.startTime}–${assignment.shift.endTime}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF377796).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              DateFormat('dd.MM').format(assignment.date),
              style: const TextStyle(
                  color: Color(0xFF377796),
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shift Form Bottom Sheet ──────────────────────────────────────────────────

class _ShiftFormSheet extends StatefulWidget {
  final Shift? existing;

  const _ShiftFormSheet({this.existing});

  @override
  State<_ShiftFormSheet> createState() => _ShiftFormSheetState();
}

class _ShiftFormSheetState extends State<_ShiftFormSheet> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  final _formKey = GlobalKey<FormState>();

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final s = widget.existing!;
      _nameCtrl.text = s.name;
      _descCtrl.text = s.description ?? '';
      _startTime = _parseTime(s.startTime);
      _endTime = _parseTime(s.endTime);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String t) {
    final parts = t.split(':');
    if (parts.length >= 2) {
      return TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 9,
          minute: int.tryParse(parts[1]) ?? 0);
    }
    return const TimeOfDay(hour: 9, minute: 0);
  }

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: const EdgeInsets.only(top: 60),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, 32 + bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF377796).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.schedule_rounded,
                        color: Color(0xFF377796), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _isEdit ? 'Smenani tahrirlash' : 'Yangi smena',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildField(_nameCtrl, 'Smena nomi', Icons.label_outline,
                  required: true),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTimePicker('Boshlanish', _startTime,
                        () async {
                      final t = await showTimePicker(
                          context: context, initialTime: _startTime);
                      if (t != null) setState(() => _startTime = t);
                    }),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTimePicker('Tugash', _endTime, () async {
                      final t = await showTimePicker(
                          context: context, initialTime: _endTime);
                      if (t != null) setState(() => _endTime = t);
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildField(
                  _descCtrl, 'Tavsif (ixtiyoriy)', Icons.description_outlined),
              const SizedBox(height: 24),
              BlocBuilder<ShiftBloc, ShiftState>(
                builder: (context, state) => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    onPressed: state.isSaving ? null : _submit,
                    child: state.isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(_isEdit ? 'Saqlash' : 'Yaratish',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    bool required = false,
  }) {
    return TextFormField(
      controller: ctrl,
      validator: required
          ? (v) =>
              (v == null || v.trim().isEmpty) ? 'Majburiy maydon' : null
          : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.black38, size: 20),
        filled: true,
        fillColor: const Color(0xFFF5F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildTimePicker(
      String label, TimeOfDay time, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6FA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_rounded,
                color: Colors.black38, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10, color: Colors.black38)),
                Text(
                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(0xFF1A237E)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isEdit) {
      context.read<ShiftBloc>().add(ShiftUpdateRequested(
            shiftId: widget.existing!.id,
            name: _nameCtrl.text.trim(),
            startTime: _fmtTime(_startTime),
            endTime: _fmtTime(_endTime),
            description: _descCtrl.text.trim().isEmpty
                ? null
                : _descCtrl.text.trim(),
          ));
    } else {
      context.read<ShiftBloc>().add(ShiftCreateRequested(
            name: _nameCtrl.text.trim(),
            startTime: _fmtTime(_startTime),
            endTime: _fmtTime(_endTime),
            description: _descCtrl.text.trim().isEmpty
                ? null
                : _descCtrl.text.trim(),
          ));
    }
    Navigator.of(context).pop();
  }
}

// ─── Assign Shift Bottom Sheet ────────────────────────────────────────────────

class _AssignShiftSheet extends StatefulWidget {
  final DateTime defaultDate;

  const _AssignShiftSheet({required this.defaultDate});

  @override
  State<_AssignShiftSheet> createState() => _AssignShiftSheetState();
}

class _AssignShiftSheetState extends State<_AssignShiftSheet> {
  Employee? _selectedEmployee;
  Shift? _selectedShift;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.defaultDate;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: const EdgeInsets.only(top: 60),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, 32 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF377796).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_add_rounded,
                      color: Color(0xFF377796), size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Smenaga biriktirish',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                final employees =
                    state.users.where((u) => u.isEmployee).toList();
                return _buildDropdown<Employee>(
                  label: 'Xodimni tanlang',
                  icon: Icons.person_rounded,
                  value: _selectedEmployee,
                  items: employees,
                  itemLabel: (e) => e.name,
                  secondaryLabel: (e) => e.position,
                  onChanged: (e) => setState(() => _selectedEmployee = e),
                );
              },
            ),
            const SizedBox(height: 12),
            BlocBuilder<ShiftBloc, ShiftState>(
              builder: (context, state) => _buildDropdown<Shift>(
                label: 'Smenani tanlang',
                icon: Icons.schedule_rounded,
                value: _selectedShift,
                items: state.shifts,
                itemLabel: (s) => s.name,
                secondaryLabel: (s) => '${s.startTime}–${s.endTime}',
                onChanged: (s) => setState(() => _selectedShift = s),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF1A237E),
                        onPrimary: Colors.white,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6FA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: Colors.black38, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('dd MMMM yyyy').format(_selectedDate),
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF1A237E),
                          fontWeight: FontWeight.w500),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down_rounded,
                        color: Colors.black38),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            BlocBuilder<ShiftBloc, ShiftState>(
              builder: (context, state) {
                final canSave =
                    _selectedEmployee != null && _selectedShift != null;
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canSave
                          ? const Color(0xFF377796)
                          : Colors.black12,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    onPressed:
                        (canSave && !state.isSaving) ? _submit : null,
                    child: state.isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_rounded, size: 18),
                              SizedBox(width: 8),
                              Text('Biriktirish',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15)),
                            ],
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required IconData icon,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    String Function(T)? secondaryLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Row(
            children: [
              Icon(icon, color: Colors.black38, size: 18),
              const SizedBox(width: 10),
              Text(label,
                  style: const TextStyle(
                      color: Colors.black38, fontSize: 14)),
            ],
          ),
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            itemLabel(item),
                            style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF1A237E),
                                fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (secondaryLabel != null)
                          Text(
                            secondaryLabel(item),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black38),
                          ),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _submit() {
    final userId = int.tryParse(_selectedEmployee!.id);
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Xodim ID noto\'g\'ri: ${_selectedEmployee!.id}'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    context.read<ShiftBloc>().add(ShiftAssignRequested(
          userId: userId,
          shiftId: _selectedShift!.id,
          date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        ));
    Navigator.of(context).pop();
  }
}
