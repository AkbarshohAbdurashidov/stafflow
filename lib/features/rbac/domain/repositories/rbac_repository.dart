import '../entities/permission.dart';
import '../entities/role.dart';

abstract class RbacRepository {
  Future<List<Permission>> getPermissions();
  Future<Permission> createPermission({required String name, String? description});
  Future<List<Role>> getRoles();
  Future<Role> createRole({required String name, String? description});
  Future<void> assignPermissionsToRole({required int roleId, required List<int> permissionIds});
  Future<void> assignRolesToUser({required int userId, required List<int> roleIds});
}