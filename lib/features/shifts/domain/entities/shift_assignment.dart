import 'shift.dart';

class ShiftAssignment {
  final int id;
  final int userId;
  final int shiftId;
  final DateTime date;
  final DateTime createdAt;
  final Shift shift;

  const ShiftAssignment({
    required this.id,
    required this.userId,
    required this.shiftId,
    required this.date,
    required this.createdAt,
    required this.shift,
  });
}
