import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/permission.dart';
import '../../domain/entities/role.dart';
import '../../domain/repositories/rbac_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class RbacEvent {}

class RbacPermissionsFetchRequested extends RbacEvent {}

class RbacRolesFetchRequested extends RbacEvent {}

class RbacPermissionCreateRequested extends RbacEvent {
  final String name;
  final String? description;
  RbacPermissionCreateRequested({required this.name, this.description});
}

class RbacRoleCreateRequested extends RbacEvent {
  final String name;
  final String? description;
  RbacRoleCreateRequested({required this.name, this.description});
}

class RbacPermissionsAssignRequested extends RbacEvent {
  final int roleId;
  final List<int> permissionIds;
  RbacPermissionsAssignRequested({required this.roleId, required this.permissionIds});
}

class RbacUserRolesAssignRequested extends RbacEvent {
  final int userId;
  final List<int> roleIds;
  RbacUserRolesAssignRequested({required this.userId, required this.roleIds});
}

class RbacErrorCleared extends RbacEvent {}

// ─── State ────────────────────────────────────────────────────────────────────
const _rbacAbsent = Object();

class RbacState {
  final List<Permission> permissions;
  final List<Role> roles;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final bool saveSuccess;
  final bool userRolesAssigned;

  const RbacState({
    this.permissions = const [],
    this.roles = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.saveSuccess = false,
    this.userRolesAssigned = false,
  });

  RbacState copyWith({
    List<Permission>? permissions,
    List<Role>? roles,
    bool? isLoading,
    bool? isSaving,
    Object? errorMessage = _rbacAbsent,
    bool? saveSuccess,
    bool? userRolesAssigned,
  }) {
    return RbacState(
      permissions: permissions ?? this.permissions,
      roles: roles ?? this.roles,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage == _rbacAbsent ? this.errorMessage : errorMessage as String?,
      saveSuccess: saveSuccess ?? false,
      userRolesAssigned: userRolesAssigned ?? false,
    );
  }
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class RbacBloc extends Bloc<RbacEvent, RbacState> {
  final RbacRepository repository;

  RbacBloc({required this.repository}) : super(const RbacState()) {
    on<RbacPermissionsFetchRequested>(_onPermissionsFetch);
    on<RbacRolesFetchRequested>(_onRolesFetch);
    on<RbacPermissionCreateRequested>(_onPermissionCreate);
    on<RbacRoleCreateRequested>(_onRoleCreate);
    on<RbacPermissionsAssignRequested>(_onPermissionsAssign);
    on<RbacUserRolesAssignRequested>(_onUserRolesAssign);
    on<RbacErrorCleared>((_, emit) => emit(state.copyWith(errorMessage: null)));
  }

  Future<void> _onPermissionsFetch(
      RbacPermissionsFetchRequested event, Emitter<RbacState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final permissions = await repository.getPermissions();
      emit(state.copyWith(permissions: permissions, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onRolesFetch(
      RbacRolesFetchRequested event, Emitter<RbacState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final roles = await repository.getRoles();
      emit(state.copyWith(roles: roles, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onPermissionCreate(
      RbacPermissionCreateRequested event, Emitter<RbacState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final created = await repository.createPermission(
        name: event.name,
        description: event.description,
      );
      emit(state.copyWith(
        permissions: [...state.permissions, created],
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onRoleCreate(
      RbacRoleCreateRequested event, Emitter<RbacState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final created = await repository.createRole(
        name: event.name,
        description: event.description,
      );
      emit(state.copyWith(
        roles: [...state.roles, created],
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onPermissionsAssign(
      RbacPermissionsAssignRequested event, Emitter<RbacState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      await repository.assignPermissionsToRole(
        roleId: event.roleId,
        permissionIds: event.permissionIds,
      );
      final roles = await repository.getRoles();
      emit(state.copyWith(roles: roles, isSaving: false, saveSuccess: true));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  Future<void> _onUserRolesAssign(
      RbacUserRolesAssignRequested event, Emitter<RbacState> emit) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      await repository.assignRolesToUser(
        userId: event.userId,
        roleIds: event.roleIds,
      );
      emit(state.copyWith(isSaving: false, saveSuccess: true, userRolesAssigned: true));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: _clean(e)));
    }
  }

  String _clean(Object e) => e.toString().replaceAll('Exception: ', '');
}