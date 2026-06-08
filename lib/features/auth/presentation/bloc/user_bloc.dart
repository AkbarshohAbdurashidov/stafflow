import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/user_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class UserEvent {}

class UsersFetchRequested extends UserEvent {}

class UserCreateRequested extends UserEvent {
  final Employee employee;
  final String password;
  UserCreateRequested({required this.employee, required this.password});
}

class UserProfileUpdateRequested extends UserEvent {
  final Map<String, dynamic> data;
  UserProfileUpdateRequested({required this.data});
}

class UserAvatarUploadRequested extends UserEvent {
  final File imageFile;
  UserAvatarUploadRequested({required this.imageFile});
}

class UserEmployeeUpdateRequested extends UserEvent {
  final String employeeId;
  final Map<String, dynamic> data;
  UserEmployeeUpdateRequested({required this.employeeId, required this.data});
}

// ─── State ────────────────────────────────────────────────────────────────────
const _userAbsent = Object();

class UserState {
  final List<Employee> users;
  final bool isLoading;
  final String? errorMessage;
  final bool updateSuccess;

  const UserState({
    this.users = const [],
    this.isLoading = false,
    this.errorMessage,
    this.updateSuccess = false,
  });

  UserState copyWith({
    List<Employee>? users,
    bool? isLoading,
    Object? errorMessage = _userAbsent,
    bool? updateSuccess,
  }) {
    return UserState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage == _userAbsent
          ? this.errorMessage
          : errorMessage as String?,
      updateSuccess: updateSuccess ?? false,
    );
  }
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository repository;

  UserBloc({required this.repository}) : super(const UserState()) {
    on<UsersFetchRequested>(_onFetchRequested);
    on<UserCreateRequested>(_onCreateRequested);
    on<UserProfileUpdateRequested>(_onProfileUpdateRequested);
    on<UserAvatarUploadRequested>(_onAvatarUploadRequested);
    on<UserEmployeeUpdateRequested>(_onEmployeeUpdateRequested);
  }

  Future<void> _onFetchRequested(
      UsersFetchRequested event, Emitter<UserState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final users = await repository.getAllUsers();
      emit(state.copyWith(users: users, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onCreateRequested(
      UserCreateRequested event, Emitter<UserState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await repository.createUser(event.employee, event.password);
      final users = await repository.getAllUsers();
      emit(state.copyWith(users: users, isLoading: false, errorMessage: null));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onProfileUpdateRequested(
      UserProfileUpdateRequested event, Emitter<UserState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      await repository.updateProfile(event.data);
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onAvatarUploadRequested(
      UserAvatarUploadRequested event, Emitter<UserState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      await repository.uploadAvatar(event.imageFile);
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onEmployeeUpdateRequested(
      UserEmployeeUpdateRequested event, Emitter<UserState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await repository.updateEmployee(event.employeeId, event.data);
      final users = await repository.getAllUsers();
      emit(state.copyWith(users: users, isLoading: false, updateSuccess: true));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
