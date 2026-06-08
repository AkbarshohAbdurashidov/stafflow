import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/attendance_bloc.dart';
import '../../domain/entities/attendance.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceBloc>().add(AttendanceFetchRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<AttendanceBloc, AttendanceState>(
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Color(0xFF377796), size: 22),
                      ),
                      const Text(
                        'Ish jadvali',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notifications_none,
                            color: Color(0xFF377796), size: 22),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Platform.isIOS
                      ? CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            CupertinoSliverRefreshControl(
                              onRefresh: () async => context
                                  .read<AttendanceBloc>()
                                  .add(AttendanceFetchRequested()),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20),
                              sliver: SliverList(
                                delegate: SliverChildListDelegate([
                                  const SizedBox(height: 15),
                                  _buildSegmentedControl(state),
                                  const SizedBox(height: 20),
                                  _buildWeeklyPlanCard(),
                                  const SizedBox(height: 25),
                                  _buildHorizontalShifts(state),
                                  const SizedBox(height: 25),
                                  const Text(
                                    'Kelgusi smenalar',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87),
                                  ),
                                  const SizedBox(height: 15),
                                  _buildUpcomingList(state),
                                  const SizedBox(height: 20),
                                ]),
                              ),
                            ),
                          ],
                        )
                      : RefreshIndicator(
                          onRefresh: () async => context
                              .read<AttendanceBloc>()
                              .add(AttendanceFetchRequested()),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 15),
                                _buildSegmentedControl(state),
                                const SizedBox(height: 20),
                                _buildWeeklyPlanCard(),
                                const SizedBox(height: 25),
                                _buildHorizontalShifts(state),
                                const SizedBox(height: 25),
                                const Text(
                                  'Kelgusi smenalar',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87),
                                ),
                                const SizedBox(height: 15),
                                _buildUpcomingList(state),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSegmentedControl(AttendanceState state) {
    return Container(
      height: 45,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSegmentItem(state, 0, 'Hafta'),
          _buildSegmentItem(state, 1, 'Oy'),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(
      AttendanceState state, int index, String label) {
    final isSelected = state.selectedFilterIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => context
            .read<AttendanceBloc>()
            .add(AttendanceFilterChanged(index: index)),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF377796)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected ? Colors.white : const Color(0xFF377796),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyPlanCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BU HAFTA REJASI',
            style: TextStyle(
                color: Color(0xFF377796),
                fontSize: 11,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '32 / 40 soat',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A4D66)),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  'Qolgan: 8 soat',
                  style:
                      TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 32 / 40,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF377796)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalShifts(AttendanceState state) {
    if (state.isLoading && state.history.isEmpty) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children:
              List.generate(3, (index) => const ShiftCardShimmer()),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildShiftCard(
            day: 'Dush',
            date: '8 May',
            type: 'Full-time',
            time: '09:00 - 18:00',
            status: 'Bajarildi',
            statusColor: Colors.teal,
            icon: Icons.business_center_outlined,
          ),
          _buildShiftCard(
            day: 'Sesh',
            date: 'Bugun, 9 May',
            type: 'Remote',
            time: '10:00 - 14:00',
            status: 'Jarayonda',
            statusColor: Colors.blue[800]!,
            icon: Icons.laptop_mac,
            isActive: true,
            highlightColor: Colors.orange[800],
          ),
        ],
      ),
    );
  }

  Widget _buildShiftCard({
    required String day,
    required String date,
    required String type,
    required String time,
    required String status,
    required Color statusColor,
    required IconData icon,
    bool isActive = false,
    Color? highlightColor,
  }) {
    return Container(
      width: 175,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(22),
        boxShadow: isActive
            ? [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5))
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(day,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isActive
                          ? const Color(0xFF377796)
                          : Colors.black45)),
              Text(date,
                  style: const TextStyle(
                      color: Colors.black38, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(icon,
                  size: 16,
                  color: highlightColor ??
                      const Color(0xFF377796)
                          .withValues(alpha: 0.5)),
              const SizedBox(width: 6),
              Text(type,
                  style: TextStyle(
                      color:
                          highlightColor ?? const Color(0xFF377796),
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Text(time,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A4D66))),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(
                  isActive
                      ? Icons.access_time
                      : Icons.check_circle_outline,
                  size: 14,
                  color: statusColor),
              const SizedBox(width: 6),
              Text(status,
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingList(AttendanceState state) {
    if (state.isLoading) {
      return const TransactionListShimmer();
    }

    if (state.history.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text("Ma'lumotlar topilmadi",
              style: TextStyle(color: Colors.black38)),
        ),
      );
    }

    return Column(
      children: state.history.map((attendance) {
        final dateLabel =
            _getRelativeDateLabel(attendance.checkIn ?? DateTime.now());
        final timeRange =
            "${_formatTime(attendance.checkIn)} - ${_formatTime(attendance.checkOut)}";
        final isDone = attendance.checkOut != null;

        return _buildUpcomingItem(
          title: dateLabel,
          subtitle:
              "${_getStatusText(attendance.status)}, $timeRange",
          icon: _getStatusIcon(attendance.status),
          trailing: isDone
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Bajarildi',
                        style: TextStyle(
                            color: Colors.black38, fontSize: 12)),
                    SizedBox(width: 4),
                    Icon(Icons.check,
                        size: 16, color: Colors.black26),
                  ],
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF377796),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('Tasdiqlash',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                      SizedBox(width: 4),
                      Icon(Icons.check_circle_outline,
                          size: 14, color: Colors.white),
                    ],
                  ),
                ),
        );
      }).toList(),
    );
  }

  IconData _getStatusIcon(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.remote:
        return Icons.laptop_mac;
      case AttendanceStatus.late:
        return Icons.access_time;
      default:
        return Icons.business_center_outlined;
    }
  }

  String _getStatusText(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.onTime:
        return "Full-time";
      case AttendanceStatus.late:
        return "Kechikish";
      case AttendanceStatus.remote:
        return "Remote";
      case AttendanceStatus.absent:
        return "Kelmagan";
    }
  }

  Widget _buildUpcomingItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12)),
            child:
                Icon(icon, color: const Color(0xFF1A4D66), size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.black38, fontSize: 12)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1A4D66))),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return "00:00";
    return DateFormat('HH:mm').format(time);
  }

  String _getRelativeDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) return "Bugun";
    if (checkDate == yesterday) return "Kecha";
    if (checkDate == tomorrow) return "Ertaga";
    return DateFormat('d MMMM').format(date);
  }
}
