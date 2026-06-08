import 'package:flutter/material.dart';

class StaffAttendanceCard extends StatelessWidget {
  const StaffAttendanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.groups_outlined, color: Colors.teal),
              SizedBox(width: 8),
              Text(
                'Bugungi davomat',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _AttendanceStat(label: 'Kelganlar', count: '12', color: Colors.green),
              _AttendanceStat(label: 'Kechikkanlar', count: '3', color: Colors.orange),
              _AttendanceStat(label: 'Kelmaganlar', count: '1', color: Colors.redAccent),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceStat extends StatelessWidget {
  final String label;
  final String count;
  final Color color;

  const _AttendanceStat({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}