import '../entities/shift.dart';
import '../entities/shift_assignment.dart';

abstract class ShiftRepository {
  Future<List<Shift>> getShifts();
  Future<Shift> createShift({
    required String name,
    required String startTime,
    required String endTime,
    String? description,
  });
  Future<Shift> updateShift({
    required int shiftId,
    required String name,
    required String startTime,
    required String endTime,
    String? description,
  });
  Future<ShiftAssignment> assignShift({
    required int userId,
    required int shiftId,
    required String date,
  });
  Future<List<ShiftAssignment>> getAssignments({String? targetDate});
  Future<List<ShiftAssignment>> getEmployeeHistory(int userId);
}
