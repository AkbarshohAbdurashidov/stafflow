import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/shift.dart';
import '../../domain/entities/shift_assignment.dart';
import '../../domain/repositories/shift_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class ShiftEvent {}

class ShiftsFetchRequested extends ShiftEvent {}

class ShiftCreateRequested extends ShiftEvent {
  final String name;
  final String startTime;
  final String endTime;
  final String? description;
  ShiftCreateRequested({
    required this.name,
    required this.startTime,
    required this.endTime,
    this.description,
  });
}

class ShiftUpdateRequested extends ShiftEvent {
  final int shiftId;
  final String name;
  final String startTime;
  final String endTime;
  final String? description;
  ShiftUpdateRequested({
    required this.shiftId,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.description,
  });
}

class ShiftAssignRequested extends ShiftEvent {
  final int userId;
  final int shiftId;
  final String date;
  ShiftAssignRequested({required this.userId, required this.shiftId, required this.date});
}

class AssignmentsFetchRequested extends ShiftEvent {
  final String? targetDate;
  AssignmentsFetchRequested({this.targetDate});
}

class EmployeeHistoryFetchRequested extends ShiftEvent {
  final int userId;
  EmployeeHistoryFetchRequested(this.userId);
}

class ShiftErrorCleared extends ShiftEvent {}

// ─── State ────────────────────────────────────────────────────────────────────
const _shiftAbsent = Object();

class ShiftState {
  final List<Shift> shifts;
  final List<ShiftAssignment> assignments;
  final List<ShiftAssignment> employeeHistory;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final bool saveSuccess;

  const ShiftState({
    this.shifts = const [],
    this.assignments = const [],
    this.employeeHistory = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.saveSuccess = false,
  });

  ShiftState copyWith({
    List<Shift>? shifts,
    List<ShiftAssignment>? assignments,
    List<ShiftAssignment>? employeeHistory,
    bool? isLoading,
    bool? isSaving,
    Object? errorMessage = _shiftAbsent,
    bool? saveSuccess,
  }) {
    return ShiftState(
      shifts: shifts ?? this.shifts,
      assignments: assignments ?? this.assignments,
      employeeHistory: employeeHistory ?? this.employeeHistory,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage == _shiftAbsent ? this.errorMessage : errorMessage as String?,
      saveSuccess: saveSuccess ?? false,
    );
  }
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class ShiftBloc extends Bloc<ShiftEvent, ShiftState> {
  final ShiftRepository repository;

  ShiftBloc({required this.repository}) : super(const ShiftState()) {
    on<ShiftsFetchRequested>(_onShiftsFetch);
    on<ShiftCreateRequested>(_onShiftCreate);
    on<ShiftUpdateRequested>(_onShiftUpdate);
    on<ShiftAssignRequested>(_onShiftAssign);
    on<AssignmentsFetchRequested>(_onAssignmentsFetch);
    on<EmployeeHistoryFetchRequested>(_onEmployeeHistoryFetch);
    on<ShiftErrorCleared>((_, emit) => emit(state.copyWith(errorMessage: null)));
  }

  Future<void> _onShiftsFetch(ShiftsFetchRequested event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final shifts = await repository.getShifts();
      emit(state.copyWith(shifts: shifts, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onShiftCreate(ShiftCreateRequested event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final created = await repository.createShift(
        name: event.name,
        startTime: event.startTime,
        endTime: event.endTime,
        description: event.description,
      );
      emit(state.copyWith(
        shifts: [...state.shifts, created],
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onShiftUpdate(ShiftUpdateRequested event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final updated = await repository.updateShift(
        shiftId: event.shiftId,
        name: event.name,
        startTime: event.startTime,
        endTime: event.endTime,
        description: event.description,
      );
      final updatedList = state.shifts.map((s) => s.id == updated.id ? updated : s).toList();
      emit(state.copyWith(shifts: updatedList, isSaving: false, saveSuccess: true));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onShiftAssign(ShiftAssignRequested event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final assignment = await repository.assignShift(
        userId: event.userId,
        shiftId: event.shiftId,
        date: event.date,
      );
      emit(state.copyWith(
        assignments: [...state.assignments, assignment],
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onAssignmentsFetch(AssignmentsFetchRequested event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final assignments = await repository.getAssignments(targetDate: event.targetDate);
      emit(state.copyWith(assignments: assignments, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onEmployeeHistoryFetch(
      EmployeeHistoryFetchRequested event, Emitter<ShiftState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final history = await repository.getEmployeeHistory(event.userId);
      emit(state.copyWith(employeeHistory: history, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: _clean(e)));
    }
  }

  String _clean(Object e) => e.toString().replaceAll('Exception: ', '');
}
