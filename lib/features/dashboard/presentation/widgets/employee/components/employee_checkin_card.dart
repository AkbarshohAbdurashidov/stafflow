import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/features/attendance/presentation/bloc/attendance_bloc.dart';

class EmployeeCheckInCard extends StatelessWidget {
  const EmployeeCheckInCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, attendance) {
        final bool isCheckedIn = attendance.todayAttendance?.checkIn != null;
        final bool isCheckedOut = attendance.todayAttendance?.checkOut != null;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2F1).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            children: [
              Icon(
                isCheckedIn
                    ? Icons.check_circle
                    : Icons.access_time_filled,
                size: 40,
                color: isCheckedIn ? Colors.teal : const Color(0xFF455A64),
              ),
              const SizedBox(height: 15),
              Text(
                isCheckedOut
                    ? 'Bugungi ish yakunlandi'
                    : isCheckedIn
                        ? 'Siz ishdasiz'
                        : 'Bugun ishga keldingizmi?',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              if (!isCheckedOut)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        (isCheckedIn || attendance.isInsideGeofence)
                            ? () {
                                if (isCheckedIn) {
                                  context
                                      .read<AttendanceBloc>()
                                      .add(CheckOutRequested());
                                } else {
                                  context.read<AttendanceBloc>().add(
                                        CheckInRequested(
                                            dateTime: DateTime.now()),
                                      );
                                }
                              }
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCheckedIn
                          ? Colors.orange
                          : const Color(0xFF66BB6A),
                      disabledBackgroundColor: Colors.grey[300],
                      disabledForegroundColor: Colors.grey[600],
                      foregroundColor: Colors.white,
                      padding:
                          const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    child: Text(
                      isCheckedIn
                          ? 'Check-out qilish'
                          : 'Check-in qilish',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Geofence: ',
                      style: TextStyle(color: Colors.black54)),
                  Icon(
                    attendance.isInsideGeofence
                        ? Icons.check_circle
                        : Icons.error_outline,
                    color: attendance.isInsideGeofence
                        ? Colors.green[700]
                        : Colors.redAccent,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    attendance.isInsideGeofence
                        ? 'Ofisdasiz (2-qavat)'
                        : 'Ofis tashqarisidasiz',
                    style: TextStyle(
                      color: attendance.isInsideGeofence
                          ? Colors.green[700]
                          : Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (!attendance.isInsideGeofence &&
                  attendance.currentDistance != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Masofa: ${attendance.currentDistance!.toStringAsFixed(0)}m',
                    style: const TextStyle(
                        color: Colors.black45, fontSize: 11),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}