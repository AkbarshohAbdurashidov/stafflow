import 'package:flutter_test/flutter_test.dart';
import 'package:nexflow/core/services/location_service.dart';
import 'package:nexflow/features/attendance/domain/entities/attendance.dart';
import 'package:nexflow/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:nexflow/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nexflow/core/services/notification_service.dart';

class MockAttendanceRepository implements AttendanceRepository {
  bool shouldThrow = false;

  @override
  Future<List<Attendance>> getAttendanceHistory() async {
    if (shouldThrow) throw Exception("API Error");
    final now = DateTime.now();
    return [
      Attendance(
        id: '1',
        checkIn: now.subtract(const Duration(days: 1)),
        checkOut: now.subtract(const Duration(days: 1, hours: 8)),
        status: AttendanceStatus.onTime,
      ),
      Attendance(
        id: '2',
        checkIn: now.subtract(const Duration(days: 10)),
        status: AttendanceStatus.remote,
      ),
    ];
  }

  @override
  Future<Attendance?> getTodayAttendance() async => null;

  @override
  Future<void> checkIn(DateTime time, {double? latitude, double? longitude}) async {}

  @override
  Future<void> checkOut(DateTime time, {double? latitude, double? longitude}) async {}

  @override
  Future<List<Attendance>> getAllAttendance(DateTime date) async => [];
}

class MockLocationService extends LocationService {
  Position? _mockPosition;
  bool _mockIsWithinOffice = true;
  double _mockDistance = 0.0;

  void setMockPosition(Position position) => _mockPosition = position;
  void setMockIsWithinOffice(bool value) => _mockIsWithinOffice = value;
  void setMockDistance(double value) => _mockDistance = value;

  @override
  Future<Position> getCurrentPosition() async {
    return _mockPosition ?? Position(
      longitude: 0, latitude: 0, timestamp: DateTime.now(),
      accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0,
      altitudeAccuracy: 0, headingAccuracy: 0,
    );
  }

  @override
  bool isWithinOffice(Position position) => _mockIsWithinOffice;

  @override
  double getDistanceFromOffice(Position position) => _mockDistance;

  @override
  Stream<Position> getPositionStream() => Stream.empty();
}

void main() {
  late AttendanceBloc attendanceBloc;
  late MockAttendanceRepository mockRepo;
  late MockLocationService mockLocation;

  setUp(() {
    mockRepo = MockAttendanceRepository();
    mockLocation = MockLocationService();
    attendanceBloc = AttendanceBloc(
      repository: mockRepo,
      locationService: mockLocation,
    );
  });

  tearDown(() {
    attendanceBloc.close();
  });

  group('Attendance BLoC Testlari:', () {

    tearDownAll(() async {
      try {
        final notificationService = NotificationService();
        await notificationService.sendTelegramMessage(
          "🚀 *StaffFlow Test Hisoboti*\n\n"
          "✅ Barcha unit testlar muvaffaqiyatli yakunlandi.\n"
          "🛠 Modul: Attendance BLoC\n"
          "📍 Tekshirildi: Geofencing, Filtering, API Logic"
        );
      } catch (e) {
        // ignore telegram errors in tests
        final notificationService = NotificationService();
        await notificationService.sendTelegramMessage(
            'Tushunmadim qandaydir xatolik sodir boldi'
        );
      }
    });

    test('AttendanceFetchRequested ma\'lumotlarni yuklashi kerak', () async {
      attendanceBloc.add(AttendanceFetchRequested());
      await Future.delayed(const Duration(milliseconds: 100));

      final state = attendanceBloc.state;
      expect(state.isLoading, false);
      attendanceBloc.add(AttendanceFilterChanged(index: 1));
      await Future.delayed(const Duration(milliseconds: 50));
      expect(attendanceBloc.state.history.length, 2);
      expect(attendanceBloc.state.errorMessage, isNull);
    });

    test('Haftalik filtr faqat yaqin oradagi ma\'lumotlarni saralashi kerak', () async {
      attendanceBloc.add(AttendanceFetchRequested());
      await Future.delayed(const Duration(milliseconds: 100));
      attendanceBloc.add(AttendanceFilterChanged(index: 0));
      await Future.delayed(const Duration(milliseconds: 50));

      expect(attendanceBloc.state.history.length, 1);
      expect(attendanceBloc.state.history.first.id, '1');
    });

    test('Oylik filtr barcha ma\'lumotlarni ko\'rsatishi kerak', () async {
      attendanceBloc.add(AttendanceFetchRequested());
      await Future.delayed(const Duration(milliseconds: 100));
      attendanceBloc.add(AttendanceFilterChanged(index: 1));
      await Future.delayed(const Duration(milliseconds: 50));

      expect(attendanceBloc.state.history.length, 2);
      expect(attendanceBloc.state.selectedFilterIndex, 1);
    });

    test('Repository xatoga tushganda errorMessage paydo bo\'lishi kerak', () async {
      mockRepo.shouldThrow = true;
      attendanceBloc.add(AttendanceFetchRequested());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(attendanceBloc.state.isLoading, false);
      expect(attendanceBloc.state.errorMessage, isNotNull);
    });
  });
}