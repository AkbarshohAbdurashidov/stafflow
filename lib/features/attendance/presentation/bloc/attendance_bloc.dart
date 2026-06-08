import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/core/services/location_service.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/repositories/attendance_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class AttendanceEvent {}

class AttendanceFetchRequested extends AttendanceEvent {}

class AllAttendanceFetchRequested extends AttendanceEvent {
  final DateTime date;
  AllAttendanceFetchRequested({required this.date});
}

class CheckInRequested extends AttendanceEvent {
  final DateTime dateTime;
  CheckInRequested({required this.dateTime});
}

class CheckOutRequested extends AttendanceEvent {}

class AttendanceFilterChanged extends AttendanceEvent {
  final int index;
  AttendanceFilterChanged({required this.index});
}

class LocationTrackingStarted extends AttendanceEvent {}

class _LocationUpdated extends AttendanceEvent {
  final bool isInsideGeofence;
  final double currentDistance;
  _LocationUpdated({required this.isInsideGeofence, required this.currentDistance});
}

class AttendanceErrorCleared extends AttendanceEvent {}

// ─── State ────────────────────────────────────────────────────────────────────
const _attAbsent = Object();

class AttendanceState {
  final List<Attendance> allHistory;
  final List<Attendance> allEmployeesAttendance;
  final Attendance? todayAttendance;
  final bool isLoading;
  final String? errorMessage;
  final bool isInsideGeofence;
  final double? currentDistance;
  final int selectedFilterIndex;

  const AttendanceState({
    this.allHistory = const [],
    this.allEmployeesAttendance = const [],
    this.todayAttendance,
    this.isLoading = false,
    this.errorMessage,
    this.isInsideGeofence = false,
    this.currentDistance,
    this.selectedFilterIndex = 0,
  });

  List<Attendance> get history {
    if (selectedFilterIndex == 0) {
      final now = DateTime.now();
      final lastWeek = now.subtract(const Duration(days: 7));
      return allHistory
          .where((a) => a.checkIn != null && a.checkIn!.isAfter(lastWeek))
          .toList();
    }
    return allHistory;
  }

  AttendanceState copyWith({
    List<Attendance>? allHistory,
    List<Attendance>? allEmployeesAttendance,
    Object? todayAttendance = _attAbsent,
    bool? isLoading,
    Object? errorMessage = _attAbsent,
    bool? isInsideGeofence,
    Object? currentDistance = _attAbsent,
    int? selectedFilterIndex,
  }) {
    return AttendanceState(
      allHistory: allHistory ?? this.allHistory,
      allEmployeesAttendance:
          allEmployeesAttendance ?? this.allEmployeesAttendance,
      todayAttendance: todayAttendance == _attAbsent
          ? this.todayAttendance
          : todayAttendance as Attendance?,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage == _attAbsent
          ? this.errorMessage
          : errorMessage as String?,
      isInsideGeofence: isInsideGeofence ?? this.isInsideGeofence,
      currentDistance: currentDistance == _attAbsent
          ? this.currentDistance
          : currentDistance as double?,
      selectedFilterIndex: selectedFilterIndex ?? this.selectedFilterIndex,
    );
  }
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository repository;
  final LocationService locationService;
  StreamSubscription? _locationSub;

  AttendanceBloc({
    required this.repository,
    required this.locationService,
  }) : super(const AttendanceState()) {
    on<AttendanceFetchRequested>(_onFetchRequested);
    on<AllAttendanceFetchRequested>(_onAllFetchRequested);
    on<CheckInRequested>(_onCheckIn);
    on<CheckOutRequested>(_onCheckOut);
    on<AttendanceFilterChanged>(_onFilterChanged);
    on<LocationTrackingStarted>(_onLocationTrackingStarted);
    on<_LocationUpdated>(_onLocationUpdated);
    on<AttendanceErrorCleared>(_onErrorCleared);
  }

  Future<void> _onFetchRequested(
      AttendanceFetchRequested event, Emitter<AttendanceState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final history = await repository.getAttendanceHistory();
      final today = await repository.getTodayAttendance();
      emit(state.copyWith(
        allHistory: history,
        todayAttendance: today,
        isLoading: false,
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: "Ma'lumotlarni yuklashda xatolik yuz berdi",
      ));
    }
  }

  Future<void> _onAllFetchRequested(
      AllAttendanceFetchRequested event, Emitter<AttendanceState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final all = await repository.getAllAttendance(event.date);
      emit(state.copyWith(allEmployeesAttendance: all, isLoading: false));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: "Barcha xodimlar davomatini yuklashda xatolik",
      ));
    }
  }

  Future<void> _onCheckIn(
      CheckInRequested event, Emitter<AttendanceState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final position = await locationService.getCurrentPosition();
      final isNearOffice = locationService.isWithinOffice(position);

      if (!isNearOffice) {
        final distance = locationService.getDistanceFromOffice(position);
        emit(state.copyWith(
          isLoading: false,
          errorMessage:
              "Siz ofisda emassiz. Masofa: ${distance.toStringAsFixed(0)}m",
        ));
        return;
      }

      await repository.checkIn(
        DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
      );

      final history = await repository.getAttendanceHistory();
      final today = await repository.getTodayAttendance();
      emit(state.copyWith(
        allHistory: history,
        todayAttendance: today,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onCheckOut(
      CheckOutRequested event, Emitter<AttendanceState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      final position = await locationService.getCurrentPosition();
      await repository.checkOut(
        DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
      );

      final history = await repository.getAttendanceHistory();
      final today = await repository.getTodayAttendance();
      emit(state.copyWith(
        allHistory: history,
        todayAttendance: today,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onFilterChanged(
      AttendanceFilterChanged event, Emitter<AttendanceState> emit) {
    emit(state.copyWith(selectedFilterIndex: event.index));
  }

  void _onLocationTrackingStarted(
      LocationTrackingStarted event, Emitter<AttendanceState> emit) {
    _locationSub?.cancel();
    _locationSub = locationService.getPositionStream().listen((position) {
      add(_LocationUpdated(
        isInsideGeofence: locationService.isWithinOffice(position),
        currentDistance: locationService.getDistanceFromOffice(position),
      ));
    });
  }

  void _onLocationUpdated(
      _LocationUpdated event, Emitter<AttendanceState> emit) {
    emit(state.copyWith(
      isInsideGeofence: event.isInsideGeofence,
      currentDistance: event.currentDistance,
    ));
  }

  void _onErrorCleared(
      AttendanceErrorCleared event, Emitter<AttendanceState> emit) {
    emit(state.copyWith(errorMessage: null));
  }

  @override
  Future<void> close() {
    _locationSub?.cancel();
    return super.close();
  }
}