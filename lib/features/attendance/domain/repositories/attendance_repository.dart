import '../entities/attendance.dart';

abstract class AttendanceRepository {
  Future<List<Attendance>> getAttendanceHistory();
  Future<Attendance?> getTodayAttendance();
  Future<void> checkIn(DateTime time, {double? latitude, double? longitude});
  Future<void> checkOut(DateTime time, {double? latitude, double? longitude});
  Future<List<Attendance>> getAllAttendance(DateTime date);
}
