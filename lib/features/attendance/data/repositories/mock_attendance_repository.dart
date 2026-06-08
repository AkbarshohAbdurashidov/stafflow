import '../../domain/entities/attendance.dart';
import '../../domain/repositories/attendance_repository.dart';

class MockAttendanceRepository implements AttendanceRepository {
  @override
  Future<List<Attendance>> getAttendanceHistory() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.generate(
      10,
      (index) => Attendance(
        id: 'att_$index',
        checkIn: DateTime.now().subtract(Duration(days: index, hours: 9)),
        checkOut: DateTime.now().subtract(Duration(days: index, hours: 1)),
        status: index % 3 == 0 ? AttendanceStatus.late : AttendanceStatus.onTime,
        officeLocation: 'Main Office',
      ),
    );
  }

  @override
  Future<Attendance?> getTodayAttendance() async {
    return null; // Simulate not checked in yet
  }

  @override
  Future<void> checkIn(DateTime time, {double? latitude, double? longitude}) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<void> checkOut(DateTime time, {double? latitude, double? longitude}) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<List<Attendance>> getAllAttendance(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Attendance(
        id: '1',
        checkIn: DateTime.now().subtract(const Duration(hours: 1)),
        status: AttendanceStatus.late,
        officeLocation: 'Ofis',
      ),
      Attendance(
        id: '2',
        checkIn: DateTime.now().subtract(const Duration(hours: 2)),
        status: AttendanceStatus.onTime,
        officeLocation: 'Ofis',
      ),
    ];
  }
}
