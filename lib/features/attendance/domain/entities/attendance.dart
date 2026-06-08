enum AttendanceStatus { onTime, late, absent, remote }

class Attendance {
  final String id;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final AttendanceStatus status;
  final String? officeLocation;

  Attendance({
    required this.id,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.officeLocation,
  });
}
